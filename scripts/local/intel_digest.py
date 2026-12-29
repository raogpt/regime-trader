#!/usr/bin/env python3
"""intel_digest.py — turn intel_monitor JSON into a readable Markdown digest.

Usage: python3 scripts/local/intel_digest.py <intel.json> <digest.md>

Used by youtube_intel.sh so the headless Claude run only needs Read access
(no shell/python), even when the JSON holds 150+ items and long transcripts.
"""
import json
import sys
import textwrap
from collections import Counter

src, dst = sys.argv[1], sys.argv[2]
d = json.load(open(src, encoding="utf-8"))
items = d.get("new_items") or []
yt = [i for i in items if i.get("type") == "youtube"]
blogs = [i for i in items if i.get("type") != "youtube"]

out = [f"# Intel digest — {d.get('check_date')} ({len(items)} items)", ""]
kinds = Counter(i.get("content_kind") for i in yt)
out.append(f"YouTube: {len(yt)} items — " + ", ".join(f"{k}={v}" for k, v in kinds.items()))
out.append(f"Sources with no new items / failed: {', '.join(d.get('no_new_items') or [])}")
out += ["", "## YouTube (full content)", ""]
for i in yt:
    out.append(f"### [{i.get('content_kind')}] {i['source']} — {i['title']} ({i['published'][:10]}) id={i['entry_id']}")
    # Full transcripts are one huge line: wrap them so the Read tool can page through to the end.
    text = (i.get("content_excerpt") or "(title only)").strip()
    out += [w for ln in text.splitlines() for w in (textwrap.wrap(ln, 500) or [""])]
    out.append("[end of item]")
    out.append("")
out += ["## Blogs / news", ""]
for i in blogs:
    ex = (i.get("content_excerpt") or "").replace("\n", " ").strip()
    lim = 150 if i["source"].startswith(("Motley Fool", "Seeking Alpha")) else 700
    out.append(f"- **{i['source']}** ({i['published'][:10]}) {i['title']}" + (f" — {ex[:lim]}" if ex and ex != i["title"] else ""))
open(dst, "w", encoding="utf-8").write("\n".join(out) + "\n")
print(f"digest: {len(yt)} youtube, {len(blogs)} blog -> {dst}")
