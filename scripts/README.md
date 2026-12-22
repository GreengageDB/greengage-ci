# Scripts

Helper scripts for the maintainers of this repository. Run them from any
directory of the repository.

| Script           | Purpose                                             |
| ---------------- | --------------------------------------------------- |
| `new`            | Create an action or a reusable workflow from the    |
|                  | templates in `templates/`.                          |
| `show-versions`  | Show the latest version tag of each action and      |
|                  | reusable workflow.                                  |
| `show-deps`      | Show transitive local dependencies or transitive    |
|                  | users of an action or a reusable workflow.          |
| `set-refs.bash`  | Set the refs in the documentation and examples.     |
|                  | The `Check repository refs` workflow runs it.       |

## new

```bash
scripts/new action docker/move-storage
scripts/new workflow tests-regression
```

The script creates the files and the test workflow. It does not overwrite
existing files. Replace the remaining `<placeholders>` in the new files.

## show-versions

```bash
scripts/show-versions
```

For each file, the script shows the latest `vNN` tag in which the file changed.
`<none>` means that no tag has a change of this file.

## show-deps

```bash
scripts/show-deps <workflow|action>...
scripts/show-deps --paths <workflow|action>...
scripts/show-deps --used-by <workflow|action>...
```

The script reads the local `uses:` references. Local means `$/...` (this
repository at the current commit) and `./...` (relative path from the root).
External references (`actions/checkout@v7`) and dynamic references
(`${{ ... }}`) are listed but not resolved.

- The default mode and `--paths` walk forward: files that the target uses,
  transitively. Use them to build the `paths:` filter of a test workflow.
  `--paths` prints entries in the `paths:` format: an action directory
  becomes `<dir>/**`.
- `--used-by` walks reverse: files that use the target, transitively. It
  also prints the `check-*` workflows from the result. These are the
  `paths:` filters that must include the target: a change to the target
  must run the test.

The script accepts full paths from the root and short names:

```bash
scripts/show-deps apt/mirrors
scripts/show-deps greengage-reusable-build
scripts/show-deps --used-by apt/mirrors
```

Workflows that start on `push` or `release` do not appear in the reverse
walk. They start through events, not through `uses:`. For example, add
`check-workflow-upload-worker.yml` to `paths:` by hand.

## set-refs.bash

```bash
bash scripts/set-refs.bash origin/<base> <head-branch> <ref>
```

You do not usually run this script yourself. See
[REFS.md](../README/REFS.md).
