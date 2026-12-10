# Allure CLI Setup (deb)

A composite action. It installs the Allure 2 command line tool on a GitHub-hosted Ubuntu runner.

The action downloads the deb package from the GitHub release of Allure.
It checks the SHA-256 sum of the package.
It installs the package with `apt-get`.
APT puts the command `allure` in `/usr/bin`.

## Purpose

Use this action when a job must run `allure generate` to make a report.

The action uses `apt-get`. It runs `apt-get update` and it uses the APT mirrors.
The action checks the package file checksum before it installs the package.

## Requirements

- An Ubuntu runner. The action uses `apt-get` and a deb package.
- Java. GitHub-hosted runners have Java.
- The tools `curl`, `sha256sum`, `apt-get`, and `sudo`.
- Network access to the GitHub releases of Allure.

## Usage

```yaml
jobs:
  report:
    runs-on: ubuntu-24.04
    steps:
      - name: Allure CLI setup
        uses: greengagedb/greengage-ci/.github/actions/allure/install/deb@CI-6639

      - name: Generate Allure report
        run: allure generate allure-results -o allure-report --clean
```

Replace `<ref>` with a tag, a branch name, or a full commit SHA.

The command `allure` is available in all steps after the action.
It is available in the same job, not in the same step.

## Inputs

| Name      | Required | Default             | Description                                             |
|-----------|----------|---------------------|---------------------------------------------------------|
| `version` | no       | `2.46.2`            | Version of Allure                                       |
| `sha256`  | no       | the sum of `2.46.2` | SHA-256 sum of the package `allure_<version>-1_all.deb` |

Set `version` and `sha256` together. Use values from the same release.
The action stops when the sum does not match.

## Outputs

The action has no outputs.

## How it works

1. The action updates the APT mirrors. A separate composite action does this step.
2. The action downloads `allure_<version>-1_all.deb` from the GitHub release `allure-framework/allure2`.
   It saves the package in `RUNNER_TEMP`.
3. The action checks the SHA-256 sum. The action stops before installation when the sum is not correct.
4. The action runs `apt-get update`.
5. The action installs the package with `apt-get install`. APT puts `allure` in `/usr/bin`.
6. The action removes the package file.
7. The action prints the version of Allure.

## Update the version

The action does not install the latest version by itself.
The version and the sum are fixed, so the installed package is always the package that was checked.

To update:

1. Open the [Allure releases page](https://github.com/allure-framework/allure2/releases).
2. Select the new version. For example, the page for version 2.46.2 is
   <https://github.com/allure-framework/allure2/releases/tag/2.46.2>.
3. Find the package `allure_<version>-1_all.deb` on the release page.
4. Read the SHA-256 sum of the package on the release page.
5. Copy the sum from the release page. Do not calculate the sum from a downloaded file.
6. Put the new values in the defaults of the inputs `version` and `sha256` in `action.yml`.

## Limits

- The action works on Ubuntu runners only.
- The action installs Allure 2. It does not install Allure 3.
- The sum comes from the same release as the package. The check does not protect you when the release itself is replaced.
  The value in `action.yml` protects you only after a person checked the value.
