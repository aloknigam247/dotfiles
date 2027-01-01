---
name: make-readable
description: >-
  Rewrites existing code in the user's readable style, with separated steps, clear names and short comments, without
  changing what it does. Use when the user asks to make code readable, clean up compact code, or convert a function,
  file or folder to this style.
---

# Make readable

Rewrite existing code so it is easy to read. What it does must stay exactly the same.

The user instructions define the style, under Readability, Local variable ordering and Code comments. The
[example](example.md) shows it.

## Scope

- Convert only what the user names. Ask if they name nothing.
- For an open PR, convert only the code it adds or changes.
- Skip generated, minified and third-party code, and leave code that already reads well.
- Convert one module per new PR, so the user can review it. For more than that, list the parts first and ask where to
  start.

## Before editing

1. For an open PR, use a worktree on its branch. Otherwise, create a worktree and branch from the latest default branch.
   Follow the repository's instructions.
2. Build the code, run the linter and the tests that cover it, and note the results.
3. For a function no test covers, change only empty lines, comments and local variable names, and split one-line
   statements. Ask before doing more.

## Convert

1. Find the steps of each function and separate them. Split one-line statements that the style does not allow.
2. Rename local variables, parameters and private functions whose names do not tell their purpose. Keep names that other
   code, users or data rely on: public functions, parameters passed by name, settings, command options, database
   columns, and log and error text.
3. Move a step into a named function where the style asks for it. Keep the order of operations and the error handling.
4. Add the comments the style asks for. Keep existing comments unless they only repeat the code.

Do not fix bugs, slow down code that runs often, or move code between files. Note bugs for the user instead.

## Check

1. Run the formatter, then the same build, linter and tests. The results must match the ones from before.
2. Read `git diff --ignore-blank-lines`. Every change must be a name, a comment, a reordered declaration that makes no
   calls, a statement split into lines or steps, or a step moved into a function.
3. Undo any change you cannot show is safe.

## Hand over

Follow the repository's code review and PR rules. In the PR, list the renamed and new functions, the code without tests,
and any bugs you noted.
