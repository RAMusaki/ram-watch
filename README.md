# RAM Watch

**Web page change monitor with AI summaries, delivered to Telegram.**
Part of the RAM project series by [RAMusaki](https://github.com/RAMusaki).

![tests](https://github.com/RAMusaki/ram-watch/actions/workflows/tests.yml/badge.svg)
![python](https://img.shields.io/badge/python-3.10%2B-3776AB)
![license](https://img.shields.io/badge/license-MIT-blue)

RAM Watch keeps an eye on the pages you care about: pricing, terms of service, release lists, documentation. When the *meaning* of a page changes, you get a short Telegram message saying what changed and how much it matters. Noise like timestamps, menus and counters is filtered out.

```
🔴 RAM WATCH · IMPORTANT
Test pricing page

Pro plan price went up from 9 to 12 $ per month; the 14-day refund clause was removed.

Removed:
− Pro plan: 9 $ per month
− Refunds within 14 days
Added:
+ Pro plan: 12 $ per month
```

## Features

- **Smart extraction**: keeps the main content and drops navigation, footers and scripts. Falls back to `<noscript>` for JavaScript-heavy docs sites, and supports a CSS `selector` per page.
- **Noise filter**: ignores "updated N minutes ago", view counters, copyright lines, plus your own `ignore` patterns.
- **AI summary in plain language**, with an importance level: 🔴 IMPORTANT (money, limits, terms, deadlines, shutdowns), 🟡 NOTICE, ⚪ INFO.
- **Free AI**: runs locally through [Ollama](https://ollama.com) by default, so page text never leaves your computer. The Gemini API free tier is an optional fallback.
- **Rules as a safety net**: changes that mention money, terms or deadlines are rated at least NOTICE, even if the AI misjudges them.
- **The real diff is always shown under the summary**, so you can check what the AI says.
- Per-page check interval and notification threshold (`notify_min`).
- Works without AI: if no model is available, you still get the changed lines.

## Quick start

```bash
git clone https://github.com/RAMusaki/ram-watch.git
cd ram-watch
python -m pip install -r requirements.txt
cp .env.example .env        # Windows: copy .env.example .env
```

1. Create a bot with [@BotFather](https://t.me/BotFather) and put its token in `.env` (`TELEGRAM_BOT_TOKEN=`).
2. Send `/start` to your bot, run `python watch.py --get-chat-id` and put the number in `.env` (`TELEGRAM_CHAT_ID=`).
3. Optional, for AI summaries: install Ollama, then run `ollama pull qwen2.5:7b` and set `OLLAMA_MODEL=qwen2.5:7b` in `.env`.
4. Check that everything works:
   ```bash
   python watch.py --test-telegram
   python watch.py --test-ai
   python watch.py --all          # first run saves snapshots
   ```

Never commit or share your `.env`.

## Usage

| Command | What it does |
|---|---|
| `python watch.py` | check pages whose interval has passed |
| `python watch.py --all` | check all pages now |
| `python watch.py --check ID` | check one page |
| `python watch.py --list` | list pages and last check times |
| `python watch.py --dry-run --all` | check without sending or saving |
| `python watch.py --dump ID` | save raw HTML for debugging |
| `python watch.py --wipe` | delete all snapshots and history |

Pages are configured in [`watchlist.yaml`](watchlist.yaml):

```yaml
pages:
  - id: gemini-prices
    name: Gemini API pricing
    url: https://ai.google.dev/gemini-api/docs/pricing
    every_hours: 24
    notify_min: NOTICE        # optional: skip INFO-level changes
    selector: main .content   # optional: CSS selector of the block to watch
    ignore: ["^Last edited"]  # optional: regex lines to ignore
```

To run it automatically on Windows, schedule `run_watch.bat` with Task Scheduler, for example hourly. Each page is still checked no more often than its `every_hours`.

## How it works

```
fetch → extract main text → normalize → hash ──(same)──▶ skip
                                          │
                                       (changed)
                                          ▼
                     diff → AI summary + rules → level → Telegram
```

Snapshots and a short change history are stored in `state/` as JSON.

## Security

- Only `http`/`https` URLs. Private, loopback, link-local and cloud metadata addresses are blocked, and **every redirect hop is re-checked** (SSRF protection).
- Respects `robots.txt`. Page size is capped and requests time out.
- Only the diff is sent to the AI, never the whole page. The prompt marks page text as untrusted data, so instructions hidden inside a page are not followed.
- Messages are HTML-escaped before sending to Telegram.
- Secrets live only in `.env`, which is git-ignored.

Known limitation: DNS checks happen before the request, so a host that changes its DNS answer between the check and the connection (DNS rebinding) is not fully covered. This is acceptable for a personal tool, not for a public multi-user service.

## Tests

```bash
pip install pytest
pytest -q
```

The tests need no network access: fetching, Telegram and the AI are stubbed. GitHub Actions runs them on Python 3.10 and 3.12.

## Roadmap

- Online mode on a schedule (GitHub Actions) for when your PC is off
- Telegram bot commands: `/add`, `/list`, `/remove`
- Topic watching: follow a subject across news sources, not just single pages

---

### Кратко по-русски

RAM Watch следит за выбранными страницами (цены, условия, списки релизов, документация) и при изменении смысла присылает в Telegram короткую ИИ-сводку с уровнем важности. По умолчанию ИИ работает локально через Ollama: бесплатно, текст страниц никуда не уходит. Установка описана выше в «Quick start». Интерфейс программы на русском.

## License

[MIT](LICENSE)
