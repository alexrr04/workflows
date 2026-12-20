# CLAUDE.md

Library of reusable GitHub Actions workflows (`on: workflow_call`) shared by all of alexrr04's repositories.
Read `README.md` first. The repository is private for now.

## Rules

- Every workflow lives directly in `.github/workflows/` (GitHub does not allow subfolders) and is named after what
  it does, not after the repo it came from.
- Each reusable workflow has a header comment, documented `inputs`/`secrets`, safe defaults, least-privilege
  `permissions` and a single job called `check` (or `run` for jobs that change something), so the check name seen by
  the caller is predictable (`<caller job> / check`).
- Never hardcode a repo-specific path, name or secret. Parametrise it with an input; the default must work for a
  typical project.
- A change that can break callers (renamed or removed input, new required input, changed behaviour) needs a new major
  tag (`v2`). Compatible changes move the existing major tag (`v1`).
- Every workflow must be exercised by a caller in this repo's own CI (fixtures under `tests/fixtures/`).
- Never commit secrets, not even in examples.

## Checks

- `pre-commit run --all-files` (yamllint `--strict` and hygiene hooks), and `uvx --from actionlint-py actionlint`.
- YAML uses 4-space indentation and lines up to 120 characters (`.yamllint.yml`).

## Git workflow

- Branches: `main` (released), `develop` (integration), feature branches off `develop`.
- PRs into `main` may only come from `develop`, `hotfix/*` or `release/*` (enforced in CI).
- Releases are tags on `main` (`v1.2.3`) plus the moving major tag (`v1`); only the owner creates them.
