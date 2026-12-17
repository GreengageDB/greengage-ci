# Move Docker Storage Action

Relocates Docker storage to `/mnt/docker` if `/mnt` is on a different volume. This action frees up space on the root partition.

## Usage

```yaml
- name: Move Docker storage
  uses: greengagedb/greengage-ci/.github/actions/docker/move-storage@CI-6694 # Strongly recommended use current caller workflow tag!
```

## Actual version

- `greengagedb/greengage-ci/.github/actions/docker/move-storage/action.yml@CI-6694`

## What it does

1. **Checks the current Docker directory.** It reads the `DockerRootDir` value from `docker info`. If this command fails, the action stops with an error.
2. **Checks the volumes.** It compares the filesystem of the current Docker directory with the filesystem of `/mnt`.
3. **Skips the move when necessary.** The action skips the move in two cases:
   - Docker already uses `/mnt/docker`.
   - `/mnt` and the current Docker directory are on the same volume.
4. **Moves the data.** If a move is necessary, the action stops Docker, moves the directory to `/mnt/docker`, and starts Docker.
5. **Updates Docker configuration.** It adds the `data-root` setting to `/etc/docker/daemon.json` to point to `/mnt/docker`.

## When to use this

**Old shared runners** have two 75GB disks (`/` and `/mnt`). On these runners, moving Docker storage:
- Frees space on the `/` partition.
- Prevents "no space left on device" errors during image builds.
- Balances disk usage across both partitions.

**Modern runners** have a single 150GB disk. On these runners, `/` and `/mnt` are on the same volume.
The action detects this and skips the move automatically. It is safe to use this action on modern runners.
