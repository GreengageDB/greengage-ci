# Enable Docker IPv6

This action configures the Docker daemon to give IPv6 addresses to containers.

## Usage

```yaml
- name: Enable Docker IPv6
  uses: greengagedb/greengage-ci/.github/actions/docker/enable-ipv6@<tag>
  with:
    fixed-cidr-v6: '2001:db8:1::/64'   # optional, this is the default
```

## Inputs

Name            | Description                              | Required | Default
--------------- | ---------------------------------------- | -------- | -----------------
`fixed-cidr-v6` | IPv6 subnet Docker assigns to containers | No       | `2001:db8:1::/64`

## What it does

1. It adds `ipv6: true` and `fixed-cidr-v6` to `/etc/docker/daemon.json`. It keeps the other settings in the file, for example registry mirrors.
2. It restarts Docker.
3. It starts a temporary container and checks that the container gets a non-link-local IPv6 address. If the container does not get the address, the action stops with an error.

## Why this is needed

GitHub-hosted runners with `ubuntu-24.04` or `ubuntu-latest` have no outbound IPv6 route. But GPDB's `isIPv6Available()` check needs only a locally bindable non-link-local IPv6 address and an IPv6 loopback. The check does not need internet routing.

Docker can give such an address from its internal pool. The default `2001:db8:1::/64` is in the RFC 3849 documentation prefix. The public internet never routes this prefix. You can also set a ULA prefix (`fd00::/8`) with `fixed-cidr-v6`.
