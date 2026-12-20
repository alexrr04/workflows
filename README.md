# workflows

A library of reusable GitHub Actions workflows. Instead of copying the same CI YAML into every repository, a repo
calls the shared workflow from here and only states what is specific to it.

> The repository is **private**. For other private repos to use it, set
> *Settings -> Actions -> General -> Access* to **Accessible from repositories owned by the user**.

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
| `@develop` | Work in progress. Only for testing a change before it is released.         |

Compatible changes (new optional input, bug fix) move `v1`. Breaking changes get `v2` and each repo migrates by
hand. Only the owner creates tags.

## Catalogue

See [`.github/workflows/`](.github/workflows). The table is filled in as workflows are added.

| Workflow | What it does | Used by |
| -------- | ------------ | ------- |

## Contributing

Follow `CLAUDE.md`: branch off `develop`, one change per PR, never push to `main` or `develop`. Run
`pre-commit install` once and `pre-commit run --all-files` before pushing.
