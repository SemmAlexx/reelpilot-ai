"""Controlled local HTTP checks. Provider success is mocked, never live AI."""
import contextlib
import http.client
from http.server import HTTPServer
import importlib.util
import io
import json
import os
from pathlib import Path
import threading
import unittest
from unittest.mock import patch
import urllib.error

spec = importlib.util.spec_from_file_location('reelpilot_server', Path(__file__).parents[1] / 'server.py')
server = importlib.util.module_from_spec(spec)
with patch.dict(os.environ, {'OPENAI_API_KEY': ''}):
    spec.loader.exec_module(server)

PAYLOAD = {'topic': 'coffee shop promo', 'platform': 'Reels', 'style': 'Expert', 'length': '30 sec'}
FIXTURE = {'hook': 'A fixture hook', 'script': 'A fixture script',
           'caption': 'A fixture caption', 'hashtags': '#Coffee #Cafe #CoffeeShop'}


class QuietHandler(server.Handler):
    def log_message(self, *_):
        pass


class ServerContractTests(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        cls.httpd = HTTPServer(('127.0.0.1', 0), QuietHandler)
        cls.thread = threading.Thread(target=lambda: cls.httpd.serve_forever(poll_interval=0.01), daemon=True)
        cls.thread.start()

    @classmethod
    def tearDownClass(cls):
        cls.httpd.shutdown()
        cls.httpd.server_close()
        cls.thread.join(timeout=2)

    def request(self, method='POST', path='/generate', data=None, raw=None, headers=None):
        connection = http.client.HTTPConnection(*self.httpd.server_address, timeout=3)
        try:
            body = raw if raw is not None else json.dumps(data if data is not None else PAYLOAD).encode()
            connection.request(method, path, body=body if method == 'POST' else None,
                               headers=headers or {'Content-Type': 'application/json'})
            response = connection.getresponse()
            return response.status, json.loads(response.read()), dict(response.getheaders())
        finally:
            connection.close()

    def test_health_without_credentials_and_no_wildcard_cors(self):
        with patch.dict(os.environ, {'OPENAI_API_KEY': ''}):
            status, data, headers = self.request('GET', '/health')
        self.assertEqual(status, 200)
        self.assertFalse(data['hasOpenAiKey'])
        self.assertNotIn('Access-Control-Allow-Origin', headers)

    def test_required_fields_return_400_without_provider_call(self):
        with patch.object(server, 'call_openai_ai') as provider:
            status, _, _ = self.request(data={'topic': 'coffee'})
            provider.assert_not_called()
        self.assertEqual(status, 400)

    def test_malformed_json_returns_400(self):
        self.assertEqual(self.request(raw=b'{')[0], 400)

    def test_non_object_json_returns_400(self):
        self.assertEqual(self.request(data=['not', 'an', 'object'])[0], 400)

    def test_invalid_utf8_returns_400(self):
        self.assertEqual(self.request(raw=b'\xff')[0], 400)

    def test_oversized_body_rejected_before_read(self):
        self.assertEqual(self.request(raw=b'', headers={'Content-Length': str(server.MAX_REQUEST_BYTES + 1)})[0], 413)

    def test_negative_content_length_returns_400(self):
        self.assertEqual(self.request(raw=b'', headers={'Content-Length': '-1'})[0], 400)

    def test_missing_key_fails_closed_without_network(self):
        with patch.dict(os.environ, {'OPENAI_API_KEY': ''}), patch.object(server.urllib.request, 'urlopen') as network, contextlib.redirect_stdout(io.StringIO()):
            status, data, _ = self.request()
            network.assert_not_called()
        self.assertEqual(status, 502)
        self.assertFalse(data['ok'])
        self.assertNotIn('result', data)
        self.assertNotIn('details', data)

    def test_successful_transport_uses_an_explicit_test_fixture(self):
        with patch.object(server, 'call_openai_ai', return_value=FIXTURE.copy()) as provider:
            status, data, _ = self.request()
        self.assertEqual(status, 200)
        provider.assert_called_once_with(PAYLOAD)
        self.assertEqual(data['source'], 'openai')
        self.assertEqual(set(data['result']), {'hook', 'script', 'caption', 'hashtags'})

    def test_provider_error_does_not_expose_its_body(self):
        private_text = 'private-provider-fixture-body'
        error = urllib.error.HTTPError('https://provider.invalid/', 429, 'fixture', {}, io.BytesIO(private_text.encode()))
        output = io.StringIO()
        with patch.object(server, 'call_openai_ai', side_effect=error), contextlib.redirect_stdout(output):
            status, data, _ = self.request()
        self.assertEqual(status, 502)
        self.assertNotIn(private_text, output.getvalue() + json.dumps(data))

    def test_unknown_route_returns_404(self):
        self.assertEqual(self.request('GET', '/missing')[0], 404)


if __name__ == '__main__':
    unittest.main()
