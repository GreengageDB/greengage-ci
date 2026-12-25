# APT Install

A composite action that installs packages from APT on a GitHub-hosted Ubuntu runner.

The action runs these steps in order:

1. Sets the APT mirrors.
2. Optionally adds the Greengage apt repository.
3. Updates the APT package index.
4. Installs the requested packages.

## Purpose

The action combines the APT setup steps that most jobs repeat:

- Switch the standard Ubuntu mirrors to mirrors that the runner can reach.
- Optionally verify and add the Greengage apt repository and its GPG key.
- Run `apt-get update`.
- Run `apt-get install` for the requested packages.

Use the action instead of repeating these steps in every job.

## Requirements

- A Linux runner with Ubuntu. The action was tested on GitHub-hosted runners.
- The runner must be x86_64. The Greengage repository URL includes the `x86_64` architecture.
- A supported Ubuntu version when `add_greengage_repo` is `'true'`. The action fails if the Release file of the Greengage repository is not reachable for the runner's `VERSION_ID`.
- The tools `bash`, `curl`, `gpg`, `sudo`, and the standard coreutils (`install`, `tee`). GitHub-hosted runners have them.
- Access from the runner to the instance metadata service of the cloud provider. The mirrors step needs it.
- Access from the runner to `https://greengagedb.org` or the configured `greengage_repo_url` when `add_greengage_repo` is `'true'`.

## Usage

```yaml
jobs:
  build:
    runs-on: ubuntu-24.04
    timeout-minutes: 10
    steps:
      - name: APT Install
        uses: GreengageDB/greengage-ci/.github/actions/apt/install@CI-6638
        with:
          packages: git curl build-essential
```

With the Greengage repository:

```yaml
      - name: APT Install
        uses: GreengageDB/greengage-ci/.github/actions/apt/install@CI-6638
        with:
          packages: greengage6 greengage7
          add_greengage_repo: 'true'
```

In the same repository, use the local path `./.github/actions/apt/install`.

## Inputs and outputs

| Input | Required | Default | Description |
|-------|----------|---------|-------------|
| `packages` | yes | — | Space-separated list of packages to install. |
| `add_greengage_repo` | no | `'false'` | Add the Greengage apt repository before `apt-get update`. |
| `greengage_repo_url` | no | `'https://greengagedb.org'` | Base URL of the Greengage apt repository. |

The action has no outputs.

## How it works

The action runs these steps in this order.

1. **APT Mirrors.** Runs the `GreengageDB/greengage-ci/.github/actions/apt/mirrors` action. It sets the APT mirrors on the runner. See the mirrors action for the details.

2. **Add Greengage repo.** Runs only when `add_greengage_repo` is `'true'`.
   - Reads the Ubuntu version from `VERSION_ID` in `/etc/os-release`.
   - Checks that `$GREENGAGE_REPO_URL/repositories/ubuntu/$OS_VERSION/x86_64/dists/greengagedb/Release` is reachable. The check uses a ranged GET request for the first byte (`-r 0-0`) with up to 3 retries and a 2s delay on transient errors. If the file is not reachable (missing, or the request still fails after the retries), the step logs an error and fails immediately. The remaining steps do not run.
   - Creates `/etc/apt/keyrings` with mode `0755` (idempotent).
   - Fetches the GPG key from `$GREENGAGE_REPO_URL/repositories/gpg` with the same retries, and dearmors it to `/etc/apt/keyrings/greengagedb.gpg`. Skips downloading if the key file already exists and is not empty.
   - Writes `/etc/apt/sources.list.d/greengagedb.list` with the repository for the runner's Ubuntu version.

3. **APT Update.** Runs `sudo apt-get update -q` with `DEBIAN_FRONTEND=noninteractive`. This picks up the mirrors from step 1 and the Greengage repository from step 2.

4. **APT Install.** Runs `sudo apt-get install -y -q` for the packages in the `packages` input. `DEBIAN_FRONTEND=noninteractive` is set.

### Greengage repository line

The action writes one line to `/etc/apt/sources.list.d/greengagedb.list`:

```text
deb [signed-by=/etc/apt/keyrings/greengagedb.gpg] <greengage_repo_url>/repositories/ubuntu/<os-version>/x86_64 greengagedb main
```

`<os-version>` is the `VERSION_ID` from `/etc/os-release`, for example `24.04`. `<greengage_repo_url>` is the `greengage_repo_url` input.

## Limits

- The action works on Linux runners with Ubuntu only.
- The runner must be x86_64. The repository URL in the sources list includes the `x86_64` architecture.
- When `add_greengage_repo` is `'true'`, the action fails if the Release file of the Greengage repository is not reachable for the runner's Ubuntu version (for example, `26.04` before repository support is added, or a network failure after the retries).
- Run the action one time in each job. The mirrors step adds lines to `/etc/hosts` on each run. See the mirrors action for the details.

## Tests

The workflow `.github/workflows/check-action-apt-install.yml` installs the Greengage packages with the action and examines the result.
