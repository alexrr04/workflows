# workflows

A library of reusable GitHub Actions workflows. Instead of copying the same CI YAML into every repository, a repo
calls the shared workflow from here and only states what is specific to it.

> The repository is **public**, so repos of any owner (including the `idontknowmoney` organisation) can call it. It
> must stay free of secrets and of anything repo-specific. If it ever goes private again, set
> *Settings -> Actions -> General -> Access* to **Accessible from repositories owned by the user**; organisation
> repos could then no longer use it.

## Using a workflow

In the calling repository, add a job that points at the workflow and a version tag:

```yaml
jobs:
    source-branch:
        if: github.event_name == 'pull_request' && github.base_ref == 'main'
        uses: alexrr04/workflows/.github/workflows/source-branch.yml@v1
```

Workflows take `with:` inputs (and `secrets:` when needed); each one documents them in its header and in the
catalogue below. Call workflows are jobs, so they appear in the checks list as `<caller job> / <called job>` (for
example `source-branch / check`). Update the required checks in the repo rulesets to those names.

## Versioning

| Ref        | Meaning                                                                    |
| ---------- | -------------------------------------------------------------------------- |
| `@v1`      | Latest compatible release of major version 1. **Use this one.**            |
| `@v1.2.3`  | Exact release, for when a repo must not move.                              |
| `@branch`  | A branch name, only for testing a change before it is released.            |

Compatible changes (new optional input, bug fix) move `v1`. Breaking changes get `v2` and each repo migrates by
hand. Tags are created by `release.yml` when a PR changes the `VERSION` file; nobody tags by hand.

## Catalogue

Every workflow documents its inputs in the header comment of its file in
[`.github/workflows/`](.github/workflows).

| Workflow | What it does | Main inputs | Used by |
| -------- | ------------ | ----------- | ------- |
| `source-branch.yml` | Only allowed branches may open a PR into the protected branch | `allowed-sources`, `target-branch` | homelab |
| `yaml-lint.yml` | `yamllint` over a path, using the repo's own config | `path`, `strict`, `config-file`, `yamllint-version` | homelab |
| `opentofu-validate.yml` | `tofu fmt -check`, then `init -backend=false` and `validate` | `format-path`, `working-directories`, `tofu-version`, `env` | homelab |
| `docker-compose-validate.yml` | `docker compose config` on every Compose file, with its `.env.example` | `search-path`, `file-patterns`, `env-file-name`, `require-files` | homelab |
| `python-ci.yml` | uv project: `uv sync`, ruff lint and format, optional extra commands, pytest | `working-directory`, `python-version`, `sync-args`, `ruff`, `pytest`, `extra-commands` | - |
| `python-release-version.yml` | `release/X.Y.Z` branch must match `pyproject.toml` and the tag must be free | `pyproject-path`, `head-ref` | - |
| `node-ci.yml` | pnpm: frozen install, then your commands | `commands`, `working-directory`, `node-version`, `pnpm-version` | - |
| `rust-ci.yml` | `fmt`, `clippy -D warnings`, `test`, optional MSRV job | `package`, `working-directory`, `toolchain`, `msrv`, `locked` | - |
| `markdown-lint.yml` | markdownlint over Markdown files | `globs`, `config` | - |
| `sync-develop.yml` | Gitflow repos: after a push to `main`, merge `main` into `develop` (with secret `token`; on conflicts opens a PR to resolve them) or only open a PR `main` -> `develop` (skips repos without `develop`) | `source-branch`, `base-branch`, `reviewers`, secret `token` | homelab |
| `reuse-compliance.yml` | REUSE licensing check (`reuse lint`) | `root` | - |

Not here on purpose: workflows that only make sense in one repo (for example homelab's Minecraft update watcher and
client pack publisher, or its self-hosted `tofu-plan`) stay in that repo.

### Keeping a required check name

A called workflow is reported as `<caller job> / <called job>`. If a ruleset already requires a name such as
`lint-test`, keep that name with a small gate job that depends on the calls (see `ci.yml` in this repo):

```yaml
lint-test:
    if: always()
    needs: [yaml-lint, opentofu-validate]
    runs-on: ubuntu-latest
    steps:
        - env:
              NEEDS: ${{ toJSON(needs) }}
          run: jq -e 'all(.[]; .result == "success")' <<< "$NEEDS"
```

## Contributing

Follow `CLAUDE.md`: branch off `main`, one change per PR, never push to `main`. Run
`pre-commit install` once and `pre-commit run --all-files` before pushing.
