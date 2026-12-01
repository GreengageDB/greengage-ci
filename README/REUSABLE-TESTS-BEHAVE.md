# Greengage Reusable Behave Tests Workflow

This workflow runs Behave test suites for the Greengage project in a containerized environment. It is designed to be called from a parent CI pipeline, enabling users to execute automated behavioral tests with flexible version and operating system configurations.

## Actual version

- `greengagedb/greengage-ci/.github/workflows/greengage-reusable-tests-behave.yml@CI-6627`

## Purpose

The workflow executes Behave tests using a Docker image built for the given Greengage version and target operating system. Test features are dynamically discovered from the `gpMgmt/test/behave/mgmt_utils` directory — each `.feature` file found is executed as a separate job in a matrix strategy.

> **Note**: Features tagged with `@skip` on the `Feature:` line are detected during matrix generation and excluded from the run matrix. Skipped features are listed in the Job Summary of the `generate-matrix` step, making it immediately visible which tests are disabled.

For the `gpexpand` feature, the workflow fetches a SQL dump artifact before executing tests. It uses the `sql-dump/fetch` action to take the dump from the most recent successful "Greengage SQL Dump" run of `GreengageDB/greengage` that has the artifact. The workflow selects the dump by `version` and `target_os`. The OS version of the dump is always 24.04. If the artifact is unavailable, the fetch step fails and the `gpexpand` job stops before the tests start.

The workflow generates test artifacts (e.g., Allure reports, logs) and uploads them to GitHub Actions artifacts, with a final aggregated Allure report generated in the `collect-results` job.

### Execution and failure model

Behave tests are executed as a matrix of independent jobs, one per feature. Failures in individual Behave jobs do not prevent the workflow from completing artifact collection.

The final `collect-results` job:

- always runs, even if one or more Behave jobs fail,
- downloads all available artifacts,
- generates a consolidated Allure report from partial results when applicable.

The overall workflow status is determined by the Behave jobs.

## Usage

To integrate this workflow into your pipeline:

1. Add a job in your parent workflow that calls this reusable workflow.
2. Provide the required and optional inputs as described below.
3. Ensure the necessary permissions and secrets are configured.

### Inputs

| Name                | Description                                       | Required | Type    | Default |
|---------------------|---------------------------------------------------|----------|---------|---------|
| `version`           | Greengage version (e.g., `6` or `7`)              | Yes      | String  | -       |
| `target_os`         | Target operating system (e.g., `ubuntu`)          | Yes      | String  | -       |
| `target_os_version` | Target OS version (e.g., ``, `24.04`)             | No       | String  | `''`    |
| `skip_unittests`    | Skip unit tests during build (set to `1` to skip) | No       | String  | `''`    |
| `python3`           | Python3 build argument (ignored)                  | No       | String  | `''`    |
| `timeout`           | Test timeout in minutes (int, 1–360)              | No       | Number  | 70      |

### Secrets

|Name         | Description                  | Required|
|------------ | ---------------------------- | --------|
|`ghcr_token` | GitHub token for GHCR access | Yes     |

## Requirements

- **Permissions**: The job requires `contents: read`, `packages: read`, and `actions: write` permissions to pull images from GHCR, access repository contents, and upload artifacts.
- **Secrets**: Provide a `GITHUB_TOKEN` with sufficient permissions as the `ghcr_token` secret.
- **Docker Image**: Ensure a Docker image exists in GHCR matching the format `ghcr.io/<repo>/ggdb<version>_<target_os><target_os_version>:<full-sha>`.
- **Repository Access**: The workflow checks out the repository specified in `github.repository`.
- **Artifacts**: The workflow uploads artifacts (e.g., `allure-results`, `logs`, `logs_cdw`, `logs_sdw1`) and a final aggregated Allure report.
- **SQL Dump**: For the `gpexpand` feature, the artifact `sqldump_ggdb<version>_<target_os>24.04` from a successful "Greengage SQL Dump" run of `GreengageDB/greengage` is required. If it is unavailable, the `gpexpand` job fails at the fetch step.

## Examples

- **Single Configuration**

  ```yaml
  jobs:
    behave-tests:
      permissions:
        contents: read
        packages: read
        actions: write
      uses: greengagedb/greengage-ci/.github/workflows/greengage-reusable-tests-behave.yml@CI-6627
      with:
        version: 7
        target_os: ubuntu
        python3: ''
      secrets:
        ghcr_token: ${{ secrets.GITHUB_TOKEN }}
  ```

- **Matrix Configuration**

  ```yaml
  jobs:
    behave-tests:
      strategy:
        fail-fast: true
        matrix:
          include:
            - target_os: ubuntu
            - target_os: ubuntu
              target_os_version: '24.04'
      permissions:
        contents: read
        packages: read
        actions: write
      uses: greengagedb/greengage-ci/.github/workflows/greengage-reusable-tests-behave.yml@CI-6627
      with:
        version: 6
        target_os: ${{ matrix.target_os }}
        target_os_version: ${{ matrix.target_os_version }}
      secrets:
        ghcr_token: ${{ secrets.GITHUB_TOKEN }}
  ```

## Notes

- The Docker image is expected to be tagged with the full commit SHA (e.g., `ghcr.io/<owner>/<repo>/ggdb6_ubuntu:<full-sha>`).
- Test features are dynamically discovered from `gpMgmt/test/behave/mgmt_utils` — each `.feature` file is executed as a separate matrix job.
- Features tagged with `@skip` on the `Feature:` line are detected during matrix generation and excluded from the run matrix — skipped features are listed in the Job Summary of the `generate-matrix` step, providing accurate test observability.
- For the `gpexpand` feature, a missing SQL dump fails the `gpexpand` job at the fetch step. The step is not allowed to fail.
- Artifacts are uploaded with names like `behave_<feature>_ggdb<version>_<target_os><target_os_version>_results`, and a final aggregated report is named `behave_all_ggdb<version>_<target_os><target_os_version>`.
- Ensure the Behave test environment is configured correctly in the repository (e.g., `ci/docker-compose.yaml`, `ci/.env`).

For further details, refer to the workflow file in the `.github/workflows/` directory.
