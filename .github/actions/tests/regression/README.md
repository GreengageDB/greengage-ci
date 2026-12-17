# Regression Tests Action

Run Greengage regression tests in a Docker container with the selected optimizer.

## Usage

```yaml
- name: Run regression tests
  uses: greengagedb/greengage-ci/.github/actions/tests/regression@CI-6694
  with:
    image: ghcr.io/greengagedb/greengage-ci/ggdb6_ubuntu24.04:1c1bfa51989c52423e6b332128ad41aca938e5f3
    target_os: ubuntu
    target_os_version: '24.04'
    optimizer: postgres
```

## Actual version

- `greengagedb/greengage-ci/.github/actions/tests/regression@CI-6694`

## Inputs

Name                | Description                                         | Required | Default
------------------- | --------------------------------------------------- | -------- | -----------
`image`             | Full Docker image reference for tests               | Yes      | -
`target_os`         | Target OS (e.g., `ubuntu`)                          | Yes      | -
`target_os_version` | Target OS version (e.g., `24.04`)                   | No       | `''`
`optimizer`         | Optimizer for tests (`postgres` or `orca`)          | Yes      | -
`dump_db`           | Dump database after tests (`'true'` to enable)      | No       | `''`
`log_dir`           | Host directory to mount as `/logs` in the container | No       | `/mnt/logs`

## What it does

1. Starts a container named `regress` from `image` (the name is lowercased).
2. Mounts `log_dir` to `/logs` and `$(pwd)/coverage` to `/tmp/coverage-data`.
3. Sets `kernel.sem=500 1024000 200 4096` via `--sysctl`.
4. Passes `CI=true`, `TEST_OS`, `DUMP_DB`, and `MAKE_TEST_COMMAND` to the container.
5. Runs `/bin/bash /home/gpadmin/gpdb_src/concourse/scripts/ic_gpdb.bash`.
6. When `dump_db` is `'true'` and the tests pass, copies `/home/gpadmin/sqldump/dump.sql` from the container and appends it to the dump archive.

## Optimizer values

- `postgres`: sets `PGOPTIONS='-c optimizer=off'`.
- `orca`: sets `PGOPTIONS='-c optimizer=on'`.

## Outputs

The action has no GitHub Action outputs. It creates one archive in `log_dir` when `dump_db` is `'true'` and the tests pass:

- `${log_dir}/${target_os}${target_os_version}_postgres_sqldump.tar`

The archive contains `sqldump/dump.sql`.

The `target_os` and `target_os_version` inputs do not form the image name. Pass the full image reference in `image`.

## Notes

- The container name is `regress`. The action does not remove the container. Run `docker rm -f regress` in a cleanup step.
- If tests fail, the action does not collect a database dump. The script `ic_gpdb.bash` does not create `dump.sql` on failure.
- Log collection (`gpAdminLogs`, `pg_log`, `results`, `regression.diffs`) is not part of this action. Use the `collect-logs` action after the tests.
- The `image` input is used as-is (only lowercased). This action does not build the image name from inputs.
