# What goes where

Keep what a new reader would otherwise have to ask again. Give each fact one home and link to it.
Before you plan, change or review something, read the root `AGENTS.md` and the guides it links for that part.

## Choose a home

Separate what the user does from what a change must preserve. Put the action in the user docs and the constraint in
the guide. If the action is already clear, add only the constraint. Reuse the existing page for the question.

| What did you learn? | Where it belongs |
| --- | --- |
| A product constraint that must never be broken | One line under **Boundaries** in the root `AGENTS.md`, even when several modules enforce it. Link from there to any explanation. |
| What the product is for, who relies on it, what it excludes or what was decided for the whole product | Root `AGENTS.md` |
| What one module is for, how it is used, its decisions and pitfalls | `<module>/AGENTS.md`. Use the owner's guide even if it has many callers. For a small area without a directory, use a named section in its parent's guide. |
| What the product does, why it is worth using, how to start and how to do common tasks | `README.md`, for human users only. Link to details and exceptions. Leave out implementation details, contributor procedures and AI instructions. |
| How to perform a task, use a setting or recover | `docs/<task>.md` for a task or `docs/<subject>.md` for a reference. Prefer the affected component's own user docs for behavior specific to it. |
| How a design fits together | If a design needs more than a few sentences, use `docs/design/<subject>.md` and link to it from the guide. |
| A specific question no one module owns, including a shared failure and its remedy | A knowledge page at `docs/knowledge/<subject>.md`. Name it after the shared subject, not the incident. |
| How to work here | Keep existing rules in place: `.github/copilot-instructions.md` for Copilot, `.github/triage.md` for issues, `CONTRIBUTING.md` for contributors. Otherwise use **Rules for changes** in the relevant guide. |
| A non-obvious reason needed only to read one block | A comment beside that block |
| A value, inventory, signature or ordinary control flow | Leave it in code, tests or configuration. Link to it if hard to find. |
| A proposal, progress, approval or history | Leave it in the issue, plan, PR or Git. |

Link each module guide from its nearest parent. List knowledge pages at the root under **Where to look** and link
them from the affected guides. Link user docs from the README. Use relative links inside a repository.
Never leave a rule, decision or limit for maintainers only in the README.

## Guide format

Use `# <product or module>` and these `##` headings in order. Always include **Purpose**. Consider the others and
omit those with nothing to say. Aim for one short paragraph of purpose. Give each decision its own bullet of
one or two sentences.

| Heading | What to write |
| --- | --- |
| Purpose | What is it for? Who uses it, how and where? What matters if it is wrong or lost? For a module, answer for its callers. |
| Boundaries | What must never happen? What is outside this scope or belongs to someone else? |
| Decisions | What choice still affects future work? Mention a rejected option only if someone is likely to suggest it again, and say why it was rejected. |
| Where to look | Which guide, page or entry point should I read for this task? |
| Rules for changes | What must I do, and when? Keep mandatory gates explicit. Link to the procedure. |
| Exceptions | Which shared rule differs here, what replaces it, where and why? State this at the narrowest affected scope. |

## Other pages

Keep established formats. For new pages use a descriptive title and these headings in order. Omit empty sections.

| Page | Format | Example |
| --- | --- | --- |
| README | Aim for 120 lines, excluding images. After the title, say what the product does and why it helps in one or two sentences. `## Features`: 5 to 8 lines, most useful first, each starting with a bold benefit and a short explanation. Use a real screenshot if the repository has one, never a mockup. `## Start`: the shortest path to a first result. `## Usage`: 4 to 8 tasks, each with a `###` heading in the user's words, one or two sentences and the command, keys or steps. `## More`: link to details with half a sentence per link. | Preview notes without uploading them. **Work offline** with local previews. Open a file to start. Under `### Print a note`, press Ctrl+P and select a printer. Link to print settings. |
| User docs | One `##` per task or setting. Give prerequisites, action, result and recovery as needed. | Print: select a printer and choose Print. If offline, check the queue before retrying. |
| Design | `## Purpose`, `## Boundaries`, `## Decisions`, `## Check` | Print the preview. Windows delivers the print job. Send it once: no answer does not mean it failed. Check with a delayed receipt. |
| Knowledge page | One `##` per question. Give the situation, action and how to check it. | Why do fonts change on paper? Check the printer's font substitution. Compare with a PDF of the same note. |

## Keep it current

Whoever makes the change updates the affected pages and links in the same change. Edit the README only when the
change matters to someone choosing or using the product. An internal change alone needs no README edit.

Replace a decision in place or remove it when it no longer matters. Remove obsolete text, empty sections and
broken links. If the answers still hold, leave them alone.

Code review checks accuracy, placement, format and links, including affected pages not in the diff.

If a guide and the code disagree, find out which is right. Fix the wrong one within the agreed scope, or report
the conflict if unsure or outside scope.
