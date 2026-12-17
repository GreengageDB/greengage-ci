# Upload Packages to GitHub Release

This composite action waits for the package building workflow, downloads its
packages, and uploads them to the GitHub release.

## Actual version

- `greengagedb/greengage-ci/.github/actions/upload-pkgs-to-release@CI-6638`

## Sequence of operations

1. **Check out the repository** of the caller, with submodules.
2. **Wait for the package building workflow.** The action looks for a run with
   the same commit SHA, the `push` event, and the release tag.
3. **Download the artifact** `{artifact_prefix}-{target_os}{target_os_version}`
   from this run.
4. **Rename and upload** the files with the listed extensions:
   `{name}_{version}_{arch}.deb` becomes
   `{name}_{version}~{target_os}{target_os_version}_{arch}.deb`.
   GitHub shows `~` as `.` in the names of release assets.

**Known problem:** the action does not rename RPM packages correctly.

## Inputs

Name                   | Required | Default        | Description
---------------------- | -------- | -------------- | ---------------------------------------------
`target_os`            | **yes**  |                | Target OS (e.g. `ubuntu`)
`target_os_version`    | **yes**  |                | Target OS version (e.g. `22.04`, `24.04`)
`artifact_prefix`      | **yes**  |                | Artifact name prefix
`extensions`           | no       | `deb ddeb rpm` | Space-separated list of file extensions
`clobber`              | no       | empty          | Set to `true` to overwrite existing assets
`ci_wait_timeout`      | no       | `14400`        | Timeout in seconds to wait for the CI run
`ci_poll_interval`     | no       | `60`           | Poll interval in seconds
`workflow_for_waiting` | no       | `Greengage CI` | Name or file name of the building workflow

## Usage example

```yaml
name: Greengage PXF Release
on:
  release:
    types: [released]
jobs:
  upload-to-release:
    strategy:
      fail-fast: false
      matrix:
        target_os_version: ['22.04', '24.04']
    runs-on: ubuntu-latest
    timeout-minutes: 40
    permissions:
      contents: write
      actions: read
    steps:
      - name: Upload packages to release
        uses: greengagedb/greengage-ci/.github/actions/upload-pkgs-to-release@CI-6638
        with:
          workflow_for_waiting: Greengage PXF CI
          target_os:            ubuntu
          target_os_version:    ${{ matrix.target_os_version }}
          extensions:           deb ddeb
          artifact_prefix:      deb-packages-pxf6
```

The job timeout limits the wait. Set `ci_wait_timeout` to a smaller value than
the job timeout to get a clear error message.

## Requirements for the building workflow

1. It runs on the `push` event of the release tag.
2. It uploads the packages as an artifact with the name
   `{artifact_prefix}-{target_os}{target_os_version}`.
3. It completes successfully.

## Errors

Scenario                               | Result                              | Recovery
-------------------------------------- | ----------------------------------- | ------------------------------
Unknown `workflow_for_waiting`         | The step fails immediately          | Correct the name
No run for the tag before the timeout  | Timeout error                       | Examine the triggers
Run failed, cancelled, or skipped      | Error with a link to the run        | Correct and run again
Artifact missing                       | Error with a link to the run        | Run the CI workflow again
No files with an extension             | The extension is skipped, no error  | Examine the artifact
Upload of a file failed                | Error after all other uploads       | Set `clobber` or remove assets

## Permissions

The job needs `contents: write` and `actions: read`. The action uses
`github.token`.

## Testing

`Check action upload-pkgs-to-release` creates the temporary tag and release
`0.00.00` with dummy packages, examines the release assets, and removes the test
data. It uses two helper workflows, `(packages)` and `(release)`.

The test needs the `TEST_RELEASE_TOKEN` secret: a token with write access to
Contents and Workflows of this repository. Events from `github.token` do not
start the helper workflows. See the [testing rules](../../../README/TESTING.md).
