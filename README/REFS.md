# References and Versions

## References

- Inside this repository, use `$/` in `uses:`. Do not add a ref:
  `uses: $/.github/actions/<path>`.
- External callers, the documentation, and `examples/` use the full reference
  with a ref.
- Self-hosted runners must be version 2.336.0 or newer.

## Automatic updates

The `Sync repository refs` workflow sets the refs in `*.md` and `examples/` for
the changed actions and reusable workflows, and for their callers.

| Pull request                            | Ref                  |
| --------------------------------------- | -------------------- |
| Draft                                   | Head branch          |
| Ready for review, to the default branch | Next tag `vNN`       |
| Ready for review, to a different branch | Target branch        |

- The workflow commits to the head branch. Pull the branch before your next
  push.
- Approve the workflow runs for this commit, or the checks do not start.
- Pull requests from forks are not processed.
- If a different pull request is merged first, update your branch. The workflow
  then calculates the version again.

To run the script locally:

```bash
bash scripts/set-refs.sh origin/<base> <head-branch> <ref>
```

## Version tags

Create the tag after the merge to the default branch:

```bash
git tag -a vNN -m "$(git log -1 --pretty=%B)"
git push origin vNN
```
