# pg_upgrade fixtures

Files for the test workflow of `greengage-reusable-tests-pg_upgrade.yml`.

The test workflow replaces the image of the product and the test of the
upgrade with fakes. The reusable workflow reads `Dockerfile.pg_upgrade` from the
directory in its input `ci_dir`. The test sets it to `fixtures/pg_upgrade`.

## Files

- `Dockerfile.base`: the fake of the image `ggdb7`. It has the marker `BASE` and
  the script that the workflow runs before the test.
- `Dockerfile.pg_upgrade`: the fake of `ci/Dockerfile.pg_upgrade`. It is built on
  the fake image. It keeps the argument `GGDB6_IMAGE` and does not pull the
  image. It puts the fake test and the fake cleanup file to the default paths of
  the workflow, and to the own paths that one of the tests gives.
- `setup_gpadmin_user.bash`: makes the user `gpadmin` and the directory `/logs`.
- `run_migration.bash`: the fake test. It writes what it got to
  `/logs/result.txt`.
- `cleanup.sql`: the fake cleanup file.
