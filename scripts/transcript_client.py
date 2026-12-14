#!/usr/bin/env python3
"""
transcript_client.py — Shared YouTube transcript fetcher with proxy support.

YouTube blocks transcript requests from most cloud/datacenter IPs (this
cloud environment, GitHub-hosted runners, AWS/GCP/Azure). The fix
recommended by youtube-transcript-api is to route requests through a
residential proxy. Configure ONE of the following via environment variables
(cloud environment settings or GitHub Actions secrets):

    WEBSHARE_PROXY_USERNAME / WEBSHARE_PROXY_PASSWORD
        Webshare "Residential" rotating proxy (NOT "Proxy Server"/datacenter).
    TRANSCRIPT_PROXY_URL
        Any HTTP(S) proxy URL, e.g. http://user:pass@host:port
        (used for both http and https).

Note: inside the Claude Code cloud sandbox all egress must go through its
own agent proxy, so a direct connection to a third-party proxy may be
refused there. The GitHub Actions workflow (fetch-transcripts.yml) is the
primary path; the cloud run just picks up the cached files.

With no proxy configured, requests go direct — fine on a home machine /
self-hosted runner, blocked almost everywhere else.

fetch_transcript() returns (text, status) where status is one of:
    "ok"           — transcript fetched
    "blocked"      — IP/bot block; retry later from a better IP / proxy
    "unavailable"  — permanent: no transcript, disabled, private, removed
    "error"        — anything else (transient); retry later
"""

from __future__ import annotations

import logging
import os
import re
from typing import Optional

log = logging.getLogger("transcript_client")

MAX_CHARS = 8000

try:
    from youtube_transcript_api import YouTubeTranscriptApi
    from youtube_transcript_api import _errors as yt_errors
    YT_AVAILABLE = True
except ImportError:  # pragma: no cover
    YouTubeTranscriptApi = None  # type: ignore
    yt_errors = None  # type: ignore
    YT_AVAILABLE = False


def _err_classes(*names: str) -> tuple:
    if yt_errors is None:
        return ()
    return tuple(getattr(yt_errors, n) for n in names if hasattr(yt_errors, n))


BLOCKED_ERRORS = _err_classes("RequestBlocked", "IpBlocked", "PoTokenRequired")
UNAVAILABLE_ERRORS = _err_classes(
    "TranscriptsDisabled",
    "NoTranscriptFound",
    "VideoUnavailable",
    "VideoUnplayable",
    "InvalidVideoId",
    "AgeRestricted",
)


def proxy_mode() -> str:
    """Return which proxy config is active: 'webshare', 'generic' or 'none'."""
    if os.environ.get("WEBSHARE_PROXY_USERNAME") and os.environ.get("WEBSHARE_PROXY_PASSWORD"):
        return "webshare"
    if os.environ.get("TRANSCRIPT_PROXY_URL"):
        return "generic"
    return "none"


def build_api():
    """Construct a YouTubeTranscriptApi, routed through a proxy if configured."""
    if not YT_AVAILABLE:
        raise RuntimeError("youtube-transcript-api not installed")

    mode = proxy_mode()
    if mode != "none":
        # requests lets HTTP(S)_PROXY env vars override session.proxies, which
        # would silently bypass the configured proxy. Ignore env proxies.
        import requests
        session = requests.Session()
        session.trust_env = False
    if mode == "webshare":
        from youtube_transcript_api.proxies import WebshareProxyConfig
        cfg = WebshareProxyConfig(
            proxy_username=os.environ["WEBSHARE_PROXY_USERNAME"],
            proxy_password=os.environ["WEBSHARE_PROXY_PASSWORD"],
        )
        return YouTubeTranscriptApi(proxy_config=cfg, http_client=session)
    if mode == "generic":
        from youtube_transcript_api.proxies import GenericProxyConfig
        url = os.environ["TRANSCRIPT_PROXY_URL"]
        return YouTubeTranscriptApi(
            proxy_config=GenericProxyConfig(http_url=url, https_url=url), http_client=session
        )
    return YouTubeTranscriptApi()


def _join(segments) -> str:
    return re.sub(r"\s+", " ", " ".join(s.text for s in segments)).strip()[:MAX_CHARS]


def fetch_transcript(api, video_id: str, lang: str = "EN") -> tuple[Optional[str], str]:
    """Fetch one transcript. Prefers the video's language, falls back to any."""
    prefs = ["fr", "fr-FR", "en", "en-US"] if lang.upper() == "FR" else ["en", "en-US", "fr", "fr-FR"]
    try:
        transcripts = api.list(video_id)
        try:
            t = transcripts.find_transcript(prefs)
        except Exception:
            t = next(iter(transcripts), None)
            if t is None:
                return None, "unavailable"
        text = _join(t.fetch())
        return (text, "ok") if text else (None, "unavailable")
    except BLOCKED_ERRORS as exc:
        log.warning("Blocked fetching %s: %s", video_id, type(exc).__name__)
        return None, "blocked"
    except UNAVAILABLE_ERRORS as exc:
        log.info("No transcript for %s: %s", video_id, type(exc).__name__)
        return None, "unavailable"
    except Exception as exc:  # network, parse, proxy errors
        log.warning("Error fetching %s: %s: %s", video_id, type(exc).__name__, str(exc)[:200])
        return None, "error"
