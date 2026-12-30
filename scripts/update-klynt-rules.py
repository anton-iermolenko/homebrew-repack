#!/usr/bin/env python3
"""Pin the rules formula to an existing immutable rules release asset."""
import argparse
import hashlib
from pathlib import Path
import re
import urllib.error
import urllib.request


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("version", help="Rules plugin version, for example 2026.12.37.1")
    args = parser.parse_args()
    if not re.fullmatch(r"[1-9]\d{3}\.(?:[1-9]|1[0-2])\.[1-9]\d*(?:\.[1-9]\d*)?", args.version):
        parser.error("Expected year.month.release or year.month.release.revision")
    url = (
        "https://github.com/anton-iermolenko/klynt-ai-local/releases/download/"
        f"rules/{args.version}/klynt-ai-local-rules-{args.version}.tar.gz"
    )
    digest = hashlib.sha256()
    try:
        with urllib.request.urlopen(url, timeout=60) as response:
            for block in iter(lambda: response.read(1024 * 1024), b""):
                digest.update(block)
    except urllib.error.HTTPError as error:
        raise SystemExit(f"Rules release rules/{args.version} is not downloadable: {error}") from error
    path = Path(__file__).resolve().parents[1] / "Formula/klynt-ai-local-rules.rb"
    text = path.read_text(encoding="utf-8")
    for key, value in (("url", url), ("sha256", digest.hexdigest())):
        text, count = re.subn(rf'^  {key} "[^"\n]+"$', f'  {key} "{value}"', text, count=1, flags=re.MULTILINE)
        if count != 1:
            raise SystemExit(f"Could not find stable {key} in formula; no changes written")
    path.write_text(text, encoding="utf-8", newline="\n")
    print(f"Pinned rules to rules/{args.version}; SHA-256 {digest.hexdigest()}")


if __name__ == "__main__":
    main()
