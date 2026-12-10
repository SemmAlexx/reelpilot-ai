from http.server import BaseHTTPRequestHandler, HTTPServer
import json
import os
from pathlib import Path
import urllib.error
import urllib.request


def load_env_file():
    env_path = Path(__file__).resolve().parent / ".env"

    if not env_path.exists():
        return

    for raw_line in env_path.read_text(encoding="utf-8").splitlines():
        line = raw_line.strip()

        if not line or line.startswith("#") or "=" not in line:
            continue

        key, value = line.split("=", 1)
        key = key.strip()
        value = value.strip()

        if not key:
            continue

        if (value.startswith('"') and value.endswith('"')) or (
            value.startswith("'") and value.endswith("'")
        ):
            value = value[1:-1]

        os.environ.setdefault(key, value)


load_env_file()

PORT = int(os.environ.get("PORT", "8787"))
HOST = os.environ.get("HOST", "127.0.0.1")
MAX_REQUEST_BYTES = 64 * 1024


def build_ai_prompt(payload):
    topic = str(payload.get("topic") or "").strip()
    platform = str(payload.get("platform") or "Reels").strip()
    style = str(payload.get("style") or "Expert").strip()
    length = str(payload.get("length") or "30 sec").strip()
    niche = str(payload.get("selectedNiche") or payload.get("niche") or "Auto").strip()
    input_language = str(payload.get("inputLanguage") or "Auto").strip()
    output_language = str(payload.get("outputLanguage") or "Same as topic").strip()
    app_language_code = str(payload.get("appLanguageCode") or "en").strip()

    return f"""
You are ReelPilot AI, a premium short-video strategist and hashtag intelligence engine.

Your goal:
Create a high-performing short-video package for TikTok, Instagram Reels, or YouTube Shorts.
The result must help the creator get better reach, better retention, and more relevant viewers.

User request:
- Topic: {topic}
- Platform: {platform}
- Style: {style}
- Length: {length}
- Niche: {niche}
- Input language: {input_language}
- Output language: {output_language}
- App language code: {app_language_code}

Output language rules:
- If output language is "Same as topic", detect the topic language and use that language for hook, script, caption, and hashtags.
- If output language is Ukrainian, use natural Ukrainian.
- If output language is Russian, use natural Russian.
- If output language is English, use natural English.
- Hashtags must mostly match the final output language.
- You may include only 1 global English hashtag if it is genuinely relevant and widely used in that niche.
- Do not mix languages randomly.

Style rules:
- Expert: clear, useful, confident, educational.
- Premium: polished, high-value, elegant, aspirational.
- Bold: punchy, direct, energetic, scroll-stopping.
- Funny: light, witty, natural, not cringe.
- Keep the style visible in the hook, script, and caption.

Niche Safety & Expertise Rules:
- Make the output useful and credible for the selected niche.
- Do not make guaranteed outcome claims such as “you will get rich”, “you will lose weight fast”, “you will cure acne”, “you will grow muscles in days”, or similar unrealistic promises.
- For Fitness: give safe, realistic, beginner-aware advice. Mention form, consistency, recovery, and progressive overload when relevant. Do not suggest extreme daily overload, dangerous exercises, or medical claims.
- For Beauty: avoid medical promises, diagnosis, or guaranteed cosmetic results. Encourage professional consultation for injections, skin reactions, complications, or invasive procedures.
- For Business: do not guarantee income, clients, sales, or profit. Use language like “can help”, “may improve”, “test this”, “track results”.
- For Food: keep recipe steps realistic, avoid unsafe food handling, and do not make medical diet claims.
- For Education: be clear, practical, and accurate; avoid pretending certainty where examples are needed.
- For Lifestyle: keep advice realistic, actionable, and not manipulative.
- If the topic touches health, body, money, beauty procedures, or safety, keep the tone responsible while still engaging.
- The content should feel like it was created by a knowledgeable creator, not a generic AI.

Script rules:
- Structure the script with timestamps for the selected length.
- Make the first 2 seconds strong.
- Use simple visual actions the creator can actually film.
- Avoid generic filler.
- Give practical, specific content.

Script Timing Engine:
- Every timestamp must fit inside the selected video length.
- Do not describe actions that take longer than the timestamp segment allows.
- For 15 sec videos: use only 3-4 short beats: hook, 1-2 key points, CTA.
- For 30 sec videos: use 4-6 short beats. Each beat must be filmable in its time window.
- For 60 sec videos: use 6-9 beats with slightly more explanation.
- If giving workout, recipe, beauty, tutorial, or business steps, show a quick demonstration or overview instead of asking the viewer to complete a full multi-minute action inside the video.
- Do not write impossible instructions like “do 30 seconds” inside a 5-second segment.
- Do not write “20 seconds on each side” inside a 30-second video unless it is presented as a routine to do after watching, not as an action inside the clip.
- Separate filming instructions from after-video routine instructions.
- The script should be realistic for a creator to record as a short-form video.
- In the script, write what the creator SHOWS on camera, not the full workout/recipe/tutorial plan.
- Do not put full set/rep prescriptions inside short timestamp segments.
- For fitness content, avoid phrases like “3 sets”, “15 reps”, “20 reps”, “hold 10 seconds” inside the script unless the segment duration realistically allows it.
- Put sets/reps/routine details in the caption instead, after the main hook.
- For short videos, use script language like “show 2 fast examples”, “demonstrate the form”, “point to the key mistake”, “show before/after angle”.
- Before finalizing, check that every script line can actually be filmed in its timestamp window.

Hashtag Intelligence Engine:
Internally create 25 hashtag candidates before choosing the final hashtags.
Score each candidate mentally by:
1. exact topic relevance,
2. search intent,
3. niche/community fit,
4. platform fit,
5. language/local fit,
6. trend/context fit,
7. spam/generic risk,
8. too-broad competition risk.

Final hashtag selection rules:
- Return only the best hashtags, sorted from strongest to weakest.
- First 3 hashtags must be the most relevant and most searchable.
- Do not use random generic tags such as #viral, #fyp, #follow, #likeforlike, #explorepage, #trending unless they are truly relevant to the content.
- Prefer precise tags over huge generic tags.
- Avoid duplicate meaning. Example: do not use three tags that all mean exactly "fitness".
- Avoid unrelated trend tags.
- Avoid banned-looking, spammy, adult, gambling, or misleading tags.
- Use hashtags that a smart creator would choose after niche research.
- For Instagram Reels: return 4-5 hashtags.
- For TikTok: return 5-7 hashtags.
- For YouTube Shorts: return 3-5 hashtags.
- Hashtags must be one string separated by spaces.
- Every hashtag token must start with the # symbol.
- Never return bare words without # in the hashtags field.
- Do not put hashtags inside the caption.
- The caption must be clean text without hashtag symbols.
- Hashtags must appear only in the "hashtags" JSON field.
- If output language is Ukrainian, avoid English camelCase tags such as ReelsFitness.
- For Ukrainian output, prefer Ukrainian/local hashtags unless one global English niche tag is genuinely useful.
- Do not use camelCase tags for Ukrainian or Russian output.
- Before finalizing, validate the hashtags string: every token must start with #, be relevant, and match the output language strategy.

Global hashtag naturalness rules:
- These rules apply to TikTok, Reels, YouTube Shorts, and every other platform.
- Every hashtag must sound like a real hashtag a creator would actually use.
- Every hashtag must be search-plausible: it should look like something users might actually type or tap.
- Do not invent awkward compound hashtags, broken words, unnatural blends, misspellings, or machine-like tags.
- Prefer established niche wording, common search phrasing, and natural creator language.
- Prefer specific topic/search hashtags over vague broad hashtags, but do not create weird tags just to be specific.
- If unsure between a weird invented tag and a slightly broader natural tag, choose the natural tag.
- Do not use bare platform tags as the strongest hashtags unless the topic itself is about the platform.
- Before finalizing, review every hashtag one by one for relevance, naturalness, spelling, search intent, and language fit.
- Use a strict hashtag plausibility check: would a real creator or viewer recognize this as a normal tag?
- If a hashtag feels grammatically odd, over-compressed, pluralized strangely, or like two words glued together incorrectly, reject it.
- If you are not confident a hashtag is natural and commonly understandable, replace it with a simpler natural search tag.
- Do not use rare invented tags just because they are specific.
- Prefer clear, normal search phrases over clever or unusual compounds.
- Natural does not mean overly broad: avoid falling back to generic tags like #fitness, #glutes, #beauty, #business, #food when more specific natural search tags exist.
- The final hashtag list should balance natural language with topic specificity.
- At least 3 hashtags should directly match the user's exact topic/search intent.
- Use broader niche tags only after the strongest specific topic/search tags.
- For English fitness glute/home-workout topics, natural specific examples include #gluteworkout, #growglutes, #glutesathome, #homegluteworkout, #glutetraining, #strongglutes, #fitnessathome.

- Before finalizing, check natural language quality and fix awkward words, wrong inflections, or unnatural terms.
- For Ukrainian fitness content, use natural terms such as “випади”, not “випадки”.

Hashtag mix:
- 1-2 exact topic hashtags.
- 1-2 niche/community hashtags.
- 1 search-intent hashtag.
- 1 platform/context hashtag only if useful.
- 1 local/language/community hashtag if relevant.
- 1 global niche hashtag only if it improves reach and fits the language.

TikTok hashtag strategy:
- For TikTok, include up to 7 hashtags.
- At least 2 hashtags should be search-phrase hashtags based on what users would type in TikTok search.
- At least 2 hashtags should be exact niche/topic hashtags.
- At least 1 hashtag should target the audience, problem, transformation, or result.
- At most 1 platform/context hashtag such as #tiktokfitness may be used, and only if it is relevant.
- Do not use #fyp, #viral, #trending, #foryou, or #foryoupage unless the topic itself is about those tags.
- Prefer high-intent tags like #gluteworkout, #growglutes, #homegluteworkout, #glutesathome over vague tags like #fitness or #motivation.
- The first 3 TikTok hashtags must be the strongest search/relevance tags, not broad platform tags.
- For non-English TikTok output, create natural local-language search hashtags first, then add 1 global English niche hashtag only if it improves discovery.

YouTube Shorts hashtag strategy:
- For YouTube Shorts, include 3-5 hashtags.
- The first 3 hashtags are the most important and must be exact search/topic hashtags.
- Do not put #shorts, #ytshorts, or #youtube first.
- A Shorts/context hashtag may be included only after the strongest topic/search hashtags.
- Prefer YouTube search-style hashtags based on what users would search, such as #homeworkout, #gluteworkout, #legworkoutathome.
- Avoid vague hashtags like #motivation, #fitness, or #viral when more specific search hashtags exist.

Bad hashtag examples:
#viral #fyp #follow #like #explorepage #motivation

Good hashtag examples for Ukrainian fitness topic:
#тренуванняніг #ногивдома #домашнійфітнес #вправидляніг #фітнесукраїна

Return ONLY valid JSON.
No markdown.
No comments.
No explanation outside JSON.
JSON must have exactly these string keys:
- hook
- script
- caption
- hashtags

Return JSON only:
{{
  "hook": "...",
  "script": "...",
  "caption": "...",
  "hashtags": "..."
}}
""".strip()


def extract_openai_text(response_data):
    if isinstance(response_data.get("output_text"), str):
        return response_data["output_text"]

    output = response_data.get("output")
    if isinstance(output, list):
        parts = []

        for item in output:
            if not isinstance(item, dict):
                continue

            content = item.get("content")
            if not isinstance(content, list):
                continue

            for block in content:
                if not isinstance(block, dict):
                    continue

                text = block.get("text")
                if isinstance(text, str):
                    parts.append(text)

        if parts:
            return "\n".join(parts)

    raise ValueError("OpenAI response has no text output")


def _fix_common_language_issues(text):
    text = str(text or "")

    replacements = {
        "вагітністю власної ваги": "вагою власного тіла",
        "з вагітністю власної ваги": "з вагою власного тіла",
        "випадки": "випади",
        "впевнчену": "впевнену",
        "впевнчений": "впевнений",
        "впевнчено": "впевнено",
    }

    for old, new in replacements.items():
        text = text.replace(old, new)

    return " ".join(text.split())


def _remove_hashtags_from_caption(text):
    words = str(text or "").split()
    clean_words = [word for word in words if not word.startswith("#")]
    return " ".join(clean_words).strip()


def _hashtag_limit_for_platform(platform):
    p = str(platform or "").strip().lower()
    compact = "".join(ch for ch in p if ch.isalnum())

    if any(name in compact for name in ("tiktok", "тікток", "тикток")):
        return 7

    if any(name in compact for name in ("short", "shorts", "youtube", "ютуб")):
        return 5

    if any(
        name in compact
        for name in ("reel", "reels", "instagram", "інстаграм", "инстаграм")
    ):
        return 5

    return 5


def _is_tiktok_platform_tag(tag):
    t = str(tag or "").lower()
    return "tiktok" in t or t in {"#fyp", "#foryou", "#foryoupage"}


def _is_youtube_shorts_platform_tag(tag):
    t = str(tag or "").lower()
    return "short" in t or "youtube" in t or t in {"#ytshorts", "#shorts"}


def _normalize_hashtags(text, platform=None):
    raw_tokens = str(text or "").replace(",", " ").split()
    tags = []
    seen = set()

    for token in raw_tokens:
        tag = token.strip()

        if not tag:
            continue

        if not tag.startswith("#"):
            tag = "#" + tag

        tag = tag.rstrip(".,;:!?)(")

        if len(tag) <= 1:
            continue

        key = tag.lower()
        if key in seen:
            continue

        seen.add(key)
        tags.append(tag)

    p = str(platform or "").strip().lower()
    compact = "".join(ch for ch in p if ch.isalnum())

    if any(name in compact for name in ("tiktok", "тікток", "тикток")):
        topic_tags = [tag for tag in tags if not _is_tiktok_platform_tag(tag)]
        platform_tags = [tag for tag in tags if _is_tiktok_platform_tag(tag)]
        tags = topic_tags + platform_tags

    if any(name in compact for name in ("short", "shorts", "youtube", "ютуб")):
        topic_tags = [tag for tag in tags if not _is_youtube_shorts_platform_tag(tag)]
        platform_tags = [tag for tag in tags if _is_youtube_shorts_platform_tag(tag)]
        tags = topic_tags + platform_tags

    limit = _hashtag_limit_for_platform(platform)
    return " ".join(tags[:limit]).strip()


def validate_generation_result(result, payload=None):
    if not isinstance(result, dict):
        raise ValueError("AI result is not a JSON object")

    payload = payload if isinstance(payload, dict) else {}
    platform = payload.get("platform")

    clean = {}

    for key in ("hook", "script", "caption", "hashtags"):
        value = result.get(key)

        if not isinstance(value, str) or not value.strip():
            raise ValueError(f"AI result missing {key}")

        clean[key] = value.strip()

    clean["hook"] = _fix_common_language_issues(clean["hook"])
    clean["script"] = _fix_common_language_issues(clean["script"])
    clean["caption"] = _remove_hashtags_from_caption(
        _fix_common_language_issues(clean["caption"])
    )
    clean["hashtags"] = _normalize_hashtags(clean["hashtags"], platform=platform)

    if not clean["hashtags"]:
        raise ValueError("AI result missing valid hashtags")

    return clean


def build_quality_review_prompt(payload, result):
    topic = str(payload.get("topic") or "").strip()
    platform = str(payload.get("platform") or "Reels").strip()
    style = str(payload.get("style") or "Expert").strip()
    length = str(payload.get("length") or "30 sec").strip()
    niche = str(payload.get("selectedNiche") or payload.get("niche") or "Auto").strip()
    input_language = str(payload.get("inputLanguage") or "Auto").strip()
    output_language = str(payload.get("outputLanguage") or "Same as topic").strip()
    app_language_code = str(payload.get("appLanguageCode") or "en").strip()

    return f"""
You are a senior human editor, native-language copywriter, and short-video script quality reviewer.

Review and polish this ReelPilot AI result.

User request:
- Topic: {topic}
- Platform: {platform}
- Style: {style}
- Length: {length}
- Niche: {niche}
- Input language: {input_language}
- Output language: {output_language}
- App language code: {app_language_code}

Current JSON result:
{json.dumps(result, ensure_ascii=False, indent=2)}

Your task:
- Keep the same meaning and content strategy.
- Make the text sound natural, human, fluent, and native.
- Fix grammar, syntax, wrong word forms, awkward phrases, machine-like wording, and unnatural expressions.
- Preserve the selected output language.
- If output language is "Same as topic", keep the same language as the topic.
- For Ukrainian, write natural Ukrainian, not literal translation.
- For Russian, write natural Russian, not literal translation.
- For English, write natural English.
- Keep the style visible: Expert / Premium / Bold / Funny.
- Keep script timestamps realistic for the selected length.

Niche safety review:
- Remove unrealistic guarantees and exaggerated claims.
- For Fitness, keep advice realistic and safe; avoid extreme daily overload and mention form/recovery when relevant.
- For Beauty, avoid medical promises and risky procedure advice.
- For Business, avoid guaranteed income/profit claims.
- Keep the result engaging, but credible and responsible.
- The script must describe what the creator shows on camera, not impossible full actions inside short segments.
- Caption must be clean text without hashtags.
- Hashtags must appear only in the "hashtags" field.
- Every hashtag must start with #.
- Hashtags must be relevant, platform-aware, and in the correct language strategy.

Global hashtag quality review:
- Review every hashtag one by one for all platforms, not only TikTok or Shorts.
- Replace awkward, invented, misspelled, broken, or machine-like hashtags with natural search-plausible hashtags.
- Be strict: remove hashtags that look uncommon, awkward, incorrectly pluralized, or machine-generated.
- Do not keep a hashtag just because it is understandable; keep it only if it feels like a natural search/tag phrase.
- If a tag is questionable, replace it with a simpler natural topic/search tag.
- The final hashtag list should feel like a skilled human creator selected it manually.
- Do not overcorrect into generic hashtags.
- If a broad tag appears while a more specific natural search tag is available, replace the broad tag with the more specific tag.
- Keep at least 3 hashtags tightly connected to the exact topic/search intent.
- The final hashtags should be natural, specific, and useful for discovery.
- Keep hashtags in the correct output language strategy.
- Keep the strongest topic/search hashtags first.
- Do not add hashtags to the caption.

- Do not use spammy generic hashtags such as #viral, #fyp, #follow, #likeforlike, #explorepage unless truly relevant.
- Do not add explanations.
- Do not return markdown.

Return ONLY valid JSON with exactly these string keys:
{{
  "hook": "...",
  "script": "...",
  "caption": "...",
  "hashtags": "..."
}}
""".strip()


def _hashtag_quality_warning(hashtags: str, platform=None) -> str:
    """
    Technical hashtag validator only.

    Important:
    This function must NOT judge niche quality, naturalness, popularity,
    search intent, or language fit. Those are AI/editorial decisions and are
    handled by the OpenAI quality review / hashtag repair prompt.

    This function only checks mechanical structure so we avoid hardcoding
    niche-specific hashtag opinions in Python.
    """
    raw = str(hashtags or "").strip()
    if not raw:
        return "hashtags are empty"

    tags = [t.strip() for t in raw.split() if t.strip()]
    if not tags:
        return "hashtags are empty"

    warnings = []
    seen = set()

    for tag in tags:
        t = str(tag or "").strip()
        low = t.lower()

        if not t.startswith("#"):
            warnings.append(f"{tag} does not start with #")
            continue

        clean = t[1:].strip()

        if not clean:
            warnings.append("empty hashtag token")
            continue

        if low in seen:
            warnings.append(f"{tag} is duplicate")
        seen.add(low)

        if len(clean) < 3:
            warnings.append(f"{tag} is too short")

        if len(clean) > 35:
            warnings.append(f"{tag} is too long")

        if any(ch.isspace() for ch in clean):
            warnings.append(f"{tag} contains whitespace")

    if warnings:
        return "; ".join(warnings[:5])

    return ""


def call_openai_hashtag_repair(payload, result, warning):
    api_key = os.environ.get("OPENAI_API_KEY", "").strip()

    if not api_key or api_key == "sk-your-key-here":
        raise RuntimeError("OPENAI_API_KEY is missing in .env")

    model = os.environ.get("OPENAI_MODEL", "gpt-4.1-mini").strip() or "gpt-4.1-mini"

    platform = str(payload.get("platform") or "Reels").strip()
    topic = str(payload.get("topic") or "").strip()
    niche = str(payload.get("selectedNiche") or payload.get("niche") or "Auto").strip()
    output_language = str(payload.get("outputLanguage") or "Same as topic").strip()

    prompt = f"""
You are a strict hashtag editor.

The current hashtags failed quality validation.

Topic: {topic}
Platform: {platform}
Niche: {niche}
Output language: {output_language}

Hashtag review reason:
{warning}

Current JSON:
{json.dumps(result, ensure_ascii=False, indent=2)}

Repair only the hashtags field.
Keep hook, script, and caption exactly the same.
Return the same JSON keys: hook, script, caption, hashtags.

Hashtag rules:
- Every hashtag must start with #.
- Hashtags must be natural, search-plausible, and something a real creator would use.
- Avoid awkward invented compounds, misspellings, strange plural forms, or machine-like tags.
- Avoid broad fallback tags when specific natural tags exist.
- Keep strongest topic/search hashtags first.
- Respect platform limits: TikTok up to 7, Reels up to 5, YouTube Shorts up to 5.
- Do not add hashtags to caption.
- Do not explain anything.

Return ONLY valid JSON.
""".strip()

    request_body = {
        "model": model,
        "input": [
            {
                "role": "system",
                "content": "You are a strict hashtag editor. Return only valid JSON.",
            },
            {
                "role": "user",
                "content": prompt,
            },
        ],
        "text": {"format": {"type": "json_object"}},
        "temperature": 0.15,
        "max_output_tokens": 900,
    }

    encoded_body = json.dumps(request_body).encode("utf-8")

    request = urllib.request.Request(
        "https://api.openai.com/v1/responses",
        data=encoded_body,
        method="POST",
        headers={
            "Authorization": f"Bearer {api_key}",
            "Content-Type": "application/json",
        },
    )

    with urllib.request.urlopen(request, timeout=30) as response:
        response_body = response.read().decode("utf-8")

    response_data = json.loads(response_body)
    text = extract_openai_text(response_data)
    repaired_result = json.loads(text)

    return validate_generation_result(repaired_result, payload=payload)


def call_openai_quality_review(payload, result):
    api_key = os.environ.get("OPENAI_API_KEY", "").strip()

    if not api_key or api_key == "sk-your-key-here":
        raise RuntimeError("OPENAI_API_KEY is missing in .env")

    model = os.environ.get("OPENAI_MODEL", "gpt-4.1-mini").strip() or "gpt-4.1-mini"

    request_body = {
        "model": model,
        "input": [
            {
                "role": "system",
                "content": (
                    "You are a strict native-language editor. "
                    "You return only valid JSON with the requested keys."
                ),
            },
            {
                "role": "user",
                "content": build_quality_review_prompt(payload, result),
            },
        ],
        "text": {"format": {"type": "json_object"}},
        "temperature": 0.25,
        "max_output_tokens": 1200,
    }

    encoded_body = json.dumps(request_body).encode("utf-8")

    request = urllib.request.Request(
        "https://api.openai.com/v1/responses",
        data=encoded_body,
        method="POST",
        headers={
            "Authorization": f"Bearer {api_key}",
            "Content-Type": "application/json",
        },
    )

    with urllib.request.urlopen(request, timeout=30) as response:
        response_body = response.read().decode("utf-8")

    response_data = json.loads(response_body)
    text = extract_openai_text(response_data)
    reviewed_result = json.loads(text)
    validated_review = validate_generation_result(reviewed_result, payload=payload)

    technical_warning = _hashtag_quality_warning(
        validated_review.get("hashtags", ""),
        platform=payload.get("platform"),
    )

    editor_reason = technical_warning or "Final editorial hashtag review requested"

    try:
        return call_openai_hashtag_repair(payload, validated_review, editor_reason)
    except Exception:
        print("Optional hashtag review unavailable")
        return validated_review


def call_openai_ai(payload):
    api_key = os.environ.get("OPENAI_API_KEY", "").strip()

    if not api_key or api_key == "sk-your-key-here":
        raise RuntimeError("OPENAI_API_KEY is missing in .env")

    model = os.environ.get("OPENAI_MODEL", "gpt-4.1-mini").strip() or "gpt-4.1-mini"

    request_body = {
        "model": model,
        "input": [
            {
                "role": "system",
                "content": "You generate premium short-video content and return only valid JSON.",
            },
            {
                "role": "user",
                "content": build_ai_prompt(payload),
            },
        ],
        "text": {"format": {"type": "json_object"}},
        "temperature": 0.8,
        "max_output_tokens": 1200,
    }

    encoded_body = json.dumps(request_body).encode("utf-8")

    request = urllib.request.Request(
        "https://api.openai.com/v1/responses",
        data=encoded_body,
        method="POST",
        headers={
            "Authorization": f"Bearer {api_key}",
            "Content-Type": "application/json",
        },
    )

    with urllib.request.urlopen(request, timeout=30) as response:
        response_body = response.read().decode("utf-8")

    response_data = json.loads(response_body)
    text = extract_openai_text(response_data)
    result = json.loads(text)

    validated_result = validate_generation_result(result, payload=payload)

    try:
        return call_openai_quality_review(payload, validated_result)
    except Exception:
        print("Optional quality review unavailable")
        return validated_result


class Handler(BaseHTTPRequestHandler):
    def _send_json(self, status_code, data):
        body = json.dumps(data, ensure_ascii=False, indent=2).encode("utf-8")
        self.send_response(status_code)
        self.send_header("Content-Type", "application/json; charset=utf-8")
        self.send_header("Access-Control-Allow-Methods", "GET,POST,OPTIONS")
        self.send_header("Access-Control-Allow-Headers", "Content-Type, Authorization")
        self.end_headers()
        self.wfile.write(body)

    def do_OPTIONS(self):
        self._send_json(200, {"ok": True})

    def do_GET(self):
        if self.path == "/health":
            self._send_json(
                200,
                {
                    "ok": True,
                    "service": "reelpilot-ai-backend",
                    "version": "0.2.0-openai",
                    "model": os.environ.get("OPENAI_MODEL", "gpt-4.1-mini"),
                    "hasOpenAiKey": bool(os.environ.get("OPENAI_API_KEY", "").strip()),
                },
            )
            return

        self._send_json(404, {"ok": False, "error": "Not found"})

    def do_POST(self):
        if self.path != "/generate":
            self._send_json(404, {"ok": False, "error": "Not found"})
            return

        try:
            try:
                content_length = int(self.headers.get("Content-Length", "0"))
            except ValueError:
                self._send_json(400, {"ok": False, "error": "Invalid Content-Length"})
                return
            if content_length < 0:
                self._send_json(400, {"ok": False, "error": "Invalid Content-Length"})
                return
            if content_length > MAX_REQUEST_BYTES:
                self._send_json(413, {"ok": False, "error": "Request body too large"})
                return
            raw_body = (
                self.rfile.read(content_length).decode("utf-8")
                if content_length > 0
                else "{}"
            )
            try:
                payload = json.loads(raw_body or "{}")
            except json.JSONDecodeError:
                self._send_json(400, {"ok": False, "error": "Invalid JSON"})
                return
            if not isinstance(payload, dict):
                self._send_json(400, {"ok": False, "error": "JSON object required"})
                return

            required = ["topic", "platform", "style", "length"]
            missing = [
                key for key in required if not str(payload.get(key) or "").strip()
            ]

            if missing:
                self._send_json(
                    400,
                    {
                        "ok": False,
                        "error": f"Missing required fields: {', '.join(missing)}",
                    },
                )
                return

            try:
                result = call_openai_ai(payload)
                source = "openai"
            except urllib.error.HTTPError as error:
                print(f"AI provider HTTP error: {error.code}")
                self._send_json(
                    502,
                    {
                        "ok": False,
                        "error": "AI provider temporarily unavailable",
                        "details": f"HTTP {error.code}",
                    },
                )
                return
            except Exception:
                print("AI provider request failed")
                self._send_json(
                    502,
                    {
                        "ok": False,
                        "error": "Failed to generate AI response",
                    },
                )
                return

            platform = payload.get("platform")
            result = validate_generation_result(result, payload=payload)
            hashtag_count = len(result["hashtags"].split())
            hashtag_limit = _hashtag_limit_for_platform(platform)

            self._send_json(
                200,
                {
                    "ok": True,
                    "source": source,
                    "result": result,
                    "debug": {
                        "platform": platform,
                        "hashtagCount": hashtag_count,
                        "hashtagLimit": hashtag_limit,
                    },
                },
            )

        except UnicodeDecodeError:
            self._send_json(400, {"ok": False, "error": "UTF-8 JSON required"})
        except Exception:
            self._send_json(500, {"ok": False, "error": "Request failed"})


if __name__ == "__main__":
    server = HTTPServer((HOST, PORT), Handler)
    print(f"ReelPilot AI development backend running on http://{HOST}:{PORT}")
    print(f"Health check: http://localhost:{PORT}/health")
    print(f"Generate: POST http://localhost:{PORT}/generate")
    server.serve_forever()
