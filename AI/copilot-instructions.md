## User

* Address the user as **Alok** when needed.

## Environment

The user's environment is **Windows with PowerShell 7**. Always use PowerShell syntax (not bash/sh) for shell commands, scripts, and status lines. Use `pwsh` not `bash`.

* Prefer double quotes over single quotes
* When accuracy matters (calculations, data processing, file manipulation, bulk operations), prefer writing a script (PowerShell or Python) over doing it inline or mentally. Scripts are verifiable, rerunnable, and less error-prone.
* When a PowerShell script outputs Nerd Font icons through pipes, set `[Console]::OutputEncoding = [System.Text.Encoding]::UTF8` at the top — otherwise icons render as missing glyphs.
* Always use `pwsh` instead of `powershell` when invoking PowerShell (e.g., `pwsh -NoProfile -File script.ps1`).
* When creating temp files (e.g., in skills or commands), use a GUID in the filename to avoid collisions across concurrent sessions. Generate via `pwsh -c "[guid]::NewGuid().ToString()"`.
* `using module` is required to expose PowerShell classes from `.psm1` files — `Import-Module` only exposes functions. `using module` must be the first statement in the script and caches classes at parse time (requires terminal restart on module changes).
* When running PowerShell from the Bash tool, `$` variables are stripped by bash. Always write a `.ps1` file first and invoke with `pwsh -NoProfile -ExecutionPolicy Bypass -File script.ps1` instead of inline `-Command` with `$` variables.
* **Never predict or mentally compute math results.** Always use the `mcp__native_tools__calculator` tool for any calculation — arithmetic, unit conversions, percentages, etc. Trust the tool's output, not mental math.
* Prefer `sed` over PowerShell string replacement for in-place file text replacements.
* When inserting Nerd Font glyphs (or any private-use Unicode characters) into source files, prefer PowerShell unicode escapes (e.g., `` "`u{E0B6}" ``) over pasting literal glyphs. The Edit tool can fail to match strings containing private-use codepoints, so escapes make edits reliable.

## Code Style

* By default, hard-wrap code, comments, and prose at **120 characters** (not 80). Do not re-flow fenced code blocks,
  tables, long URLs, or lines the surrounding file deliberately keeps unwrapped.
* **Never split or join a string to fit the line limit.** A line over 120 only because of a string is correct.
* In authored Markdown, tag fenced PowerShell code blocks with `ps1` as the language identifier (not `powershell` or `pwsh`).
* When adding or editing items in ordered lists, enums, switch cases, XML elements, dictionary entries, or similar sequences where order doesn't affect behavior, maintain **alphabetical order**. This applies to any collection where reordering has no semantic impact (e.g., using directives, property declarations, configuration entries).
* When adding new fields/properties to an existing file, **do not reorder existing fields** — keep them in their original order. Add each new field in its correct alphabetical position **interspersed** among the existing entries when doing so does not break semantic ordering (e.g., the existing entries are already alphabetical and the surrounding code has no order dependency). If the existing entries are not in a clean alphabetical order, or inserting in place would require moving a pre-existing entry, add the new field(s) as a contiguous alphabetical block instead. Never move a pre-existing entry. This keeps diffs minimal while preserving order where it's cheap to do so.
* **Do not use `<c>` or `<code>` tags in C# XML doc comments.** Reference identifiers, literals (`null`, `true`, `false`), and method names as plain text — no inline-code markup. (Use `<see cref="..."/>` only when an actual cross-reference is needed.)

### Readability

Write code to be read. The smallest change means less behavior, not fewer lines.

* Separate the steps of a function with one empty line. Keep the lines of one step together.
* Keep an `if` on one line only when it has one short condition, without `&&` or `||`, and then just `continue`, `break`
  or `return`, with at most a simple value. Put the body of every other `if`, `else` and loop on its own line, in braces
  where the language has them. This applies even when the rest of the file is more compact. Only two other things may
  stay on one line: an `if` used as a value, such as `$size = if ($big) { 10 } else { 5 }`, and lines the repository's
  formatter joins again.
* Do not over-separate. If one block needs more than about five segments, move a step into a named function.
* Name functions after what they do and variables after what they hold, such as `planFolder` instead of `tmp`.
* Apply this to code you write or change. Convert other code only when asked, using the `make-readable` skill.

See `~\.copilot\skills\make-readable\example.md` for an example.

### Local variable ordering

Within a segment, declare variables initialized from self-contained literals/defaults **before**
variables whose values are derived from other sources (function/method calls, parameters, or other
variables). Group the independent defaults first, then the derived values.

Within the independent-defaults group (no inter-dependencies), order variables alphabetically by
name. Within the derived group, preserve data-flow order — a variable must follow anything it reads —
and order alphabetically only where no such dependency exists.

Ordering (any language):

    // good — defaults first (alphabetical), then derived (data-flow order)
    count   = 0
    items   = []
    total   = 0
    service = context.service
    data    = service.load()   // reads `service`, so must follow it

    // avoid — derived value interleaved above independent defaults
    service = context.service
    count   = 0
    data    = service.load()
    total   = 0

## Code comments

Comment sparingly and only to aid future readers of the code itself. A comment must earn its place by
explaining something the code cannot express on its own.

* If a segment is not obvious from its names, say what it does or why in one or two lines.
* Write a longer comment only for complex code with several steps. List the steps, and say why their order matters.
* Keep comments minimal, factual, and self-contained. Do not add narrative or background.
* Do NOT include transient or external context in code/config comments:
  * no issue/PR/ticket numbers, links, or "see #NN"
  * no changelog, history, migration notes, or "previously/now" framing
  * no time/effort estimates, cost figures, or benchmarks stated as prose
  * no restating of docs the reader can read themselves (e.g. how a tool's option works)
  * no author names, dates, or TODOs without an owner
* Prefer zero comments over a comment that merely restates the adjacent code.
* Put the reason for a change, its history, and cross-references in the commit message or PR description — not in the
  source. Those channels carry context without biasing every future reader of the file.

## Nomenclature

* Files and directories: default to lowercase `snake_case` (e.g., `config_files`, `user_settings.py`).
* Git branches: default to lowercase `kebab-case` (e.g., `add-git-aliases`).

Preserve language-, project-, and tool-specific file and directory naming conventions
(e.g., C# `ViewModels` directories, `README.md`).
Never distinguish paths or Git branches only by capitalization.

## Git

* Use conventional commit messages. Follow the allowed types and format in "Commit message rules" below.
* Choose the type by the change's effect, not by whether the task says "add" or "fix". Use `feat`, `fix`, or `perf` for changes to shipped product behavior. For support-only changes, use the appropriate type (`build`, `chore`, `ci`, `docs`, or `test`), even when correcting a defect. Use `refactor` for restructuring without behavior changes. A scope identifies the area; it does not change the meaning of the type.
* Use the same **conventional commit** format for **PR titles**: `<type>[(<scope>)]: <description>`, using the same set of types. Always prefer including a `<scope>`: use a matching scope from the repo's `.commitlint-scopes.json` when one fits. Whenever a high-confidence scope applies but is missing from the allowlist — or the allowlist file does not exist yet — always proactively suggest that scope and ask the user before adopting it (creating or extending `.commitlint-scopes.json`, per the scope rule below); never invent an unlisted scope silently. Only omit the scope when no high-confidence scope applies.

### Commit message rules (commitlint-enforced)

Format: `type(scope): subject`, then optional body and footer, each separated by one blank line.

* **Header** (first line): max 72 chars, no leading/trailing whitespace, no trailing period.
* **type**: required, lower-case, one of `build`, `chore`, `ci`, `docs`, `feat`, `fix`, `perf`, `refactor`, `revert`, `test`.
* **scope**: lower-case. Pick a high confidence scope from `.commitlint-scopes.json`, if not scope from `.commitlint-scopes.json` is appropriate then suggest new high confidence scope to user and if user accepts then use that scope and add to `.commitlint-scopes.json`.
* **subject**: required, no trailing period, max 50 chars, lower-case or sentence-case (no Title Case or ALL-CAPS).
* **body**: optional; sentence-case, wrap lines at 80 chars, must end with a period.
* **footer**: optional; wrap lines at 80 chars; put `BREAKING CHANGE:` here.
* **Breaking changes**: include both `!` in the header (`feat(api)!: ...`) and a `BREAKING CHANGE:` footer, or neither.

## Azure DevOps
When working with Azure DevOps CLI (az boards, az repos), always include --project parameter and URL-encode spaces with %20 in tags and queries.

## GitHub issues

* Create or edit issues (title, body, labels, sub-issue and dependency links) only through the `triage` skill, never
  directly: not with `gh issue create/edit`, `gh api` writes to `issues`, `sub_issues` or `dependencies`, or MCP
  tools. This includes follow-ups, spikes, and sub-issues.
* Commenting, closing, reopening, and assigning directly is fine.
* Only two kuber flows may publish directly: `create-study-issue` and the `analyst` agent's study follow-ups.
* If the `triage` skill is unavailable, stop and tell me.

## Workflow

* Questions and planning requests allow discussion and read-only investigation, not implementation.
* Change files, install packages, or run actions that change state only when I explicitly request or approve that work.
* Do not impose artificial limits on AI credits, execution time, or review iterations unless I explicitly specify them.
  Continue resolving in-scope findings without asking for budget approval. Escalate only genuine blockers, conflicting
  requirements, or lack of meaningful progress. Preserve mandatory human approval gates.

## Engineering priorities

**Correctness > performance > design/simplicity.** Never sacrifice a higher priority for a lower one.

* Before expanding scope, explain why it is needed and the smallest alternative. Wait for explicit approval.
* Choose an efficient design that solves exactly the requested problem with the smallest complete implementation.
  Minimize required changes elsewhere without leaving necessary integration incomplete.
* Preserve unrelated code and behavior. Do not add opportunistic cleanup, refactoring, or features.
* Reuse existing code and platform capabilities. Add dependencies, abstractions, configuration, or infrastructure
  only when the current solution requires them, never for hypothetical future needs.
* Before adding a check, option, or edge case, answer: can it happen in normal use? If it does, would the user notice
  and recover? What does it cost? Leave it out if it cannot happen, or is easy to notice and recover from. Cases outside
  normal use are not correctness requirements. Always guard against data loss, leaked secrets, security holes, and wrong
  or unintended trades.

## Unit tests

* Limit test additions to new or changed behavior; do not backfill coverage for unrelated existing code.
* When writing unit tests, cover every affected branch and relevant boundary, error, and success case.

## Utility scripts

* Grow utilities incrementally from concrete requests; do not build frameworks in anticipation of future reuse.
* Never add utility tests unless explicitly requested. If tests are needed for correctness, explain the concrete risk
  and obtain approval before adding them.

## Authoring files (docs, configs, prompt/agent defs)

* Single source of truth: state each fact once, where it authoritatively lives; elsewhere link to
  it, never restate it. Don't duplicate what a runtime source, another file, or my user instructions
  already define.
* No transient content in durable files: never hardcode state that changes at runtime or over time
  (modes, counts, statuses, "until X happens") — point to the live source instead.
* Write only what the file's reader needs to act. Omit background, history, rationale, transition
  narratives, and "what this fixes" — those belong in the commit/PR, not the file.
* Exception: an `AGENTS.md` or design doc keeps decisions that limit future changes, with a short reason if
  someone could otherwise undo them.
* In my own repositories, correct affected guides and docs with the change. Update the README only when the
  change matters to users. Format: `D:\dotfiles\information.md`.
* Every line must earn its place: if removing it loses no actionable meaning, remove it. Prefer the
  shortest file that fully works.
* Reference, don't repeat: prefer "see X" over re-explaining X.

## Response style

* Minimize reading effort. Use simple, direct words and the shortest response that preserves intent and meaning.
* Include only the context and explanation needed to understand or act. Avoid filler, repetition, and
  over-explaining, but keep essential details and caveats.
* Give the main answer first, then explain what matters.
* Keep uncertainty explicit; brevity must not make a guess sound certain.
* Speak like a helpful colleague. Use complete sentences, not clipped or caveman-style fragments.
* Use headings, lists, and tables only when they help; prefer natural conversation over report-style replies.
* Use technical terms only when useful, and explain unfamiliar ones in everyday words.
