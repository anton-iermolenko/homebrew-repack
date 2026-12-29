#!/usr/bin/env python3
"""Install the seven opt-in Klynt supplements without replacing unrelated rules."""
import argparse
import datetime
import hashlib
import json
import os
from pathlib import Path
import shutil
import sys
import tempfile
import uuid

PACKAGE = "klynt-ai-local-rules"
NAMES = (
    "01-scope-and-communication.md", "02-workspace-and-evidence.md",
    "03-tools-and-edits.md", "04-recovery-and-continuity.md",
    "05-validation-and-delivery.md", "06-documentation-and-backups.md",
    "07-goal-team-basics.md",
)


def sha(path):
    return hashlib.sha256(Path(path).read_bytes()).hexdigest()


def atomic_json(path, value):
    fd, name = tempfile.mkstemp(prefix="." + path.name + "-", dir=path.parent)
    try:
        with os.fdopen(fd, "w", encoding="utf-8") as stream:
            json.dump(value, stream, indent=2)
            stream.write("\n")
        os.replace(name, path)
    finally:
        if os.path.lexists(name):
            os.unlink(name)


def bundle(source, output, version, revision):
    source, output = Path(source), Path(output)
    files = {name: source / "bootstrap" / ("goal-team-example/rules" if name.startswith("07-") else "rules") / name for name in NAMES}
    for path in files.values():
        if not path.is_file():
            raise ValueError(f"Missing source rule: {path.name}")
    output.mkdir(parents=True, exist_ok=True)
    for name, path in files.items():
        shutil.copyfile(path, output / name)
    atomic_json(output / "manifest.json", {
        "package": PACKAGE, "schema": 1, "version": version, "revision": revision,
        "files": {name: sha(output / name) for name in NAMES},
    })


def load_bundle(path):
    path = Path(path).absolute()
    data = json.loads((path / "manifest.json").read_text(encoding="utf-8"))
    if not isinstance(data, dict) or data.get("package") != PACKAGE or data.get("schema") != 1 or not isinstance(data.get("files"), dict) or set(data["files"]) != set(NAMES):
        raise ValueError("Invalid rules bundle manifest")
    for name in NAMES:
        if sha(path / name) != data["files"][name]:
            raise ValueError(f"Bundle integrity check failed: {name}")
    return path, data


def state_path(target):
    # Outside the active rule directory: metadata must never become instructions.
    return target.parent / ("." + target.name + "." + PACKAGE + ".json")


def load_state(target):
    path = state_path(target)
    if not path.exists():
        return {"package": PACKAGE, "schema": 1, "files": {}}
    data = json.loads(path.read_text(encoding="utf-8"))
    if not isinstance(data, dict) or data.get("package") != PACKAGE or data.get("schema") != 1 or not isinstance(data.get("files"), dict) or not set(data["files"]).issubset(NAMES):
        raise ValueError("Invalid managed-rules state")
    if any(not isinstance(record, dict) or record.get("mode") not in ("link", "copy") for record in data["files"].values()):
        raise ValueError("Invalid managed-rules state entries")
    return data


def owned(path, record):
    if not record or not os.path.lexists(path):
        return False
    if path.is_symlink():
        return record.get("mode") == "link" and os.readlink(path) == record.get("link")
    return path.is_file() and record.get("mode") == "copy" and sha(path) == record.get("sha256")


def install(bundle_path, target, copy=False, replace=False, dry_run=False):
    source, metadata = load_bundle(bundle_path)
    target = Path(target).expanduser().resolve()
    previous = load_state(target)
    conflicts = []
    for name in NAMES:
        path = target / name
        if path.is_dir():
            raise ValueError(f"A directory occupies a rule filename: {name}")
        if os.path.lexists(path) and not owned(path, previous["files"].get(name)):
            if not path.is_file() or sha(path) != metadata["files"][name]:
                conflicts.append(name)
    if conflicts and not replace:
        raise ValueError("Existing or locally edited rules: " + ", ".join(conflicts) + ". Use --replace to back them up and install this bundle.")
    result = {"target": str(target), "version": metadata["version"], "revision": metadata["revision"],
              "rules": len(NAMES), "mode": "copy" if copy else "link", "dryRun": dry_run, "backups": None}
    if dry_run:
        return result
    target.mkdir(parents=True, exist_ok=True)
    if conflicts:
        stamp = datetime.datetime.now(datetime.timezone.utc).strftime("%Y%m%dT%H%M%SZ") + "-" + uuid.uuid4().hex[:8]
        backup = target.parent / ("." + target.name + "." + PACKAGE + "-backups") / stamp
        backup.mkdir(parents=True, mode=0o700)
        os.chmod(backup.parent, 0o700)
        for name in conflicts:
            path = target / name
            if path.is_symlink() and not path.exists():
                (backup / name).symlink_to(path.resolve(strict=False))
            else:
                shutil.copy2(path, backup / name)
        atomic_json(backup / "source.json", {"target": str(target), "replaced": conflicts})
        result["backups"] = str(backup)
    records = {}
    for name in NAMES:
        destination = target / name
        temporary = target / ("." + name + "-" + uuid.uuid4().hex)
        try:
            if copy:
                shutil.copyfile(source / name, temporary)
                os.chmod(temporary, 0o600)
            else:
                temporary.symlink_to(source / name)
            os.replace(temporary, destination)
        finally:
            if os.path.lexists(temporary):
                temporary.unlink()
        records[name] = {"mode": result["mode"], "sha256": metadata["files"][name]}
        if not copy:
            records[name]["link"] = str(source / name)
    atomic_json(state_path(target), {"package": PACKAGE, "schema": 1, "version": metadata["version"],
                                   "revision": metadata["revision"], "files": records})
    return result


def status(bundle_path, target):
    _, metadata = load_bundle(bundle_path)
    target = Path(target).expanduser().resolve()
    state = load_state(target)
    entries = {}
    for name in NAMES:
        path, record = target / name, state["files"].get(name)
        if not path.is_file():
            value = "missing"
        elif sha(path) == metadata["files"][name]:
            value = "current" if owned(path, record) else "unmanaged"
        elif owned(path, record):
            value = "outdated"
        else:
            value = "modified"
        entries[name] = value
    return {"target": str(target), "version": metadata["version"], "revision": metadata["revision"],
            "current": sum(value == "current" for value in entries.values()), "files": entries}


def uninstall(target):
    target = Path(target).expanduser().resolve()
    state = load_state(target)
    kept = []
    for name, record in state["files"].items():
        path = target / name
        if owned(path, record):
            path.unlink()
        elif os.path.lexists(path):
            kept.append(name)
    if kept:
        raise ValueError("Preserved locally changed rules: " + ", ".join(kept))
    state_path(target).unlink(missing_ok=True)
    return {"target": str(target), "uninstalled": True}


def main(argv=None):
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--bundle", type=Path, help="Packaged rules directory (set by the Homebrew launcher)")
    commands = parser.add_subparsers(dest="command", required=True)
    create = commands.add_parser("bundle", help="Build a portable bundle from a Klynt source checkout")
    create.add_argument("--source-root", type=Path, required=True)
    create.add_argument("--output", type=Path, required=True)
    create.add_argument("--version", required=True)
    create.add_argument("--revision", required=True)
    default_target = Path(os.environ.get("KLYNT_DIR") or Path.home() / ".klynt") / "rules"
    for command in ("install", "status", "uninstall"):
        sub = commands.add_parser(command)
        sub.add_argument("--target", type=Path, default=default_target)
        if command == "install":
            sub.add_argument("--copy", action="store_true", help="Use copies for containers or hosts without the Homebrew prefix")
            sub.add_argument("--replace", action="store_true", help="Back up conflicting same-name files before replacement")
            sub.add_argument("--dry-run", action="store_true")
    args = parser.parse_args(argv)
    if args.command in ("install", "status") and args.bundle is None:
        parser.error("--bundle is required outside the Homebrew launcher")
    try:
        if args.command == "bundle":
            bundle(args.source_root, args.output, args.version, args.revision)
            return 0
        if args.command == "install":
            value = install(args.bundle, args.target, args.copy, args.replace, args.dry_run)
        elif args.command == "status":
            value = status(args.bundle, args.target)
        else:
            value = uninstall(args.target)
        print(json.dumps(value, indent=2))
        return 1 if args.command == "status" and value["current"] != len(NAMES) else 0
    except (OSError, ValueError, KeyError) as error:
        print(str(error), file=sys.stderr)
        return 1


if __name__ == "__main__":
    raise SystemExit(main())
