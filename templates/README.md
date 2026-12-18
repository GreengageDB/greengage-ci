# Templates

Templates for new actions and reusable workflows. Do not copy them by hand.
Use [`scripts/new`](../scripts/README.md):

```bash
scripts/new action docker/move-storage
scripts/new workflow tests-regression
```

The `.tmpl` extension prevents the linters from examining these files.

| Template                     | Result                                    |
| ---------------------------- | ----------------------------------------- |
| `action.yml.tmpl`            | `action.yml` of a composite action        |
| `action-README.md.tmpl`      | README file of the action                 |
| `check-action.yml.tmpl`      | Test workflow of the action               |
| `reusable-workflow.yml.tmpl` | A reusable workflow                       |
| `reusable-README.md.tmpl`    | README file of the reusable workflow      |
| `check-workflow.yml.tmpl`    | Test workflow of the reusable workflow    |

## Placeholders

The script replaces the names and paths. The author replaces the other
`<placeholders>`.

| Placeholder           | Value                                         |
| --------------------- | --------------------------------------------- |
| `<path>`              | Path of the action, for example `apt/install` |
| `<path-with-dashes>`  | The same path with `-` instead of `/`         |
| `<Action name>`       | Title of the action                           |
| `<name>`              | Name of the reusable workflow                 |
| `<Name>`              | The same name in title case                   |
| `<Workflow name>`     | Title of the reusable workflow                |

When you change the rules in [TESTING.md](../README/TESTING.md), change the
templates also.
