# References and Versions

## References

- Inside this repository, use `$/` in `uses:`. Do not add a ref:
  `uses: $/.github/actions/<path>`.
- External callers, the documentation, and `examples/` use the full reference
  with a ref.
- Self-hosted runners must be version 2.336.0 or newer.

## Automatic updates

The `Check repository refs` workflow sets the refs in `*.md` and `examples/` for
the changed actions and reusable workflows, and for their callers.

| Pull request                            | Ref                  |
| --------------------------------------- | -------------------- |
| Draft                                   | Head branch          |
| Ready for review, to the default branch | Next tag `vNN`       |
| Ready for review, to a different branch | Target branch        |

- The workflow commits to the head branch. The author of the commit is the
  author of the last commit of the branch. Pull the branch before your next
  push.
- The commit is pushed with the `TEST_RELEASE_TOKEN` secret. The checks for this
  commit start without a manual approval.
- The workflow processes only pull requests whose head branch is in this
  repository. A pull request from a fork is not processed, because the secrets
  of this repository are not passed to it. The secret must exist in each fork
  that uses the workflow.
- If a different pull request is merged first, update your branch. The workflow
  then calculates the version again.

After the update, the `Check refs like CI-NNNN` job examines the repository. A
pull request to the default branch cannot be merged while a reference to a
development branch (`@CI-NNNN`) remains. A draft is not examined.

To run the script locally:

```bash
bash scripts/set-refs.bash origin/<base> <head-branch> <ref>
```

## Version tags

Create the tag after the merge to the default branch:

```bash
git tag -a vNN -m "$(git log -1 --pretty=%B)"
git push origin vNN
```
