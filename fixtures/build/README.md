# Build fixtures

Dockerfile fixtures for the test workflow of
`greengage-reusable-build.yml`.

The build workflow checks out `github.repository` and runs
`docker build -f ci/Dockerfile.<target_os>`. A pull request in
`greengage-ci` checks out `greengage-ci`, where there is no `ci/`
directory. The workflow has a `dockerfile_prefix` input. The test
sets it to `fixtures/build/Dockerfile`.

## Files

- `Dockerfile.dummyos`: a minimal image for `target_os: dummyos`. It
  starts from `alpine:3` and writes the `OS_VERSION` and `SKIP_UNITTESTS`
  build arguments to environment variables. The test reads them with
  `printenv`.

## Rules

- Use `dummyos` as `target_os`. Do not use a real OS name. An image with
  the name `ggdb0_ubuntu` would clash with production images in GHCR.
- Add a fixture when a test needs a new `target_os` value. Add the file
  to the `paths` filter of the test workflow.
- Do not add this directory to another test workflow. Use the fixtures
  only for tests that call `greengage-reusable-build.yml`.
