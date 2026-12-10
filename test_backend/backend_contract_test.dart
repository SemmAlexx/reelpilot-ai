import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:reelpilot_ai/services/ai_generator_service.dart';

void main() {
  late HttpServer server;
  var status = 200;
  var response = <String, dynamic>{};

  setUpAll(() async {
    expect(
      AiGeneratorService.useBackendAi,
      isTrue,
      reason: 'Run this separate contract suite with USE_BACKEND_AI=true.',
    );
    final endpoint = Uri.parse(AiGeneratorService.backendGenerateUrl);
    expect(endpoint.host, '127.0.0.1');
    server = await HttpServer.bind(endpoint.host, endpoint.port);
    server.listen((request) async {
      final payload = jsonDecode(await utf8.decoder.bind(request).join());
      expect(request.uri.path, '/generate');
      expect(payload['topic'], 'coffee shop promo');
      request.response.statusCode = status;
      request.response.headers.contentType = ContentType.json;
      request.response.write(jsonEncode(response));
      await request.response.close();
    });
  });

  tearDownAll(() async => server.close(force: true));

  setUp(() {
    status = 200;
    response = {
      'ok': true,
      'source': 'openai',
      'result': {
        'hook': 'Fixture hook',
        'script': 'Fixture script',
        'caption': 'Fixture caption',
        'hashtags': '#Coffee',
      },
    };
  });

  Future<GenerationResult> generate() => AiGeneratorService.generateAsync(
    topic: 'coffee shop promo',
    platform: 'Reels',
    style: 'Expert',
    length: '30 sec',
    selectedNiche: 'Food',
    inputLanguage: 'English',
    outputLanguage: 'English',
    appLanguageCode: 'en',
  );

  test(
    'controlled HTTP fixture satisfies the Flutter transport contract',
    () async {
      final result = await generate();
      expect(result.hook, 'Fixture hook');
      expect(result.isDemo, isFalse);
    },
  );

  test('a mock response remains explicitly marked as demo content', () async {
    response['source'] = 'backend-mock';
    expect((await generate()).isDemo, isTrue);
  });

  test(
    'backend failure is not silently replaced by a local template',
    () async {
      status = 502;
      response = {'ok': false, 'error': 'fixture failure'};
      await expectLater(generate(), throwsException);
    },
  );

  test('a malformed result does not become a successful generation', () async {
    (response['result'] as Map).remove('script');
    await expectLater(generate(), throwsException);
  });
}
