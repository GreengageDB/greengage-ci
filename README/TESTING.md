# Testing Workflows

Rules for the workflows that examine actions, workflows, and this repository.

## Names

| Object     | File                      | Workflow name              |
| ---------- | ------------------------- | -------------------------- |
| Action     | `check-action-<path>.yml` | `Check action <path>`      |
| Workflow   | `check-workflow-<name>.yml` | `Check workflow <name>`  |
| Repository | `check-repository-<name>.yml` | `Check repository <what>` |

- Helper workflows add a suffix: `(packages)`, `(release)`, `(artifact)`, `(job)`.
- The first line of each file is a comment with the file path.
- Some tests find a helper workflow by its name or file name. Update these
  references when you rename a file.
- GitHub can show the old name of a workflow until the change is merged.

## Triggers and concurrency

Run a test on `pull_request` with a `paths` filter for the tested object and the
test files.

```yaml
concurrency:
  group: ${{ github.workflow }}-${{ github.event_name == 'pull_request' && github.event.pull_request.number || github.ref }}
  cancel-in-progress: true
```

## Permissions and scripts

- Set `permissions: {}` for the workflow. Give each job only what it needs.
- Use `github.token`. Use a separate secret only if `github.token` cannot do
  the task, and record it in the README of the tested object.
- Set `shell: bash` in `run` steps.
- Pass expressions to scripts through `env`.

## Test data

 ## Test data
 
- Use version `0.00.00` and the package name `greengage0` for the packages.
  Do not use names or versions of real releases.
- Use the fake OS `dummyos` for the Docker images. The suffix of the OS version
  is the name of the test, for example `_build`, `_cached`, or `_upload`. The
  image of a test is `ggdb0_dummyos<suffix>`, so the tests do not share a
  package.
- Set `retention-days: 1` for test artifacts.
- Delete temporary artifacts, images, tags, and releases with `if: always()`.

## Before merge

- The `Check repository code style` workflow must pass.
- No references to development branches (`@CI-NNNN`) remain. See [REFS.md](REFS.md).
- If you add, rename, or remove a required job, ask a repository administrator
  to update the branch protection rules.
