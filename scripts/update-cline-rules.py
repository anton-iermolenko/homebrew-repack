#!/usr/bin/env python3
"""Pin the rules formula to an existing immutable fork release tag."""
import argparse
import hashlib
from pathlib import Path
import re
import urllib.request


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("version", help="Fork version, for example 2026.12.12")
    args = parser.parse_args()
    if not re.fullmatch(r"[1-9]\d{3}\.(?:[1-9]|1[0-2])\.[1-9]\d*", args.version):
        parser.error("Expected year.month.release")
    url = f"https://github.com/anton-iermolenko/klynt-ai-local/archive/refs/tags/fork/{args.version}.tar.gz"
    digest = hashlib.sha256()
    with urllib.request.urlopen(url, timeout=60) as response:
        for block in iter(lambda: response.read(1024 * 1024), b""):
            digest.update(block)
    path = Path(__file__).resolve().parents[1] / "Formula/cline-ai-local-rules.rb"
    text = path.read_text(encoding="utf-8")
    for key, value in (("url", url), ("version", args.version), ("sha256", digest.hexdigest())):
        text, count = re.subn(rf'^  {key} "[^"\n]+"$', f'  {key} "{value}"', text, count=1, flags=re.MULTILINE)
        if count != 1:
            raise SystemExit(f"Could not find stable {key} in formula; no changes written")
    path.write_text(text, encoding="utf-8", newline="\n")
    print(f"Pinned rules to fork/{args.version}; SHA-256 {digest.hexdigest()}")


if __name__ == "__main__":
    main()
