# Examples

Workflows for the repositories that call this CI. Copy the file that you need
to `.github/workflows/` of your repository.

| File                                                    | Description              |
| ------------------------------------------------------- | ------------------------ |
| [`greengage-ci-6x.yml`](greengage-ci-6x.yml)            | CI for 6.x               |
| [`greengage-no-tests-6x.yml`](greengage-no-tests-6x.yml) | CI for 6.x without tests |
| [`greengage-ci-7x.yml`](greengage-ci-7x.yml)            | CI for 7.x               |
| [`greengage-no-tests-7x.yml`](greengage-no-tests-7x.yml) | CI for 7.x without tests |
| [`greengage-release.yml`](greengage-release.yml)        | Release upload           |
| [`greengage-sql-dump.yml`](greengage-sql-dump.yml)      | SQL dump                 |

## References

The examples use the full reference with a ref, for example
`greengagedb/greengage-ci/.github/workflows/<file>@<ref>`. The workflow
`Check repository refs` sets the refs. See [REFS.md](../README/REFS.md).

Do not use `$/` in the files of your repository: it points to your repository,
not to this one.
