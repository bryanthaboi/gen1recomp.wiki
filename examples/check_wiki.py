#!/usr/bin/env python3
"""Check local wiki pages/anchors, raw example targets, and JSON blocks.

Run from any directory: python3 /path/to/wiki/examples/check_wiki.py
This is a structural check, not a Lua or gameplay test. External URLs are
not fetched; raw wiki example links are checked against this checkout.
"""
from pathlib import Path
from urllib.parse import unquote, urlsplit
import json
import re
import sys
import unicodedata

ROOT = Path(__file__).resolve().parents[1]


def fences(text):
    found = []
    lines = text.splitlines()
    active = None
    for line_no, line in enumerate(lines, 1):
        match = re.match(r"^\s*```([^`]*)$", line)
        if match:
            if active is None:
                active = [match.group(1).strip(), line_no, []]
            else:
                found.append((active[0], active[1], "\n".join(active[2])))
                active = None
        elif active is not None:
            active[2].append(line.lstrip() if line.startswith("   ") else line)
    return found, active


def prose(text):
    out = []
    inside = False
    for line in text.splitlines():
        if re.match(r"^\s*```", line):
            inside = not inside
            out.append("")
        else:
            out.append("" if inside else line)
    return "\n".join(out)


def slug(text):
    text = re.sub(r"\[([^]]+)\]\([^)]+\)", r"\1", text)
    text = re.sub(r"<[^>]+>", "", text).lower()
    return "".join(c for c in text if c in " _-" or unicodedata.category(c)[0] in "LN").replace(" ", "-")


def anchors(text):
    text = prose(text)
    result = set(re.findall(r'<a\s+(?:id|name)=["\']([^"\']+)["\']', text))
    seen = {}
    for heading in re.findall(r"^#{1,6} +(.+?)(?: +#+)?$", text, re.M):
        base = slug(heading)
        count = seen.get(base, 0)
        seen[base] = count + 1
        result.add(base if count == 0 else f"{base}-{count}")
    return result


def main():
    pages = sorted(ROOT.glob("*.md"))
    content = {p: p.read_text() for p in pages}
    errors = []
    checked = json_count = raw_count = 0
    for page, body in content.items():
        blocks, unfinished = fences(body)
        if unfinished:
            errors.append(f"{page.name}:{unfinished[1]} unclosed code fence")
        for language, line, code in blocks:
            # Complete JSON objects/arrays are checkable. Clearly labeled
            # member fragments in advanced reference are not full documents.
            if language == "json" and code.lstrip().startswith(("{", "[")):
                try:
                    json.loads(code)
                    json_count += 1
                except json.JSONDecodeError as exc:
                    errors.append(f"{page.name}:{line} invalid complete JSON: {exc}")
        table_width = None
        for line_no, row in enumerate(prose(body).splitlines(), 1):
            if row.strip().startswith("|"):
                width = len(re.split(r"(?<!\\)\|", row.strip()))
                if table_width is None:
                    table_width = width
                elif width != table_width:
                    errors.append(f"{page.name}:{line_no} table column count differs")
            else:
                table_width = None
        for match in re.finditer(r"\[[^]\n]*\]\(([^)\s]+)\)", prose(body)):
            target = match.group(1)
            parsed = urlsplit(target)
            if parsed.scheme or parsed.netloc:
                prefix = "/wiki/bryanthaboi/gen1recomp/"
                if parsed.netloc == "raw.githubusercontent.com" and parsed.path.startswith(prefix):
                    raw_count += 1
                    local = ROOT / unquote(parsed.path[len(prefix):])
                    if not local.is_file():
                        errors.append(f"{page.name}: missing raw example {target}")
                continue
            checked += 1
            name = unquote(parsed.path)
            destination = (page.parent / name) if name else page
            if not destination.exists() and name:
                destination = page.parent / (name + ".md")
            if not destination.exists():
                errors.append(f"{page.name}: missing page/file {target}")
                continue
            if parsed.fragment and destination.suffix == ".md":
                fragment = unquote(parsed.fragment)
                if fragment not in anchors(destination.read_text()):
                    errors.append(f"{page.name}: missing heading {target}")
    print(f"Checked {len(pages)} pages, {checked} local links, {raw_count} raw example targets, {json_count} complete JSON blocks")
    for message in errors:
        print(message)
    print(f"{len(errors)} structural errors")
    return bool(errors)


if __name__ == "__main__":
    sys.exit(main())
