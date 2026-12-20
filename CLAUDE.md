# CLAUDE.md

Library of reusable GitHub Actions workflows (`on: workflow_call`) shared by all of alexrr04's repositories.
Read `README.md` first. The repository is public: never commit secrets, private hostnames or anything specific to one repo.

## Rules

- Every workflow lives directly in `.github/workflows/` (GitHub does not allow subfolders) and is named after what
  it does, not after the repo it came from.
- Each reusable workflow has a header comment, documented `inputs`/`secrets`, safe defaults, least-privilege
  `permissions` and a single job called `check` (or `run` for jobs that change something), so the check name seen by
  the caller is predictable (`<caller job> / check`).
- Never hardcode a repo-specific path, name or secret. Parametrise it with an input; the default must work for a
  typical project.
- A change that can break callers (renamed or removed input, new required input, changed behaviour) needs a new major
  version in `VERSION` (so `v2`). Compatible changes bump minor or patch and move the existing major tag (`v1`).
- A PR that changes a reusable workflow also bumps `VERSION`, otherwise callers on `@v1` never get the change.
- Every workflow must be exercised by a caller in this repo's own CI (fixtures under `tests/fixtures/`).
- Never commit secrets, not even in examples.

## Checks

- `pre-commit run --all-files` (yamllint `--strict` and hygiene hooks), and `uvx --from actionlint-py actionlint`.
- YAML uses 4-space indentation and lines up to 120 characters (`.yamllint.yml`).

## Git workflow

- Trunk-based: `main` is the only long-lived branch. Work on a short-lived branch off `main` and open a PR into it.
- Never push to `main`; the owner reviews and merges.
- Releases are driven by the `VERSION` file: a PR that changes `VERSION` (X.Y.Z) is a release. When it merges,
  `release.yml` creates `vX.Y.Z`, moves the major tag `vX` and publishes a GitHub release. Bump patch for fixes,
  minor for new optional inputs or workflows, major for breaking changes (that starts a new `vN` tag). Never create
  tags by hand.
