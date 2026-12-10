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
- Optionally add the Greengage apt repository and its GPG key.
- Run `apt-get update`.
- Run `apt-get install` for the requested packages.

Use the action instead of repeating these steps in every job.

## Requirements

- A Linux runner with Ubuntu. The action was tested on GitHub-hosted runners.
- The runner must be x86_64. The Greengage repository URL includes the `x86_64` architecture.
- The tools `bash`, `curl`, `gpg`, and `sudo`. GitHub-hosted runners have them.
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
        uses: GreengageDB/greengage-ci/.github/actions/apt/install@CI-6639
        with:
          packages: git curl build-essential
```

With the Greengage repository:

```yaml
      - name: APT Install
        uses: GreengageDB/greengage-ci/.github/actions/apt/install@CI-6639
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
   - Fetches the GPG key from `$GREENGAGE_REPO_URL/repositories/gpg` and writes it to `/etc/apt/keyrings/greengagedb.gpg`. The step skips this if the key file already exists and is not empty.
   - Writes `/etc/apt/sources.list.d/greengagedb.list` with the repository for the Ubuntu version of the runner. The version comes from `VERSION_ID` in `/etc/os-release`.

3. **APT Update.** Runs `apt-get update` with `DEBIAN_FRONTEND=noninteractive`, quiet output, and `-o Acquire::https::Verify-Peer=false`. This picks up the mirrors from step 1 and the Greengage repository from step 2.

4. **APT Install.** Runs `apt-get install -y -q` for the packages in the `packages` input. `DEBIAN_FRONTEND=noninteractive` is set.

### Greengage repository line

The action writes one line to `/etc/apt/sources.list.d/greengagedb.list`:

```text
deb [signed-by=/etc/apt/keyrings/greengagedb.gpg] <greengage_repo_url>/repositories/ubuntu/<os-version>/x86_64 greengagedb main
```

`<os-version>` is the `VERSION_ID` from `/etc/os-release`, for example `24.04`. `<greengage_repo_url>` is the `greengage_repo_url` input.

## Limits

- The action works on Linux runners with Ubuntu only.
- The runner must be x86_64. The repository URL in the sources list includes the `x86_64` architecture.
- Run the action one time in each job. The mirrors step adds lines to `/etc/hosts` on each run. See the mirrors action for the details.
- The action pins the mirrors step to `CI-6639`. To pin the whole chain, pin the `uses` of this action to a full commit SHA.

## Tests

The action does not have its own test workflow. The mirrors action has a workflow at `.github/workflows/check-action-apt-mirrors.yml`.
