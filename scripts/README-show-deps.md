# show-deps

Show transitive local dependencies, or transitive users, of an action or a
reusable workflow.

```bash
scripts/show-deps <workflow|action>...
scripts/show-deps --paths <workflow|action>...
scripts/show-deps --files <workflow|action>...
scripts/show-deps --used-by <workflow|action>...
scripts/show-deps --used-by --fix <workflow|action>...
```

The script reads the local `uses:` references. Local means `$/...` (this
repository at the current commit) and `./...` (relative path from the root).
External references (`actions/checkout@v7`) and dynamic references
(`${{ ... }}`) are listed but not resolved.

Modes (use one):

- The default mode and `--paths` walk forward: files that the target uses,
  transitively. Use them to build the `paths:` filter of a test workflow.
  `--paths` prints entries in the `paths:` format: an action directory
  becomes `<dir>/**`.
- `--files` is the same walk as the default mode. It prints only file paths,
  one per line. No headers, no external or dynamic references.
- `--used-by` walks reverse: files that use the target, transitively. It
  also prints the `check-*` workflows from the result. These are the
  `paths:` filters that must include the target: a change to the target
  must run the test.
- `--used-by --fix` walks reverse and adds the target to the
  `on.pull_request.paths` filter of each `check-*` workflow that uses it,
  transitively. A path is added only if no existing entry covers the
  target. The target file is added as is: for an action, the `action.yml`
  file, not a `<dir>/**` glob. Each change prints as `- <workflow>:
  <file>`. The output is the body of the commit message. A `!pattern`
  exclusion does not count as coverage.

  After each addition, the `paths:` list is sorted. Positive patterns come
  first, negative (`!...`) patterns last. Within each group, entries are
  sorted in case-insensitive order. GitHub Actions requires negative
  patterns to come after positive patterns.

The script accepts full paths from the root and short names:

```bash
scripts/show-deps apt/mirrors
scripts/show-deps greengage-reusable-build
scripts/show-deps --used-by apt/mirrors
```

## Add missing paths to check-* workflows

Run `--fix` through `find` for all actions and reusable workflows:

```bash
find .github/actions -name action.yml \
  -exec scripts/show-deps --used-by --fix {} \;
find .github/workflows -name 'greengage-*.yml' \
  -exec scripts/show-deps --used-by --fix {} \;
```

If a `check-*` workflow triggers on every pull request and has no `paths:`
array, the script prints a warning and does not modify the workflow. A
`paths:` filter narrows the trigger, so the change is not automatic.

`--fix` rewrites the workflow file with `yq -i`. yq normalizes the quoting
and the layout, and it may drop comments inside the `paths:` list. Check
`git diff` before the commit.

## Limits

Workflows that start on `push` or `release` do not appear in the reverse
walk. They start through events, not through `uses:`. For example, add
`check-workflow-upload-worker.yml` to `paths:` by hand.
