#!/usr/bin/env python3

import argparse
import subprocess
import sys
from pathlib import Path


def git(repo, *args):
    return subprocess.run(
        ["git", "--no-optional-locks", "-C", str(repo), *args],
        capture_output=True,
        text=True,
        errors="replace",
    )


def repositories(directory):
    # A linked worktree or a submodule can have a .git file instead of a directory.
    for path in [directory, *sorted(directory.iterdir())]:
        if not path.is_dir() or path.name == ".git":
            continue
        if (path / ".git").exists():
            yield path, False
        elif (path / "HEAD").is_file() and (path / "objects").is_dir():
            result = git(path, "rev-parse", "--is-bare-repository")
            if result.stdout.strip() == "true":
                yield path, True


def describe_status(output):
    headers = {}
    dirty = False
    conflicts = False
    records = iter(output.split("\0"))
    for record in records:
        if record.startswith("# "):
            key, value = record[2:].split(" ", 1)
            headers[key] = value
        elif record:
            dirty = True
            conflicts |= record.startswith("u ")
            if record.startswith("2 "):
                next(records)  # The original pathname is a separate NUL-delimited field.

    branch = headers["branch.head"]
    upstream = headers.get("branch.upstream")
    if headers["branch.oid"] == "(initial)":
        sync = "no commits yet"
    elif branch == "(detached)":
        branch = f"detached HEAD at {headers['branch.oid'][:12]}"
        sync = "no branch to sync"
    elif upstream is None:
        sync = "no upstream"
    elif "branch.ab" not in headers:
        sync = f"upstream unavailable ({upstream})"
    else:
        ahead, behind = map(int, headers["branch.ab"].split())
        behind = -behind
        if ahead and behind:
            sync = f"merge ({ahead} ahead, {behind} behind {upstream})"
        elif ahead:
            sync = f"push ({ahead} ahead of {upstream})"
        elif behind:
            sync = f"pull ({behind} behind {upstream})"
        else:
            sync = f"synced with {upstream}"

    changes = "uncommitted changes" if dirty else "clean"
    if conflicts:
        changes += ", unresolved conflicts"
    return f"[{branch}] {sync} | {changes}"


def main():
    parser = argparse.ArgumentParser(
        description="Report Git status for the current directory and its immediate subdirectories."
    )
    parser.add_argument("-f", "--fetch", action="store_true", help="fetch all remotes before reporting")
    args = parser.parse_args()

    directory = Path.cwd()
    try:
        repos = list(repositories(directory))
    except OSError as error:
        parser.exit(1, f"{error}\n")
    if not repos:
        print("No Git repositories found.")
        return 0

    fetch_failures = set()
    if args.fetch:
        for repo, _ in repos:
            result = git(repo, "fetch", "--all", "--quiet")
            if result.returncode:
                fetch_failures.add(repo)
                print(f"{repo.relative_to(directory)}: {result.stderr.strip()}", file=sys.stderr)

    failed = bool(fetch_failures)
    for repo, bare in repos:
        name = repo.relative_to(directory)
        fetch_note = " | fetch failed" if repo in fetch_failures else ""
        if bare:
            print(f"{name}: bare repository{fetch_note}")
            continue

        result = git(repo, "status", "--porcelain=v2", "-z", "--branch", "--ahead-behind", "--untracked-files=normal")
        if result.returncode:
            print(f"{name}: status failed{fetch_note}")
            print(f"{name}: {result.stderr.strip()}", file=sys.stderr)
            failed = True
        else:
            print(f"{name}: {describe_status(result.stdout)}{fetch_note}")
    return int(failed)


if __name__ == "__main__":
    sys.exit(main())
