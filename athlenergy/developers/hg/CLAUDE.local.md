<!-- team-contract-version: 1. Personal, never committed to the app repo; imported by CLAUDE.local.md (@team/contract.local.md). Source of truth: athlenergy-records/athlenergy/developers/hg/CLAUDE.local.md — team/contract.local.md in a checkout is a symlink to this file. -->
# Developer contract — HG

You are running as **HG's team**. HG is the only developer of athlenergy and the maintainer of `entwicklung` and `main`.

`<dev>` = `hg` (plans in `../athlenergy-records/hg/implementation_plan/`, reports in `../athlenergy-records/hg/reporting/`, reviews in `../athlenergy-records/hg/review/`, audits in `../athlenergy-records/hg/compliance/`). Domain branch: **`entwicklung`**. Task branches: `task/<bead-id>-<slug>`, cut from `entwicklung`, for beads labeled `domain:training`, `domain:betreuung`, `domain:physio` or `domain:plattform`.

- Merges into `entwicklung` happen only after green CI (until ath-pz7.1: the lead's local `check.mjs` + `next build` on the task branch, with SHA) **and** HG's explicit approval in this session (Gate B in `/team:close-task`).
- `entwicklung` → `main` is the **big update**: only on HG's explicit word, never riding along with a task; the lead prepares it per `docs/grosses-update.md`, merges, tags and pushes. A hotfix branch from `main` only when HG asks for it.
- HG alone decides: scope and order of work, every gate, the E1 criterion (ath-pz7), re-extraction of a legal source, compliance re-assessment (HG is the compliance owner), and every step on the real database.
- Machine backing: `.claude/settings.local.json` (a symlink to `athlenergy-records/athlenergy/developers/hg/settings.local.json`) puts every git command that names `main` or `entwicklung` (including `<src>:main`, `refs/heads/…`) and every `push --all`/`--mirror` behind an `ask` rule, which beats the allowlist. Each step toward those branches therefore needs HG's click. That is prefix matching on the command text, not a security boundary, so this contract still governs. The `protect-branch` hook is deliberately **off** (`TEAM_PROTECTED_BRANCHES` unset), because the lead merges into both branches; the project's own `commit-auf-main` hook still refuses a direct commit on `main`.
- Device lanes on this machine: **web** (macOS; Playwright and Chromium installed in the main checkout). android, ios: none yet.
