#!/usr/bin/env python3
# SPDX-License-Identifier: Apache-2.0
# Copyright The HeimdallOS Authors.
"""Compose AGENTS.md for a HeimdallOS repository.

The generated block comes from base.md and the overlays listed for the
repository in repos.json. Everything below the END marker in an existing
AGENTS.md belongs to that repository and is kept.

  generate.py render <repo>
  generate.py apply  <repo> <path to AGENTS.md>
  generate.py check  <repo> <path to AGENTS.md>   # exit 1 if stale
"""
import json
import pathlib
import sys

HERE = pathlib.Path(__file__).resolve().parent
BEGIN = ("<!-- BEGIN GENERATED FROM HeimdallOS/.github/agent-conventions. "
         "DO NOT EDIT THIS BLOCK BY HAND. -->\n"
         "<!-- Edit the sources there and run generate.py apply. -->\n\n")
END = "<!-- END GENERATED -->\n"
TAIL_HINT = ("\n<!-- Anything below this line belongs to this repository "
             "and is kept when the block above is regenerated. -->\n")


SPDX_PREFIX = "<!-- SPDX-License-Identifier:"


def source(path):
    """Reads a source file without its SPDX comment, which stays out of AGENTS.md."""
    lines = path.read_text().splitlines(keepends=True)
    while lines and lines[0].startswith(SPDX_PREFIX):
        lines.pop(0)
    return "".join(lines).rstrip()


def render(repo):
    repos = json.loads((HERE / "repos.json").read_text())
    if repo not in repos:
        sys.exit(f"{repo} is not listed in repos.json; add it there first")
    parts = [source(HERE / "base.md")]
    for overlay in repos[repo].get("overlays", []):
        parts.append(source(HERE / "overlays" / f"{overlay}.md"))
    return BEGIN + "\n\n".join(parts) + "\n\n" + END


def split(text):
    if END in text:
        return text.split(END, 1)[1]
    return TAIL_HINT


def main(argv):
    if len(argv) < 2 or argv[0] not in ("render", "apply", "check"):
        sys.exit(__doc__)
    cmd, repo = argv[0], argv[1]
    block = render(repo)
    if cmd == "render":
        sys.stdout.write(block)
        return 0
    if len(argv) < 3:
        sys.exit(f"{cmd} needs the path to AGENTS.md")
    path = pathlib.Path(argv[2])
    current = path.read_text() if path.exists() else ""
    wanted = block + split(current)
    if cmd == "apply":
        path.write_text(wanted)
        return 0
    if current != wanted:
        print(f"{path} is out of date with HeimdallOS/.github/agent-conventions; "
              f"run: generate.py apply {repo} {path}")
        return 1
    return 0


if __name__ == "__main__":
    sys.exit(main(sys.argv[1:]))
