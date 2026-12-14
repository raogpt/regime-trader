#!/usr/bin/env python3
"""
fetch_transcripts.py — Drain memory/transcript-queue.json into memory/transcripts/.

The cloud intel run (intel_monitor.py) queues YouTube videos it couldn't get
transcripts for. This script fetches them. YouTube blocks most datacenter
IPs, so it must run either:
  * with a residential proxy configured (see scripts/transcript_client.py:
    WEBSHARE_PROXY_USERNAME/PASSWORD or TRANSCRIPT_PROXY_URL), or
  * on a residential IP — the free default: scripts/local/install.sh sets up
    a twice-daily job on your own computer (scripts/local/transcript_sync.sh).

Queue hygiene:
  * permanent failures (no captions, removed, private) are dropped
  * items older than --max-age-days (by publish date) are dropped
  * items failing more than --max-attempts times are dropped
  * after --block-limit consecutive IP blocks the run stops early
    (no point hammering YouTube; remaining items are kept)

Usage:
    python scripts/fetch_transcripts.py
    python scripts/fetch_transcripts.py --dry-run
    python scripts/fetch_transcripts.py --max-age-days 21 --limit 50

Exit codes: 0 = ok (incl. empty queue), 2 = stopped because IP is blocked.
"""

import argparse
import json
import logging
import sys
import time
from datetime import datetime, timedelta, timezone
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))
from transcript_client import YT_AVAILABLE, build_api, fetch_transcript, proxy_mode  # noqa: E402

logging.basicConfig(
    level=logging.INFO,
    format="%(asctime)s [%(levelname)s] %(message)s",
    stream=sys.stderr,
)
log = logging.getLogger("fetch_transcripts")

REPO_ROOT = Path(__file__).resolve().parent.parent
QUEUE_PATH = REPO_ROOT / "memory" / "transcript-queue.json"
TRANSCRIPTS_DIR = REPO_ROOT / "memory" / "transcripts"


def now_iso() -> str:
    return datetime.now(timezone.utc).strftime("%Y-%m-%dT%H:%M:%SZ")


def load_queue() -> list[dict]:
    if not QUEUE_PATH.exists():
        return []
    return json.loads(QUEUE_PATH.read_text(encoding="utf-8")).get("pending", [])


def save_queue(pending: list[dict]) -> None:
    QUEUE_PATH.write_text(
        json.dumps({"updated": now_iso(), "pending": pending}, indent=2),
        encoding="utf-8",
    )


def is_stale(item: dict, max_age_days: int) -> bool:
    try:
        pub = datetime.strptime(item.get("published", ""), "%Y-%m-%d").replace(tzinfo=timezone.utc)
    except ValueError:
        return False
    return datetime.now(timezone.utc) - pub > timedelta(days=max_age_days)


def main() -> int:
    p = argparse.ArgumentParser(description="Fetch YouTube transcripts from queue")
    p.add_argument("--dry-run", action="store_true", help="Print queue without fetching")
    p.add_argument("--max-age-days", type=int, default=21, help="Drop queued videos older than this")
    p.add_argument("--max-attempts", type=int, default=5, help="Drop items after this many failed attempts")
    p.add_argument("--block-limit", type=int, default=3, help="Stop after N consecutive IP blocks")
    p.add_argument("--limit", type=int, default=25, help="Max videos to attempt this run (0 = all)")
    p.add_argument("--delay", type=float, default=6.0, help="Seconds between requests")
    args = p.parse_args()

    if not YT_AVAILABLE:
        log.error("youtube-transcript-api not installed — pip install youtube-transcript-api")
        return 1

    TRANSCRIPTS_DIR.mkdir(parents=True, exist_ok=True)
    pending = load_queue()
    log.info("Queue has %d item(s); proxy mode: %s", len(pending), proxy_mode())

    # Prune before fetching: already cached or too old to matter.
    kept, pruned_cached, pruned_stale = [], 0, 0
    for item in pending:
        if (TRANSCRIPTS_DIR / f"{item['video_id']}.txt").exists():
            pruned_cached += 1
        elif is_stale(item, args.max_age_days):
            pruned_stale += 1
        else:
            kept.append(item)
    pending = kept

    if args.dry_run:
        print(json.dumps({"status": "dry_run", "would_prune_stale": pruned_stale,
                          "would_prune_cached": pruned_cached, "pending": pending}, indent=2))
        return 0

    api = build_api()
    still_pending: list[dict] = []
    fetched = unavailable = failed = 0
    consecutive_blocks = 0
    blocked_stop = False

    for i, item in enumerate(pending):
        if blocked_stop or (args.limit and i >= args.limit):
            still_pending.append(item)
            continue

        vid = item["video_id"]
        log.info("Fetching %s (%s) …", vid, item.get("title", "")[:60])
        text, status = fetch_transcript(api, vid, item.get("lang", "EN"))

        if status == "ok":
            (TRANSCRIPTS_DIR / f"{vid}.txt").write_text(text, encoding="utf-8")
            log.info("  Saved %d chars", len(text))
            fetched += 1
            consecutive_blocks = 0
        elif status == "unavailable":
            unavailable += 1  # permanent — drop from queue
            consecutive_blocks = 0
        else:
            failed += 1
            item["attempts"] = item.get("attempts", 0) + 1
            item["last_error"] = status
            item["last_attempt"] = now_iso()
            if item["attempts"] < args.max_attempts:
                still_pending.append(item)
            if status == "blocked":
                consecutive_blocks += 1
                if consecutive_blocks >= args.block_limit:
                    log.error("IP blocked %d times in a row — stopping. Configure a residential "
                              "proxy (see scripts/transcript_client.py).", consecutive_blocks)
                    blocked_stop = True
            else:
                consecutive_blocks = 0

        time.sleep(args.delay)

    save_queue(still_pending)
    result = {
        "status": "blocked" if blocked_stop else "ok",
        "proxy_mode": proxy_mode(),
        "fetched": fetched,
        "unavailable_dropped": unavailable,
        "failed": failed,
        "pruned_stale": pruned_stale,
        "pruned_cached": pruned_cached,
        "remaining_in_queue": len(still_pending),
        "timestamp": now_iso(),
    }
    print(json.dumps(result, indent=2))
    return 2 if blocked_stop and fetched == 0 else 0


if __name__ == "__main__":
    sys.exit(main())
