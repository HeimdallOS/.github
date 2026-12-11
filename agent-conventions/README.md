<!-- SPDX-License-Identifier: Apache-2.0 -->
# Agent conventions

Shared instructions for AI coding agents that work on HeimdallOS repositories. Each repository gets an `AGENTS.md` composed from these sources, so an agent knows how the repositories relate, how we commit and license code, and what usually goes wrong.

| Path | What it is |
|---|---|
| `base.md` | Rules for every repository |
| `overlays/` | Additions for a stack (`go`, `dockerfile`), applied where `repos.json` lists them |
| `repos.json` | Which repositories get an `AGENTS.md`, and with which overlays |
| `generate.py` | Composes `AGENTS.md`; Python 3 standard library only |

```sh
./generate.py render heimdall                          # print the generated block
./generate.py apply  heimdall ../heimdall/AGENTS.md    # write it, keeping the repository's own part
./generate.py check  heimdall ../heimdall/AGENTS.md    # exit 1 if the file is out of date
```

A repository keeps its own notes below the `END GENERATED` marker. To add a rule for everyone, change `base.md` or an overlay, then run `apply` in each repository listed in `repos.json`.

Each repository is a copy, not a link to this folder, so an agent sees the rules even without network access. The `agents-md` workflow in each repository reports when its copy is out of date. The check is informational and does not block merging.
