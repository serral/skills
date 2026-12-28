# serral/skills
[![FOSSA Status](https://app.fossa.com/api/projects/git%2Bgithub.com%2Fserral%2Fskills.svg?type=shield)](https://app.fossa.com/projects/git%2Bgithub.com%2Fserral%2Fskills?ref=badge_shield)


Personally curated Claude Code skills, vendored from four vetted upstream
repos. Exposed as a Claude Code plugin marketplace **and** a flat `skills/`
tree, with a sync workflow that keeps everything pinned, scanned, and
reviewed.

Focus areas: **security, secdevops, devops, kubernetes, AWS, terraform,
backend, frontend, fullstack.**

## Install

```bash
# In Claude Code:
/plugin marketplace add serral/skills

# Then install whichever bundles you want:
/plugin install security-core@serralSkills
/plugin install secdevops-core@serralSkills
/plugin install infra-core@serralSkills
/plugin install devops-core@serralSkills
/plugin install backend-core@serralSkills
/plugin install frontend-core@serralSkills
/plugin install fullstack-core@serralSkills
```

Or, for a single skill without committing to a bundle, symlink it directly:

```bash
ln -s /path/to/this/repo/skills/security-auditor ~/.claude/skills/security-auditor
```

## Plugin bundles

| Bundle | Skills | Description |
|---|---|---|
| `security-core` | 8 | Auditor, secure-code-guardian, code-reviewer, security-reviewer, api-security-testing, production-code-audit, PoC generation, vulnerability patching |
| `secdevops-core` | 9 | STRIDE, attack trees, SAST, k8s security policies, GitOps, secrets-management, isolated dependency management |
| `infra-core` | 4 | Terraform, CloudFormation, Kubernetes, multi-cloud architecture |
| `devops-core` | 7 | DevOps/SRE, monitoring, GH Actions, deployment pipelines, runbooks, cost-opt |
| `backend-core` | 3 | FastAPI, NestJS, Go |
| `frontend-core` | 2 | React, Next.js |
| `fullstack-core` | 1 | Fullstack guardian |

Total: **34 skills.** See `NOTICE` for per-skill upstream attribution and
pinned SHAs.

## Vetting policy

Every skill in this repo has been:

1. Read in full (the SKILL.md must be reviewable in <5 min).
2. Scanned with `grep -nE '(curl |wget |base64 -d|password.*://|http[s]?://[^ )"]*\.(zip|tar|exe))' SKILL.md` — any hits are recorded under `vetting_flags` in the corresponding `vendor/*.lock`. All current flags are benign instructional examples (health-check curls, ArgoCD password idiom).
3. Confirmed not to fetch external content at runtime.
4. Pinned to a specific upstream commit SHA in `vendor/*.lock`.

Updates are gated: `scripts/sync.sh` re-pulls upstream, regenerates the
content, runs `uvx snyk-agent-scan@latest`, and produces a diff for review. The
`.github/workflows/audit.yml` workflow blocks PRs on any new vetting hit.

## Layout

```
.
├── .claude-plugin/marketplace.json   # marketplace manifest
├── plugins/<bundle>/                 # plugin manifests + symlink trees into skills/
├── skills/<skill>/SKILL.md           # canonical vendored content
├── vendor/<repo>.lock                # per-source pinned SHA + per-skill provenance + vetting flags
├── scripts/
│   ├── sync.sh                       # re-pull upstreams, copy tracked skills, audit, diff
│   ├── audit.sh                      # run snyk-agent-scan + grep checks
│   └── manifest.py                   # regenerate marketplace.json from plugins/
├── .github/workflows/{audit,sync}.yml
└── NOTICE                            # upstream attribution
```

## Sync workflow

```bash
# Manual sync, locally:
bash scripts/sync.sh

# CI: a weekly cron in .github/workflows/sync.yml opens a PR titled
# "chore: upstream sync <date>". Audit job runs on every PR.
```

Every sync (manual or CI) gets a `CHANGELOG.md` entry before merge - the sync
PR template, the add-a-skill checklist, and `docs/SYNC_REVIEW.md` §8 all enforce
this. See [Keeping the CHANGELOG current](docs/OPERATIONS.md#keeping-the-changelog-current).

## Documentation

- [`docs/OPERATIONS.md`](docs/OPERATIONS.md) — runbook for adding skills,
  per-upstream quirks, audit/pre-commit notes, push gotchas.
- [`docs/SYNC_REVIEW.md`](docs/SYNC_REVIEW.md) — human checklist for
  reviewing weekly upstream sync PRs (supply-chain gate on top of the
  automated audit).
- [`CHANGELOG.md`](CHANGELOG.md) — release history; updated on every sync and
  import (see *Keeping the CHANGELOG current* in OPERATIONS).
- [`NOTICE`](NOTICE) — per-upstream attribution and pinned SHAs.

## Upstream sources

- [`jeffallan/claude-skills`](https://github.com/jeffallan/claude-skills) — MIT — 15 skills
- [`wshobson/agents`](https://github.com/wshobson/agents) — MIT — 12 skills
- [`sickn33/antigravity-awesome-skills`](https://github.com/sickn33/antigravity-awesome-skills) — MIT + CC BY 4.0 — 4 skills
- [`gemini-cli-extensions/security`](https://github.com/gemini-cli-extensions/security) — Apache-2.0 — 3 skills

## License

This repo is MIT (see `LICENSE`). Vendored skills retain their upstream
licenses; see `NOTICE` for attribution.


[![FOSSA Status](https://app.fossa.com/api/projects/git%2Bgithub.com%2Fserral%2Fskills.svg?type=large)](https://app.fossa.com/projects/git%2Bgithub.com%2Fserral%2Fskills?ref=badge_large)