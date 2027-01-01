# Repository standard

What each of the user's repositories should have. A repository differs only where its `AGENTS.md` says why.

## Guides and docs

Start each repository with a root `AGENTS.md` and `README.md`. Add other pages only when needed.
Follow [what goes where](information.md) for formatting, linking and keeping these pages current.

## Issues

One clear outcome each, with the same labels in every repository. Copy them, with their colors, with
`gh label clone aloknigam247/dotfiles --force -R aloknigam247/<repository>`. Without `--force`, a label that already
exists, such as GitHub's default `bug`, keeps its old color.

| Group | Labels |
| --- | --- |
| Type | `bug`, `docs`, `feat`, `investigate`, `perf`, `refactor`, `test` |
| Complexity | `complexity: low`, `complexity: medium`, `complexity: high` |
| Severity | `severity: low`, `severity: medium`, `severity: high` |

## `main`

Always working. Changes arrive only through a PR, as one commit.

- **Repository settings:** squash merging only, auto-merge on, and branches deleted after merging.
- **Code owner:** `.github/CODEOWNERS` contains `* @aloknigam247`.
- **Ruleset for `main`:**
  - A PR with one approval, which must come from a code owner.
  - A new push removes earlier approvals. Someone other than whoever pushed last has to approve.
  - Every review comment is resolved.
  - Linear history, with no force pushes and no deleting `main`.
  - `pr-gate` passes.
  - The user can bypass these rules. GitHub does not let authors approve their own PRs, so the user needs this to merge
    their own.

## CI

Runs only what a change can affect, all at once, and ends in one gate.
[Foundry's workflow](https://github.com/aloknigam247/foundry/blob/main/.github/workflows/ci.yml) is the example to copy.

1. **Start:** one workflow runs on every PR to `main`. It has no path filters, because a skipped workflow never reports
   its required check and the PR stays blocked.
2. **`changes`:** a short job lists the changed files and works out which areas they touch. A change to the workflow
   itself touches every area.
3. **Checks:** each one is its own job. It waits only for `changes`, so checks run at the same time, and it is skipped
   when its area is untouched.
4. **`pr-gate`:** waits for every other job and always runs. It fails if any of them failed or was cancelled. Skipped
   jobs are fine.

Only `pr-gate` is required. New checks join the gate, not the settings.

Lay out the repository so that a file's folder or extension shows its area. Then `changes` needs one short pattern per
area.

## Automation

Bots write, the user decides. Give the dotFoundry App access to the repository, in GitHub under **Settings >
Applications**. It pushes commits and opens PRs as `dotfoundry[bot]`, so the user can approve them.
