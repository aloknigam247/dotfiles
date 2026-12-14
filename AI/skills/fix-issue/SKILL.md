---
name: fix-issue
description: Use when the user wants to work on / fix / implement a GitHub issue — either a specific one by number or URL, or "pick an issue and fix it" with no issue named, in which case it selects one from the repo's open issues regardless of assignee. Pulls the issue (and its first open sub-issue, if any), reproduces the bug first when it is a bug, produces an implementation plan for the user to accept, implements it after acceptance, verifies the fix and hands the user steps to confirm it themselves, opens a PR linked to the issue, enables auto-merge behind GitHub approval gates, fixes PR build/CI failures, addresses and resolves every PR review comment, monitors the merge on a schedule, then syncs and rebuilds the default branch and cleans up the branch/worktree. Trigger phrases include "fix issue", "fix #123", "work on issue", "implement this issue", "pick up an issue", "start on #123", "address the PR comments".
---

# Fix Issue

Take an existing GitHub issue through a reviewed PR and verified merge. The user accepts the plan
before any code is written, accepts the fix before the PR is raised, and approves the PR on GitHub.

## Principles

- **Each issue is atomic.**: Every issue is atomic and should be completed in same PR.
- **Never work on the default branch.** Every fix goes on a new `fix/<issue>-<slug>` branch, in the
  current checkout or in a dedicated worktree under `.worktree/` — the user chooses which.
- **Never start a blocked issue.** If the selected issue has an open native `blocked_by` dependency, stop and confirm
  with the user before any work — auto-selection must skip it entirely.
- **Reproduce before you fix.** Every bug must be reproduced locally (preferably as an automated
  failing test) *before* the plan is drafted and *before* any fix is written. No repro → no plan. If
  the bug cannot be reproduced locally, **consult a human via `ask_user`** to decide whether to
  proceed — never silently fix an unreproduced bug.
- **Plan before code.** Nothing is edited until the user accepts the plan via `ask_user`.
- **Proof of fix, or it is not done.** Every feature and every bug must be validated to prove it is
  actually fixed/implemented before the work is considered complete. A change with no concrete
  evidence of a working fix is incomplete — this applies equally to features, not just bugs.
- **Blockers in validation go to a human.** If you cannot validate the fix works — a missing runtime,
  an environment you can't exercise, a gate you can't run — stop and **inform a human via `ask_user`**
  rather than assuming success or handing off unverified work.
- **Verify before you ask.** Every expected result in the plan's test plan is checked against a real
  run *before* the user is asked to accept, and the user is handed concrete steps (with the exact
  artifact path) to confirm it themselves. Never ask someone to accept a change you have not
  exercised end to end.
- **No PR without acceptance.** The user must accept the implemented fix before `gh pr create`.
- **Green before handoff.** PR checks must be green (or the remaining failures proven pre-existing
  and unrelated) before asking the user to review.
- **Every review comment gets closed.** No PR is handed back while a review thread is unresolved —
  each comment is either fixed, or answered with reasoning and explicitly agreed as out of scope.
- **Finish at a clean, current checkout.** After a merge, sync the default branch, rebuild if the
  merge changed anything buildable, and confirm the result — the run is not done until the user's
  working checkout reflects the merged code.
- **Verify, don't assume.** Run the real test/build commands and paste real output. A claim is not
  proof.

## Commit identity

Resolve any repository/user-required commit identity before committing. When the task requires an App/bot identity,
use its verified Git identity for both author and committer of new commits, unless different attribution is explicitly
required. Otherwise retain the configured identity. If a required identity is missing or unclear, resolve it with the
coordinator (or user when no coordinator exists); never silently fall back to the user's identity.

Apply task-specific overrides per command or process, not through global or shared Git configuration. Before every
commit, including review fixes, check `git var GIT_AUTHOR_IDENT` and `git var GIT_COMMITTER_IDENT` with the same overrides
used for the commit. Verify the resulting metadata with `git show -s --format=fuller HEAD`; resolve mismatches before
pushing. Do not amend or rewrite existing commits without explicit user approval.

Git attribution is separate from authentication for push/PR operations. Matching bot metadata does not establish that
App authentication is ready.

## Mandatory code review

Review gates in this skill apply only if the target repository's instructions require a code review; those
instructions also decide what its outcome requires (stop, fix, rerun, or waive).

A review covers the commit checked out when it starts. It is current only while the tree is clean
(`git status --porcelain --untracked-files=all` is empty), local HEAD still equals that commit, and, for an existing
PR, `gh pr view <pr> --json headRefOid` equals it too. Otherwise review again.

Run the review from the current session. Set `$wt` to the absolute path of the worktree containing the change (the
repository root when working in place). Do not change directory or start another Copilot session. If the repository's
`code-review` workflow is unavailable, stop and report it. Start the review only on a clean tree:

```ps1
git -C $wt fetch origin "<default-branch>"
if ($LASTEXITCODE -ne 0) { throw "Cannot fetch the review target." }
$base = git -C $wt merge-base HEAD FETCH_HEAD
if ($LASTEXITCODE -ne 0 -or !$base) { throw "Cannot resolve the review base." }
$head = git -C $wt rev-parse HEAD
if ($LASTEXITCODE -ne 0 -or !$head) { throw "Cannot resolve the review HEAD." }
Write-Output "Review base: $base"
Write-Output "Review HEAD: $head"
```

Call `run_dynamic_workflow` for `code-review` with `{ "base": "<printed base>", "worktree": "<absolute $wt path>" }`.
Wait for completion and read the result with `dynamic_workflows_manage` `inspect-run`. Accept it only if the returned
`worktree` is the requested checkout and the review is still current. Report the printed HEAD in the repository's format.

## About plan mode

This skill implements its own planning phase:

- Research + plan drafting is delegated to a **`general-purpose`** subagent (fresh context).
- Every draft passes the **`plan-review`** workflow gate in step 4 before the user sees it.
- The user gate is an explicit `ask_user` accept / edit / reject.

If the user hands over an **already-accepted plan** (e.g. from their own `/plan` run, or a previous
interrupted run of this skill), skip step 3 and use that plan — but first confirm via `ask_user` that
it is still current. Do not treat a vague "I know what needs doing" as an accepted plan.

## Input

An issue number (`123`, `#123`) or issue URL — **optional**.

If the user did **not** name an issue, choose from the helper's eligible leaf issues.
**Do not filter by assignee** — assigned and unassigned issues are both eligible.

**⛔ MANDATORY dependency pre-scan — run before ranking or recommending anything.** The plain
`gh issue list` does not establish sub-issue and dependency eligibility. Run the helper before choosing candidates:

```ps1
pwsh -NoProfile -ExecutionPolicy Bypass `
  -File "$env:USERPROFILE\.copilot\skills\fix-issue\scripts\list_unblocked_issues.ps1"
```

The script always returns only **open issues with no open sub-issues and no open blockers**.
Use native GitHub `sub_issues` and `blocked_by` relationships only; labels and body text do not determine eligibility.
Having a parent is allowed. Closed sub-issues and closed blockers do not exclude an issue.

If the helper is unavailable, use a paginated GraphQL issue search for
`repo:{owner}/{repo} is:issue is:open -is:blocked`, requesting each result's `subIssues(first: 100) { totalCount nodes { state } }`.
Skip issues with any open sub-issue. If an issue has more than 100 sub-issues, fetch the remaining pages before deciding.
A failed lookup is unknown eligibility, not an unblocked issue; stop and report it.

Rank the returned candidates and present the top few (number, title, labels,
assignee) via `ask_user` so the user picks one. Recommend a default using, in order:

1. Issues explicitly flagged as ready/priority by the repo's own labels.
2. Small, well-specified issues with a clear reproduction or acceptance criteria.
3. Oldest `updatedAt` among the remainder.

Mention the current assignee for the recommendation so the user can redirect if someone else is
already on it — but never exclude an issue just because it is assigned. If no eligible candidates remain, say so and stop.

If the user explicitly names a blocked issue, use the step 1 blocked gate (`ask_user` override) rather than starting
silently.

If the user says "just pick one", take your top-ranked candidate, announce which issue you chose and
why, and continue.

## Steps

> **⛔ HARD GATE — no source edits before an accepted plan.** The `edit` / `create` / `sed` and any
> file-writing tools must not touch **any tracked file** until `ask_user` returns *accept* in step 4.
> The single exception is a reproduction artifact (step 2): it must live in an ignored scratch path
> (e.g. `tmp/`) or a clearly labelled throwaway test, be **announced to the user before it is
> written**, and must never modify production source. If you are unsure whether something counts as
> production code, treat it as production code and wait for acceptance.

### 1. Pull the issue and select exactly one task

If no issue was given, first select one per **Input** above. Then fetch the full issue:

```pwsh
gh issue view <n> --json number,title,body,labels,state,url,assignees,comments
```

Read the `comments` too — decisions there often supersede the body.

Then resolve sub-tasks, in this order:

**Native sub-issues** (the `{owner}/{repo}` placeholders are substituted by `gh` from the current
repo; the API-version header is required for this endpoint):
```pwsh
gh api -H "X-GitHub-Api-Version: 2026-03-10" `
  "repos/{owner}/{repo}/issues/<n>/sub_issues" `
  --jq '[.[] | select(.state=="open")] | sort_by(.number) | (.[0] // empty) | {number,title,state}'
```
**Empty output means there are no open sub-issues** (either none exist or all are closed) — not an
error. A `404`/`410` means the repo or API version does not expose sub-issues — fall through to
task-list checkboxes rather than treating it as "no sub-tasks".

**Check for an existing PR** before doing any work:

```pwsh
gh pr list --state open --search "<work-issue-number> in:body" --json number,title,url,headRefName
```

If a PR already targets this issue, report it and `ask_user` whether to (a) continue on that PR's
branch, (b) start fresh anyway, or (c) stop. Never open a duplicate PR silently.

**Blocked / dependency check.** Run this for the work issue **every** time — whether it was
auto-picked or named by the user — before any reproduction or planning. A parent issue with open
children is fine (that is normal decomposition, handled above); what this catches is *this* issue
being gated on another open issue.

1. Fetch the work issue's native dependencies:
   ```ps1
   gh api --paginate -H "X-GitHub-Api-Version: 2026-03-10" `
     "repos/{owner}/{repo}/issues/<n>/dependencies/blocked_by" --jq '.[] | {number,state,url}'
   ```
   If the lookup fails or the relationship is unavailable, stop and report unknown eligibility.
2. Inspect each blocker's state. If **every** blocker is closed → note it and proceed.
   If **any** blocker is open → **stop and `ask_user`**: (a) pick a different issue, (b) override and
   proceed anyway with an explicit acknowledgement that the dependency is unmet, or (c) abandon.
   Never silently proceed past an open blocker.

### 2. Reproduce (bugs only)

If the issue is a bug (label `bug`, or the body describes broken/incorrect behavior), reproduce it
**before planning**. Reproduction must be **non-invasive**: prefer running an *existing* test or a
script under an ignored scratch path (`tmp/`). Do **not** reproduce by editing a production source
file (e.g. adding a test into a shipped module) unless nothing else can demonstrate the failure —
and if you must, announce it to the user first per the hard gate above.

1. Derive reproduction steps from the issue body/comments; ask via `ask_user` if they are ambiguous
   or environment-specific.
2. Reproduce in the smallest form that actually fails, in this preference order:
   - a **failing automated test** in the repo's existing test framework (best — it becomes the
     regression test),
   - a minimal script/command that demonstrates the wrong output,
   - a manual run with captured evidence (for visual/UI issues, use the repo's capture script or
     visual-validation skill if one exists).
3. Run it and **paste the actual failing output** into chat. Confirm the observed failure matches the
   reported symptom.
4. If it does **not** reproduce locally: stop, report exactly what you tried and what happened, and
   **consult a human via `ask_user`** whether to (a) gather more info, (b) proceed on code inspection
   alone, or (c) abandon. Never silently plan or write a fix for an unreproduced bug.

Keep the failing test — reproducing before the change and passing after it is the first required
test result.

For non-bug issues (feature/refactor/docs/chore), skip the repro but still capture a **baseline**:
note the current observable behavior and decide up front **how the finished feature will be
validated** (a new test, a command whose output changes, a runnable artifact). Put that proof in the
plan's test plan. A feature is not done without proof it works, exactly like a bug.

### 3. Research and draft the plan

**First check whether the issue already carries the research.** Issues produced by the `triage` skill
contain **Proposed approach**, **Affected files & components**, **Testing requirements**, and (for
bugs) a root cause. If those sections are present, **do not launch a research subagent** — lift them
straight into the plan, and spend your effort only on verifying that the `file:line` references and
symbols still exist in the current tree (things drift after triage). Note any drift in the plan.

Otherwise, launch a **`general-purpose`** subagent with **no prior conversation context** — write the
prompt from scratch. Include:

- The full issue (or sub-issue) title, body, and relevant comments.
- The confirmed reproduction and its failing output, if any.
- The instruction to first read the repo's `AGENTS.md` / `.github/copilot-instructions.md` and any
  nested `AGENTS.md` in the subtrees it will touch, and to honor the repo's stated
  correctness/performance invariants, conventions, and test tiers.
- The instruction to **investigate only — write no code, make no edits**.

The subagent must return:

- `issueType` — one of `feat`, `bug`, `docs`, `refactor`, `test`, `chore`, `perf`, `build`, or `ci`.
- `rootCause` — bugs only: the confirmed cause with `file:line` refs, traced rather than guessed.
- `approach` — the smallest complete design and every diagram type needed to explain both structure
  and runtime interaction without duplicating information.
- `affected` — `{file, symbol, members, change}` entries for everything that changes or is added.
  `members` lists proposed public properties, methods, signals, fields, or schema keys when the
  change creates or modifies a design surface.
- `tests` — `{check, commandOrEvidence, expectedResult}` entries, including the exact hard assertion
  for new tests and any real-artifact, visual, or performance gate that applies.
- `perfCost` — concise facts: added work, frequency, allocation/complexity change, and measurement
  plan when performance can change. Never answer "negligible" without evidence.
- `outOfScope` — only boundaries that are likely to be mistaken as part of this issue; otherwise omit.
- `openQuestions` — resolve these with the user via `ask_user` before drafting.

### 4. Present the plan and get acceptance

1. Write the plan to a git-ignored scratch path (prefer `tmp/fix-issue-<n>-plan.md`; if `tmp/` is not
   ignored, use the session `files/` folder) using this shape:

   ```markdown
   ---
   repo: owner/name
   issue: "Issue title #123"
   type: feat
   ---

   # Plain title describing the change

   ## Overview

   One to three short sentences in simple words.

   ## Approach

   A concise explanation and the useful diff diagrams.

   ## Detailed changes

   A `File | Design surface | Change` table for multi-file work, or short paragraphs for one or two
   files.

   ## Performance

   Two to five concise bullets.

   ## Test plan

   A `Check | Command or evidence | Expected result` table.
   ```

   Frontmatter rules:

   - `repo` is the canonical `owner/name`.
   - `issue` is the exact issue title followed by `#<work-issue-number>`, quoted as one YAML string.
   - `type` is one of `feat`, `bug`, `docs`, `refactor`, `test`, `chore`, `perf`, `build`, or `ci`.
   - Bug plans also include `reproduction: success` or `reproduction: failed`. No other plan includes
     that field.

   Section rules:

   - Add **Root cause** after **Overview** only for bugs. Omit it for every other type.
   - **Approach** explains the design in plain language. Use concise bullets where they make distinct steps or decisions
     easier to follow than a paragraph; keep connected explanations in prose. Use the `diagram` skill when available to
     select the provider. Include each diagram needed to explain a distinct design concern without repeating information:
     - a class diagram is mandatory when classes, interfaces, public APIs, or ownership change;
     - a sequence or flowchart is required when event, request, lifecycle, or data flow changes;
     - a state diagram is required when behavior depends on meaningful state transitions;
     - an architecture diagram is required when component boundaries or deployment relationships
       change.
     Omit diagrams only when the change has no structural or runtime design worth showing.
   - A class diagram shows ownership and dependencies plus the proposed public properties, methods,
     signals, and key private state. Include design-relevant members, not every implementation helper.
   - Draw each diagram as a diff against the current design. Use color alone to distinguish added elements and edges
     (green), changed (amber), removed (red), and unchanged (grey). Do not add change-status symbols or prefixes to labels.
     Show unchanged elements only as context for the change. When one diagram cannot show the change clearly, draw
     before and after diagrams with the same colors. Add a one-line color legend before the first diagram.
   - **Detailed changes** says what changes in each file without embedding large code snippets. Name
     each added or changed class/interface and its proposed members, properties, signals, schema
     fields, or configuration keys so the design surface is reviewable before implementation.
   - **Performance** is mandatory but concise. State added runtime work, frequency, allocation or
     complexity changes, and the measurement only when relevant. Do not invent exact costs.
   - **Test plan** is the proof-of-done checklist. Each row states the check, exact command or
     evidence, and observable expected result. Include regression, real-artifact, visual, and
     performance rows only when they apply.
   - Add **Out of scope** only when a likely boundary needs to be explicit.
   - Do not add **Alternatives considered** or a separate **Acceptance criteria** section.
2. **Mandatory plan review, including small fixes.** Before summarizing or opening the plan, call
   `run_dynamic_workflow` for the user-level `plan-review` workflow with absolute paths:
   `{ "format": "<this skill's SKILL.md>", "plan": "<plan file>", "worktree": "<target checkout root>" }`.
   Do not substitute the repository's `code-review` workflow; it reviews implementation diffs.

   Wait for completion and read the result with `dynamic_workflows_manage` `inspect-run`. Stop and report if
   the workflow is unavailable, the run did not complete, `failedLenses` or `unreviewed` is nonempty, or
   `critic` is `failed`. Require the returned `plan` and `worktree` to match the requested paths and
   `planSha256` to match `(Get-FileHash -LiteralPath <plan-file> -Algorithm SHA256).Hash` case-insensitively.
   The workflow resolves the issue from the plan frontmatter and supplies its body to every reviewer. A changed
   plan requires a new run, not a resumed review of the old snapshot.

   Use the critic's category and final severity, not the lens's original priority:
   - `accepted` contains valid medium/high improvements, including findings downvoted from high to medium.
     Apply them to the plan without asking the user to adjudicate: close gaps, cover missed cases, prevent
     implementation breakage within the agreed scope, and drop or reuse unneeded work. Rerun after editing.
   - `conflicts` contains valid medium/high conflicts with the issue or request. Use `ask_user` to clarify the
     conflicting requirements before changing the disputed behavior. Record the resolution in the plan's Overview
     and rerun; do not change the issue unless separately authorized through `triage`.
   - `ignored` and `rejected` need no edits, reruns, summary, or waiver. This includes scope increases and all
     low-priority comments, including those downvoted to low.

   Present the plan only when `accepted` and `conflicts` are empty. If an improvement cannot be safely resolved,
   stop and report the blocker; do not ask for routine comment-by-comment approval or silently treat findings as
   resolved.
3. Summarize the reviewed plan in chat (concise — the file has the detail).
4. **⛔ HARD RULE — ALWAYS open the plan in mdview before asking for acceptance. No exceptions.**
   The `ask_user` accept/edit/reject gate in step 5 chat summary alone is never sufficient. Render the plan
   file with the release binary:
   ```ps1
   & mdview <plan-file>
   ```
   Inspect every diagram in the rendered document. A diagram that fails to render is a blocking plan
   defect: fix it, repeat the review gate in step 4.2, reopen the plan, and confirm the diagram renders
   before asking for acceptance.
5. `ask_user`: **accept / edit / reject**. On "edit", let the user edit the plan file, wait for
   confirmation, re-read it, and repeat step 4.2 before re-presenting. Recheck the plan hash before accepting
   approval; any edit invalidates the review. Require the plan-review gate in step 4.2 to pass before implementation.
   On "reject", delete the plan file and stop.

**Make zero edits to any tracked file before acceptance** (repro artifacts per step 2 excepted). The
non-invasive repro from step 2 is the only pre-acceptance artifact.

### 5. Implement

**The fix always goes on a new branch — never commit directly to the default branch.**

1. **Pre-flight.** Confirm the tree is clean and the base is fresh:
   ```pwsh
   git status --porcelain          # must be empty
   git fetch origin
   ```
   If the working tree is dirty or you are mid-rebase/merge, stop and `ask_user` whether to stash or
   abort — never carry unrelated uncommitted changes into the fix. Skipping `git fetch` means
   branching off a stale base and eating avoidable conflicts and CI failures.

2. **Ask where the branch should live.** Use `ask_user` with two options:
   - **worktree** (recommended when the user is likely to keep using the main checkout, or when the
     repo has an expensive build tree) — a separate checkout under `.worktree/` in the same repo;
   - **in-place** — `git switch -c` in the current checkout.

   Pick the branch name first: `fix/<work-issue-number>-<short-slug>` (or the repo's own convention
   if it has one).

   **Worktree option:**
   ```pwsh
   $repo   = git rev-parse --show-toplevel
   $branch = "fix/<work-issue-number>-<short-slug>"
   $wt     = Join-Path $repo ".worktree\<work-issue-number>-<short-slug>"

   git -C $repo worktree add -b $branch $wt origin/<default-branch>
   ```
   - The worktree directory is `.worktree/<work-issue-number>-<short-slug>` **inside the repo root**,
     one directory per issue.
   - Keep the current session and directory. Use `git -C $wt` and absolute paths under `$wt` for file operations.
   - The worktree needs its own build/configure step; do not reuse the main checkout's build output.
   - **Never share, symlink, or junction a build/dependency directory between the worktree and the
     main checkout** to "save time" on an expensive configure. A package manager (vcpkg, npm, cargo,
     nuget) running in the worktree can *delete and rebuild* whatever it finds there, destroying the
     main checkout's artifacts. If a fresh configure turns out to be prohibitively slow, stop and
     `ask_user` whether to switch to the in-place branch instead — never work around it by pointing
     the worktree at shared state.

   **In-place option:**
   ```pwsh
   git switch -c fix/<work-issue-number>-<short-slug> origin/<default-branch>
   ```

   **Review probe.** If the repository requires a code review, run the [review command](#mandatory-code-review)
   once on the fresh branch before editing anything. It must complete and report `status: empty`; otherwise stop and
   `ask_user`. Only this probe is exempt from the stop-on-empty rule. It does not count as a review of changes.

3. Implement the plan's steps in order. Stay inside the plan's scope — if implementation reveals the
   plan is wrong, stop, say so, and return to step 4 with a revised plan rather than improvising.
4. Run the tests named in the plan. The repro test must now pass. Use the smallest targeted
   build/lint/test commands covering the change; escalate to the full suite only if targeted runs
   suggest wider impact.
5. Paste the real command output. If the repo defines a visual/manual gate for this kind of change,
   run it and inspect the result — a green test run alone is not proof. When working in a worktree,
   confirm you are validating **that** worktree's binary/artifacts, not a stale one from the main
   checkout.
6. Follow [Commit identity](#commit-identity), then commit in conventional-commit style, referencing the issue:
   ```
   fix: <description>

   Refs #<work-issue-number>
   ```
7. Complete the [mandatory code review](#mandatory-code-review) on that commit. If it requires changes, make them
   and repeat items 4–7.

### 6. Verify the fix, and tell the user how to verify it

The plan's test plan is the checklist. Work through **every row** and show real evidence before the
user is asked to accept anything. **No proof, not done** — this holds for features as much as bugs.

1. **Prove the fix.** For a **bug**, re-run the reproduction from step 2: the exact command/test that
   failed before the fix must now pass — paste both the "before" failure and the "after" pass so the
   delta is visible. For a **feature/refactor**, run the validation you defined in step 2 (new test,
   changed command output, or runnable artifact) and paste the evidence it now behaves as intended.
   Either way there must be concrete proof the change works.
2. **If you hit a blocker validating the fix** — a runtime you can't install, an environment or gate
   you can't exercise, a nondeterministic result you can't pin — **stop and inform a human via
   `ask_user`** with exactly what blocked you and the options (e.g. supply the environment, accept
   reduced evidence, or abandon). Do not hand off or ask for acceptance on an unvalidated fix.
3. **Walk the test plan explicitly.** For each row, state how it was checked and the result. If a
   result cannot be checked automatically, say so and cover it in the manual steps below — never
   silently mark it done.
4. **Check for regressions.** Run the targeted suite; if the change touches shared/hot code, run the
   full suite. Confirm no previously passing test now fails.
5. **Re-run new or timing-sensitive tests several times** (5–10×) before trusting them. A test that
   passes once may be flaky; say so if a rerun was needed.
6. **Read your own test source.** Confirm the assertion that pins the fix is a *hard* failure
   (`QCOMPARE`/`assert`/`expect`), not a warning, log line, or soft threshold that would pass even
   with the bug present.
7. **Exercise the real artifact when the issue is user-visible.** A green unit test does not prove a
   GUI/CLI/service behaves correctly. Build and run the actual binary, and use the repo's visual or
   manual gate if it defines one.
8. **Confirm the artifact is not stale.** Compare the build output's mtime against the branch's last
   commit time; if the binary is older, delete it and rebuild. Incremental linkers routinely skip
   relinking an executable when only a library changed. When in a worktree, confirm you are running
   **that worktree's** artifact, not the main checkout's.
9. **Report the measured performance cost** promised by the plan's **Performance** section. If
   the plan named a profiling hook or benchmark, run it before and after and paste both numbers. If
   the plan claimed zero cost in some configuration, demonstrate that configuration is unaffected.
   Never close out with an unmeasured "negligible".

If the review is no longer current, return to step 5.4 before presenting the fix. Then
give the user **copy-pasteable verification instructions** — assume they will not read the diff:

- The **absolute path to the built artifact** they should run.
- The **exact command** to launch it, including any fixture/config file you created for the purpose.
- **Numbered steps** describing what to do and what they should observe if the fix works.
- A **negative check** — the thing that used to be broken, or a case that must *not* trigger — so a
  false positive is detectable.
- Where useful, an **A/B comparison** against the unfixed build (e.g. the default branch's binary)
  so the difference is unambiguous.
- Any **environmental caveat** that could make verification fail for reasons unrelated to the fix
  (global hotkeys, permissions, missing runtime, ports in use).

Keep any fixture files you generate for this in the repo's ignored scratch dir, and delete them in
cleanup.

### 7. Get the fix accepted, then raise the PR

1. Show the user `git --no-pager diff <base>...HEAD --stat` plus a short summary of what changed and
   the test evidence. For steps 7–9, use `git -C $wt` and pass the repository and branch or PR explicitly to `gh`.
2. `ask_user`: **accept / request changes / abandon**. On "request changes", iterate in steps 5–6
   and re-present. **Do not create a PR until accepted.**
3. On acceptance, confirm [mandatory code review](#mandatory-code-review) is current, then push and open the PR
   (use an **absolute** body path from `git rev-parse --show-toplevel` so it doesn't depend on the shell's cwd):
   ```pwsh
   git -C $wt push -u origin HEAD
   gh pr create --repo "<owner/repo>" --head $branch --base "<default-branch>" `
     --title "<type>: <description>" --body-file "<absolute-pr-body-path>"
   ```
   The PR body must contain:
   - **Summary** of the change.
   - **Testing** — the commands run and their results.
   - A closing link: `Closes #<work-issue-number>`. If a sub-issue was worked, also add
     `Part of #<parent-issue-number>` — never use a PR closing keyword for an ancestor.
4. Report the PR link and register the [merge monitor](#merge-monitor) immediately. Complete steps 8–9 before
   enabling auto-merge in step 10; `--auto` can merge immediately once GitHub's requirements pass.
   If the PR has already merged, go to step 11.

Before making CI or review fixes, disable auto-merge with
`gh pr merge <pr> --repo "<owner/repo>" --disable-auto` and confirm `autoMergeRequest` is absent on an open PR.
If it already merged, go to step 11 instead of pushing. After pushing fixes, complete steps 8–9 and the
[mandatory code review](#mandatory-code-review) for the new PR head before repeating step 10.

### 8. Fix the PR build

Each time this step starts (after PR creation or any push), record the current remote head with
`gh pr view <pr> --repo "<owner/repo>" --json headRefOid`. Stop any superseded watcher, then start this 30-minute
bounded watch in the shell tool's attached background mode, using its completion notification rather than polling
the shell:

```ps1
$job = Start-Job { gh pr checks <pr> --repo "<owner/repo>" --watch --interval 30 2>&1; "exit=$LASTEXITCODE" }
if (Wait-Job $job -Timeout 1800) { Receive-Job $job } else { Stop-Job $job; Receive-Job $job; "exit=timeout" }
```

While it runs, handle review feedback in **step 9**. The watcher monitors checks only; the
[merge monitor](#merge-monitor) tracks merge state. Each timed wait below (incomplete runs, no checks) starts when
its condition is first seen for the recorded head; note that time and keep it across restarts. A new head, or a
rerun you start, resets both waits.

On notification, read the full output. Only use the result if the current remote head still matches the recorded
head; otherwise discard it and restart step 8. Then act on the final `exit=` line:

1. `exit=0`: check the head's runs as below.
2. `exit=timeout`: stop, show the user the last check states and the head's runs (listed as below), and ask.
3. Nonzero, with failed checks reported: handle them as failures below, even if every run passes.
4. Nonzero, with no checks reported: handle it as described for no checks below.
5. Any other nonzero exit: stop and report unknown CI.

List the head's workflow runs with:

```ps1
gh run list --repo "<owner/repo>" --commit <recorded-head> --limit 200 `
  --json attempt,conclusion,databaseId,name,status,url
```

Every run must be `completed` with conclusion `success`, `skipped`, or `neutral`. If a run is `waiting` or concludes
`action_required`, stop and ask the user. If a `cancelled` run has `attempt` 1, rerun it with
`gh run rerun <run-id> --repo "<owner/repo>"`, then restart step 8; treat a cancelled run with a higher `attempt`,
or any other conclusion, as a failure below. If any other run is not `completed`, restart step 8 after 30 seconds;
after ~10 minutes, stop and ask the user.

For a failed check or run, read the failing steps' log with
`gh run view <run-id> --repo "<owner/repo>" --log-failed` (the run ID is in the check's URL). For a check without a
run ID, read its details URL.

For each failure:

1. Read the actual log — never guess from the job name.
2. Fix it locally, reproducing the failure locally first where possible.
3. Commit (`fix: <what>` / `ci: <what>`), push, then restart step 8 to confirm.
4. Repeat until green.

If a failure is **pre-existing or unrelated** (fails on the base branch too), prove it — e.g. check
the base branch's latest run with `gh run list --repo "<owner/repo>" --branch <base> --limit 5` — report it to the user,
and do not silently absorb it into this PR.

Re-run a flaky-looking failure once before treating it as real, and say so if a rerun was needed.

If **no checks are ever reported** (`gh pr checks` reports no checks), an empty list is not a failed run.
If the repository documents no CI on PRs, continue to step 9. Otherwise, restart step 8 every 30 seconds; after
~2 minutes with no checks, stop and confirm with the user whether CI is expected; if not, continue to step 9.
Whenever CI is skipped, note explicitly that the PR has no CI coverage and local test results are the only evidence.

### 9. Resolve every review comment

A PR is not ready for handoff while any review feedback is open. This includes comments from human
reviewers, GitHub Copilot code review, and any bot.

1. Pull the feedback — reviews, inline comments, and issue-level comments (inline review comments do
   **not** appear in `gh pr view --comments`, so fetch both):
   ```pwsh
   gh pr view <pr> --json reviews,comments
   gh api "repos/{owner}/{repo}/pulls/<pr>/comments" `
     --jq '.[] | {id,path,line,user:.user.login,body,in_reply_to_id}'
   ```
2. Triage each comment into: **accept** (valid — fix it), **discuss** (unclear or you disagree), or
   **out of scope** (valid but belongs in a separate issue).
3. For **accept**: make the change, run the relevant tests, and commit referencing what it addresses
   (`fix: <what>` / `refactor: <what>`). Batch related fixes into coherent commits; do not squash
   unrelated feedback into one opaque commit.
4. For **discuss** and **out of scope**: do **not** silently ignore them. Reply on the thread with
   your reasoning, and for out-of-scope items offer to file a follow-up issue (use the `triage` skill
   if available). If you disagree with a reviewer, surface it to the user via `ask_user` rather than
   unilaterally dismissing it.
5. **Reply to every comment**, then **resolve every thread.** Replying:
   ```pwsh
   gh api -X POST "repos/{owner}/{repo}/pulls/<pr>/comments/<comment-id>/replies" -f body="<reply>"
   ```
   Resolving a review thread needs GraphQL (`resolveReviewThread`); fetch the thread IDs and resolve
   each:
   ```pwsh
   gh api graphql -f query='query($o:String!,$r:String!,$n:Int!){repository(owner:$o,name:$r){pullRequest(number:$n){reviewThreads(first:100){nodes{id isResolved isOutdated comments(first:1){nodes{body path}}}}}}}' `
     -f o=<owner> -f r=<repo> -F n=<pr>

   gh api graphql -f query='mutation($id:ID!){resolveReviewThread(input:{threadId:$id}){thread{isResolved}}}' -f id=<threadId>
   ```
   If resolving fails (permissions, or the thread belongs to a review you can't resolve), say so
   explicitly and list the unresolved threads — do not claim they are closed.
6. Push the fixes and **re-run step 8** — new commits re-trigger CI, and the build must be green
   again after review fixes.
7. **Exit condition:** every review thread is resolved (or explicitly listed as intentionally
   unresolved with the user's agreement) **and** checks are green. Verify with a final
   `reviewThreads` query showing `isResolved: true` — do not assert this from memory.

Repeat this step for each new round of review feedback until no open threads remain.

### 10. Hand off and monitor the merge

Once steps 8–9 are complete and [mandatory code review](#mandatory-code-review) is current:

1. Enable squash auto-merge for the accepted PR head. First verify that the repository allows auto-merge and the
   target branch enforces human approval, required checks, and conversation resolution. If a gate is missing,
   keep auto-merge disabled and report the blocker;
   do not change repository rules, use `--admin`, or use a personal-account bypass. A PR author cannot approve
   their own PR. Keep auto-merge disabled while known CI or review blockers remain.
   ```ps1
   gh pr merge <pr> --repo "<owner/repo>" --auto --squash --match-head-commit "<accepted-head-sha>"
   gh pr view <pr> --repo "<owner/repo>" --json autoMergeRequest,headRefOid,mergedAt,state,url
   ```
   Confirm the command succeeded and `autoMergeRequest` is present or `state` is `MERGED`; otherwise report the
   failure without falling back to a direct merge. If merged, stop the monitor and continue step 11.
   Never delete the branch here; step 12 owns cleanup.
2. Post a short summary: work issue, linked PR title, auto-merge state, what changed, test/CI evidence, review comments
   addressed (and any deliberately left unresolved), and any sub-tasks still open on the parent issue.
3. Direct the user to review and approve **on GitHub**. Do not add a session approval gate for merging;
   GitHub auto-merge waits for the repository's requirements.
4. Keep the merge monitor active while approval is pending. New feedback returns to step 9.

#### Merge monitor

Use `manage_schedule` to register a recurring prompt with `action: "create"` and `interval: "10m"` in the issue's
session. First list schedules and reuse one for the same repository and PR instead of duplicating it. Retain its
returned ID. On resume, list again and recreate it only if missing and monitoring has not been cancelled.
If scheduling is unavailable or fails, report that monitoring is not active; do not claim a watcher exists.

Include the repository, PR URL, work issue, main checkout, worktree, reviewed head, and these instructions in the prompt:

- Read the PR once per tick; do not start another polling loop or rerun CI merely to obtain status:
  ```ps1
  gh pr view <pr> --repo "<owner/repo>" `
    --json autoMergeRequest,headRefOid,mergedAt,reviewDecision,state,statusCheckRollup
  ```
- On `MERGED`, stop this schedule by ID before continuing step 11 exactly once.
- On `CLOSED` without a merge, or if the user cancels monitoring, stop this schedule and report; do not run post-merge
  steps or remove the worktree.
- While `OPEN`, fetch the feedback sources in step 9, including all pages of comments and review threads.
  Compare with the last handled feedback: new or edited comments and newly unresolved threads return to step 9,
  even if `reviewDecision` is unchanged. Do not reprocess feedback already handled or explicitly deferred.
  New check failures return to step 8, pausing auto-merge before fixes as required in step 7.
  Compare check runs and results with those already handled; do not repeatedly process an acknowledged failure.
  Report only changed status or actionable blockers. Auto-merge remains off until step 10.
  If the head changes outside this session or previously enabled auto-merge
  is disabled outside the fix cycle, disable it if still armed and resolve the change with the user;
  do not silently re-enable it. Never bypass review rules.
- A failed status read is unknown state, not a merge. Report the error and retry on the next scheduled tick.

The prompt must identify its own schedule ID before stopping. Confirm `MERGED` from GitHub, not from a deleted
branch, an approval, or an empty check list. Do not create a schedule for an already merged or closed PR.

### 11. After the merge: sync, rebuild, re-verify

As soon as the PR is merged — whether you merged it or the user did — bring the user's checkout up
to date. Do **not** leave them on a stale default branch.

1. **Confirm the merge and the issue state** rather than trusting the report:
   ```pwsh
   gh pr view <pr> --json state,mergedAt,mergeCommit,url
   gh issue view <work-issue-number> --json state,closedAt
   ```
   Proceed only if the PR is `MERGED`. If the work issue did not auto-close, close it manually, confirm it is `CLOSED`,
   and report that it needed manual closure.
2. **Check ancestors from the closed work issue upward.** At each level:
   - Look up the current issue's native GraphQL `parent { url state }`. A successful lookup with no parent ends the
     walk. If the parent is already `CLOSED`, use it as the current issue and continue without closing it again.
   - For an open parent, fetch every page of `repos/<parent-owner>/<parent-repo>/issues/<parent-number>/sub_issues`.
     If any direct child is open or the parent's own acceptance criteria are unmet, leave it open, report the
     remaining work, and stop the walk.
   - Otherwise run `gh issue close <parent-url> --reason completed`. Confirm `gh issue view <parent-url> --json state`
     returns `CLOSED` before continuing from that parent. If a lookup or closure fails or eligibility is unclear,
     report where the walk stopped; do not close any higher ancestor.
3. **Switch to the default branch and pull** in the main checkout (not the worktree, which is about
   to be removed):
   ```pwsh
   git -C <repo-root> switch <default-branch>
   git -C <repo-root> pull --ff-only
   ```
   If `--ff-only` fails, the local default branch has diverged — usually local commits you made
   during the run (e.g. a `chore: ignore .worktree`). Do not force anything: inspect with
   `git log --oneline origin/<default-branch>..HEAD`, then `git rebase origin/<default-branch>` to
   replay them, and tell the user exactly which commits are still unpushed and how to push or drop
   them.
4. **Rebuild if the merge changed anything buildable.** Merged commits from other people can land
   alongside yours. Build the whole project, not just your target — a new test file or source file
   added by the merge will not exist as a build artifact otherwise, and test runners will fail with
   "executable not found".
5. **Re-run the test suite against the merged code.** Your branch passing is not the same as the
   merge result passing; a semantic conflict only shows up post-merge. Paste the result.
6. **Confirm the shipped artifact is rebuilt from merged code**, using the same staleness check from
   step 6 (mtime vs. merge commit time; force-rebuild if the linker skipped it).

If anything fails here, treat it as a live regression and fix it — do not close out the run with a
broken default branch.

### 12. Cleanup

Delete the scratch plan / PR-body files, and any fixture/config files you generated for the
verification steps.

Leave the branch and worktree alone until the user confirms the PR is merged **and** they have
verified the merged behaviour — a green CI run can still ship a visually or functionally broken
result. Once they confirm, remove everything the run created:

```pwsh
# worktree runs only — remove the checkout first, or the branch delete will be refused
git -C <repo-root> worktree remove .worktree\<work-issue-number>-<short-slug>
git -C <repo-root> worktree prune

# delete the local branch (safe form first)
git -C <repo-root> branch -d fix/<work-issue-number>-<short-slug>

# drop stale remote-tracking refs for branches deleted on the remote
git -C <repo-root> fetch --prune
```

Notes:

- `branch -d` refuses to delete a branch git thinks is unmerged. After a **squash** or **rebase**
  merge that is expected — the commits were rewritten, so the original branch never appears merged.
  Confirm the PR really is merged (step 11), then use `git branch -D`. Never reach for `-D` just
  because `-d` complained, without checking.
- If the remote branch still exists (no auto-delete-on-merge), remove it too:
  `git push origin --delete fix/<work-issue-number>-<short-slug>`.
- `git worktree remove` fails if the worktree has uncommitted changes. Inspect them before forcing —
  they may be work you have not committed. Only then use `--force`.
- After removing a worktree, check the `.worktree/` parent is actually gone; an empty leftover
  directory is untracked noise. Remove it if nothing else lives there.
- Verify the end state and show it: `git -C <repo-root> worktree list`,
  `git -C <repo-root> branch`, and `git -C <repo-root> status --porcelain` (should be empty).

Then `git -C <repo-root> worktree prune` if any stale entries remain.
