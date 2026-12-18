---
description: >-
  Learn from a corrected or rejected proposal, plan, code change, or review by repairing its responsible instruction
  or review source. Use when the user asks to calibrate recurring behavior, not for every edit or rejection.
name: calibrate
---

# Calibrate

Repair the source of a recurring mismatch. Do not add a preference journal, change live instructions, publish, or
substitute a model verdict for human approval.

## Diagnose and agree

1. Recover the original task, rejected output, correction, and relevant source/review evidence. Do not copy private
   history wholesale. Distinguish changed requirements, missing facts, and one-off choices from a reusable defect.
   If no reusable defect is established, explain that and stop.
2. Inspect which instructions, skills, agents, and review rules were actually used. Find the narrowest authoritative
   source that caused the mismatch. Prefer removing or clarifying an existing rule; do not duplicate it in other layers.
3. Choose the smallest stage that demonstrates the problem. Reuse existing evidence; do not require a baseline script.
   Define success and what must not regress. Include a related case hidden from the editor.
4. Get explicit approval for the experiment, edit targets, input data, model account, and any executable checks or
   extensions. Freeze those choices before running. Changing the criteria or revealing a held-out case requires a new
   experiment with a fresh holdout.

## Prepare the experiment

Use Windows Terminal, PowerShell 7.4+, Git, `gh`, Node.js, and Copilot CLI with the `calibrate` workflow registered.
Create a UTF-8 JSON manifest in the session's files directory, outside the checkout. Include only approved content;
the workflow retains local snapshots, evidence, and the proposed patch alongside the manifest.

| Field | Meaning |
|---|---|
| `auth` | Optional `gh` account selector `{ "host": "...", "login": "..." }`; defaults to the Copilot login. Never include tokens. |
| `autoTier` | Required advertised routing profile for `model: "auto"`. |
| `cases` | Each case needs a unique `id`, original `prompt`, nonempty string array `criteria`, and boolean `heldOut`. Include both `true` and `false` cases. |
| `cases[].agent` | Optional custom agent to select for that replay. |
| `cases[].artifacts` | Checkout-relative text outputs to collect, including ignored drafts not captured by Git. |
| `cases[].commands` | Approved PowerShell checks for claims that require execution. Make failures throw or return a nonzero exit code. |
| `cases[].inputs` | Checkout-relative text files the judge needs, captured before replay. Include the original code or plan being reviewed. |
| `correction` | Explain the user's correction to the editor, not the replay or judge. |
| `issueAuth` | Optional `gh` account selector for the read-only issue snapshot given to `plan-review`; defaults to `auth`. |
| `model` | Explicit model for all roles; follow the caller's model policy. |
| `repository` | Absolute path to the root of a clean checkout. Only committed task files enter the fixture. |
| `reviewBase` | For a Git diff review, specify the original comparison commit, a distinct ancestor of `revision`. Required for `code-review`. |
| `revision` | Optional Git revision; defaults to `HEAD`. |
| `sources` | Each file needs a unique `id`, absolute `path`, fixture `destination`, and boolean `editable`. Mark only approved targets editable. |
| `sources[].agent` | For `agents\<name>.agent.md` or `agents\<name>.md`, select the same name in every case. |
| `sources[].workflow` | For `extensions\<name>\extension.mjs`, declare the matching workflow name. Use one review entrypoint per experiment. |

Use lowercase letters, digits, underscores, or hyphens in IDs. List individual context files and their dependencies,
for example `home\skills\triage\SKILL.md` or `repo\.github\copilot-instructions.md`. Do not include credentials,
history, launch settings, hooks, or MCP configuration. Use consistent edit permissions for aliases.

Keep prompts self-contained. Use relative paths for task files and quote absolute Windows paths to copied sources.
For a review, identify the input checkout as the target and provide the original inputs, not just the reviewer's
response. `code-review` reads the original checkout rules, so only its extension entrypoint may be editable in that
experiment. Calibrate project rules separately. Each case must exercise the changed sources.
If a task needs unavailable data, external writes, or unsupported tools, stop rather than simulating it.

## Run and judge

Call `run_dynamic_workflow` with name `calibrate` and `args: { "manifest": "<absolute path>" }`. Set no limits unless
requested. The [runner](scripts/run_calibration.ps1) uses fresh visible sessions. It loads candidate instructions from
copied context, then moves task operations to a separate input checkout. Replays get every tool and permission inside
a sandbox limited to the fixture, without network or credentials. The independent judge gets the original task,
frozen inputs, criteria, and generated evidence. External CLI usage is separate from workflow subagent usage.

Inspect the completed run using `dynamic_workflows_manage` with `operation: "inspect-run"`. Report launch, permission,
or evidence failures without relaxing restrictions. A repeated candidate or invalid edit, stalled improvement, or failed
holdout pauses the loop. Explain the remaining gap rather than continuing automatically.

## Handoff

For `ready-for-approval`, show `changes.diff`, criterion results, and any limits of the evidence. Verify the original
source hashes still match. Retain failed-run evidence for diagnosis.

Only after explicit approval, apply the repair in the owning repository's separate worktree and follow its review and
publication rules. Retain a focused regression example if requested.
