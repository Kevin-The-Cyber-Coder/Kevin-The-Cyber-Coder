#!/usr/bin/env python3
"""Generate glassmorphism GitHub statistics cards from live GitHub data.

Used by .github/workflows/stats.yml. Requires GITHUB_TOKEN with access to the
GitHub GraphQL API. Falls back to the REST API (and finally to an honest
"unavailable" state) if a request fails.
"""

from __future__ import annotations

import json
import os
import sys
import time
import urllib.error
import urllib.request
from collections import Counter
from pathlib import Path
from xml.sax.saxutils import escape

LOGIN = os.environ.get("GITHUB_LOGIN", "Kevin-The-Cyber-Coder")
TOKEN = os.environ.get("GITHUB_TOKEN", "").strip()
OUT = Path("dist")
OUT.mkdir(parents=True, exist_ok=True)

PALETTES = {
    "dark": {
        "text": "#F8FAFC",
        "muted": "#94A3B8",
        "sky": "#38BDF8",
        "blue": "#2563EB",
        "violet": "#8B5CF6",
        "glass1": "0.10",
        "glass2": "0.03",
        "stroke_sky": "0.65",
        "stroke_blue": "0.32",
        "stroke_violet": "0.55",
    },
    "light": {
        "text": "#0B1226",
        "muted": "#475569",
        "sky": "#0EA5E9",
        "blue": "#2563EB",
        "violet": "#7C3AED",
        "glass1": "0.82",
        "glass2": "0.42",
        "stroke_sky": "0.65",
        "stroke_blue": "0.32",
        "stroke_violet": "0.55",
    },
}

GRAPHQL = """
query($login: String!) {
  user(login: $login) {
    followers { totalCount }
    contributionsCollection {
      contributionCalendar {
        totalContributions
        weeks { contributionDays { date contributionCount } }
      }
    }
    repositories(first: 100, privacy: PUBLIC, ownerAffiliations: OWNER) {
      totalCount
      pageInfo { hasNextPage endCursor }
      nodes { stargazerCount primaryLanguage { name } }
    }
  }
}
"""

GRAPHQL_NEXT_REPOS = """
query($login: String!, $cursor: String!) {
  user(login: $login) {
    repositories(first: 100, after: $cursor, privacy: PUBLIC, ownerAffiliations: OWNER) {
      pageInfo { hasNextPage endCursor }
      nodes { stargazerCount primaryLanguage { name } }
    }
  }
}
"""


def request_json(url: str, payload: dict | None = None, attempts: int = 3) -> dict:
    headers = {
        "Accept": "application/vnd.github+json",
        "User-Agent": "kevin-profile-stats",
        "X-GitHub-Api-Version": "2022-11-28",
    }
    if TOKEN:
        headers["Authorization"] = f"Bearer {TOKEN}"
    data = None
    if payload is not None:
        data = json.dumps(payload).encode("utf-8")
        headers["Content-Type"] = "application/json"

    last_error: Exception | None = None
    for attempt in range(attempts):
        req = urllib.request.Request(url, data=data, headers=headers, method="POST" if data else "GET")
        try:
            with urllib.request.urlopen(req, timeout=30) as response:
                return json.loads(response.read().decode("utf-8"))
        except urllib.error.HTTPError:
            # Auth/rate-limit errors are resolved by the caller's fallback chain.
            raise
        except Exception as exc:  # noqa: BLE001 - retry transient network failures
            last_error = exc
            if attempt < attempts - 1:
                time.sleep(1.5 * (attempt + 1))
    raise last_error if last_error else RuntimeError("request failed")


def streak_stats(days: list[tuple[str, int]]) -> tuple[int, int]:
    """Return (current streak, longest streak) from contribution days."""
    days = sorted(days)
    longest = 0
    run = 0
    for _, count in days:
        if count > 0:
            run += 1
            longest = max(longest, run)
        else:
            run = 0

    current = 0
    for _, count in reversed(days):
        if count > 0:
            current += 1
        elif current == 0:
            # Today may not have contributions yet; keep the streak alive
            # from yesterday, but stop on the first real gap.
            continue
        else:
            break
    return current, longest


def top_languages(nodes: list[dict], limit: int = 5) -> list[tuple[str, int]]:
    counts: Counter[str] = Counter()
    for node in nodes:
        lang = node.get("primaryLanguage") or {}
        name = lang.get("name")
        if name:
            counts[name] += 1
    return counts.most_common(limit)


def collect_stats() -> dict:
    stats = {
        "contributions": None,
        "current_streak": None,
        "longest_streak": None,
        "public_repos": None,
        "followers": None,
        "stars": None,
        "languages": [],
        "source": "stats temporarily unavailable",
    }

    try:
        data = request_json(
            "https://api.github.com/graphql",
            {"query": GRAPHQL, "variables": {"login": LOGIN}},
        )
        if "errors" in data:
            raise RuntimeError(str(data["errors"])[:300])
        user = data["data"]["user"]
        if not user:
            raise RuntimeError("GitHub user not found")

        calendar = user["contributionsCollection"]["contributionCalendar"]
        stats["contributions"] = int(calendar["totalContributions"])
        days = [
            (day["date"], int(day["contributionCount"]))
            for week in calendar["weeks"]
            for day in week["contributionDays"]
        ]
        stats["current_streak"], stats["longest_streak"] = streak_stats(days)
        stats["followers"] = int(user["followers"]["totalCount"])

        repos = user["repositories"]
        stats["public_repos"] = int(repos["totalCount"])
        nodes = list(repos["nodes"])
        page_info = repos["pageInfo"]
        while page_info.get("hasNextPage"):
            page = request_json(
                "https://api.github.com/graphql",
                {
                    "query": GRAPHQL_NEXT_REPOS,
                    "variables": {"login": LOGIN, "cursor": page_info["endCursor"]},
                },
            )
            if "errors" in page:
                break
            repo_page = page["data"]["user"]["repositories"]
            nodes.extend(repo_page["nodes"])
            page_info = repo_page["pageInfo"]

        stats["stars"] = sum(int(n.get("stargazerCount") or 0) for n in nodes)
        stats["languages"] = top_languages(nodes)
        stats["source"] = "GitHub GraphQL API"
        return stats
    except Exception as exc:  # noqa: BLE001 - fall back to REST below
        print(f"GraphQL stats failed: {exc}", file=sys.stderr)

    # REST fallback: repositories, followers, stars and languages still work.
    try:
        user = request_json(f"https://api.github.com/users/{LOGIN}")
        stats["followers"] = int(user.get("followers") or 0)
        stats["public_repos"] = int(user.get("public_repos") or 0)

        nodes: list[dict] = []
        page = 1
        while page <= 10:
            repos = request_json(
                f"https://api.github.com/users/{LOGIN}/repos?per_page=30&page={page}&type=owner"
            )
            if not isinstance(repos, list) or not repos:
                break
            nodes.extend(
                {
                    "stargazerCount": repo.get("stargazers_count", 0),
                    "primaryLanguage": {"name": repo.get("language")} if repo.get("language") else None,
                }
                for repo in repos
            )
            if len(repos) < 30:
                break
            page += 1

        stats["stars"] = sum(int(n.get("stargazerCount") or 0) for n in nodes)
        stats["languages"] = top_languages(nodes)
        stats["source"] = "GitHub REST API (contribution data unavailable)"
    except Exception as exc:  # noqa: BLE001 - keep an honest placeholder
        print(f"REST stats failed: {exc}", file=sys.stderr)
        stats["source"] = "stats temporarily unavailable"

    # Public contribution calendar fallback (no extra token scope required).
    try:
        data = request_json(
            f"https://github-contributions-api.jogruber.de/v4/{LOGIN}?y=last"
        )
        days = [
            (item["date"], int(item["count"]))
            for item in (data.get("contributions") or [])
            if item.get("date") and item.get("count") is not None
        ]
        if days:
            stats["contributions"] = sum(count for _, count in days)
            stats["current_streak"], stats["longest_streak"] = streak_stats(days)
            if stats["source"].startswith("GitHub REST API"):
                stats["source"] = "GitHub REST API + public contribution data"
            elif stats["source"].startswith("stats temporarily"):
                stats["source"] = "Public contribution data (repository stats unavailable)"
    except Exception as exc:  # noqa: BLE001 - contribution data stays unavailable
        print(f"Public contribution data failed: {exc}", file=sys.stderr)

    return stats


def svg(pal: dict, stats: dict) -> str:
    def num(value, suffix=""):
        return "—" if value is None else f"{value:,}{suffix}"

    contributions = num(stats["contributions"])
    contrib_sub = "last 12 months" if stats["contributions"] is not None else "data unavailable"
    current = num(stats["current_streak"])
    longest = stats["longest_streak"]
    streak_sub = f"days · longest {longest:,}" if longest is not None else "data unavailable"
    repos = num(stats["public_repos"])
    if stats["followers"] is None or stats["stars"] is None:
        repo_sub = "data unavailable"
    else:
        repo_sub = f"followers {stats['followers']:,} · stars {stats['stars']:,}"

    cards = [
        ("CONTRIBUTIONS", contributions, contrib_sub, "bars"),
        ("CURRENT STREAK", current, streak_sub, "flame"),
        ("REPOSITORIES", repos, repo_sub, "repo"),
    ]

    icons = {
        "bars": f"""
          <g fill="none" stroke="{pal['sky']}" stroke-width="3" stroke-linecap="round">
            <path d="M0 26 v-10"/><path d="M10 26 v-18"/><path d="M20 26 v-26"/>
          </g>""",
        "flame": f"""
          <g fill="none" stroke="{pal['violet']}" stroke-width="3" stroke-linecap="round" stroke-linejoin="round">
            <path d="M12 28 c-10 -4 -12 -14 -6 -20 c1 6 4 8 6 10 c0 -8 5 -12 9 -18 c7 9 8 20 -1 26 c3 -1 5 -3 6 -6"/>
          </g>""",
        "repo": f"""
          <g fill="none" stroke="{pal['sky']}" stroke-width="3" stroke-linecap="round" stroke-linejoin="round">
            <path d="M4 4 h14 a4 4 0 0 1 4 4 v20 h-16 a4 4 0 0 1 -4 -4 v-16 a4 4 0 0 1 4 -4 z"/>
            <path d="M4 22 a4 4 0 0 1 4 -4 h14"/>
          </g>""",
    }

    card_svg = []
    for i, (label, value, sub, icon) in enumerate(cards):
        x = 30 + i * 320
        y = 30
        card_svg.append(
            f"""
  <g>
    <rect x="{x}" y="{y}" width="300" height="180" rx="24" fill="url(#glass)" stroke="url(#stroke)"/>
    <text x="{x + 24}" y="{y + 38}" font-family="'Inter','Segoe UI',Arial,sans-serif" font-size="11" font-weight="700" letter-spacing="2.6" fill="{pal['sky']}">{label}</text>
    <text x="{x + 24}" y="{y + 106}" font-family="'Bodoni Moda','Didot','Playfair Display',Georgia,serif" font-size="54" font-weight="700" fill="{pal['text']}">{escape(value)}</text>
    <text x="{x + 24}" y="{y + 138}" font-family="'Inter','Segoe UI',Arial,sans-serif" font-size="12" fill="{pal['muted']}">{escape(sub)}</text>
    <g transform="translate({x + 246} {y + 30}) scale(0.9)">{icons[icon]}</g>
  </g>"""
        )

    lang_svg = []
    languages = stats["languages"]
    if languages:
        widths = [max(76, len(name) * 7 + 38) for name, _ in languages]
        gap = 10
        total = sum(widths) + gap * (len(widths) - 1)
        cx = (1000 - total) / 2
        muted = pal["muted"]
        lang_svg.append(
            f'<text x="500" y="248" text-anchor="middle" font-family="\'Inter\',\'Segoe UI\',Arial,sans-serif" font-size="10" font-weight="700" letter-spacing="3" fill="{muted}">TOP LANGUAGES</text>'
        )
        for (name, _count), width in zip(languages, widths):
            lang_svg.append(
                f"""
  <rect x="{cx:.1f}" y="262" width="{width}" height="30" rx="15" fill="{pal['sky']}" fill-opacity="0.10" stroke="{pal['sky']}" stroke-opacity="0.35"/>
  <text x="{cx + width / 2:.1f}" y="282" text-anchor="middle" font-family="'Inter','Segoe UI',Arial,sans-serif" font-size="11" font-weight="700" fill="{pal['text']}">{escape(name)}</text>"""
            )
            cx += width + gap

    source = escape(stats["source"])
    return f"""<svg xmlns="http://www.w3.org/2000/svg" width="1000" height="320" viewBox="0 0 1000 320" role="img" aria-label="GitHub statistics for {escape(LOGIN)}">
  <defs>
    <linearGradient id="glass" x1="0" y1="0" x2="1" y2="1"><stop offset="0" stop-color="#FFFFFF" stop-opacity="{pal['glass1']}"/><stop offset="1" stop-color="#FFFFFF" stop-opacity="{pal['glass2']}"/></linearGradient>
    <linearGradient id="stroke" x1="0" y1="0" x2="1" y2="1"><stop offset="0" stop-color="{pal['sky']}" stop-opacity="{pal['stroke_sky']}"/><stop offset="0.5" stop-color="{pal['blue']}" stop-opacity="{pal['stroke_blue']}"/><stop offset="1" stop-color="{pal['violet']}" stop-opacity="{pal['stroke_violet']}"/></linearGradient>
    <filter id="blur" x="-60%" y="-60%" width="220%" height="220%"><feGaussianBlur stdDeviation="50"/></filter>
  </defs>
  <circle cx="930" cy="20" r="160" fill="{pal['violet']}" opacity="0.10" filter="url(#blur)"/>
  <circle cx="70" cy="300" r="180" fill="{pal['sky']}" opacity="0.09" filter="url(#blur)"/>
  {''.join(card_svg)}
  {''.join(lang_svg)}
  <text x="500" y="314" text-anchor="middle" font-family="'JetBrains Mono',Consolas,monospace" font-size="9" fill="{pal['muted']}">{source} · refreshed by GitHub Actions</text>
</svg>
"""


def main() -> int:
    stats = collect_stats()
    for name, pal in PALETTES.items():
        path = OUT / f"stats-{name}.svg"
        path.write_text(svg(pal, stats), encoding="utf-8")
        print(f"wrote {path}")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
