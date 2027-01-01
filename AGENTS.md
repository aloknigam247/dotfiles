# dotfiles navigation

## Purpose

- **Purpose:** settings, tools, machine setup and shared AI instructions.
- **User:** a single user, on their own Windows PCs.

A link to the wrong checkout sends edits to the wrong place; a second install can overwrite local changes without
a new backup.

## Boundaries

Never needed; do not add code, options or checks for these, and leave existing support as it is:

- other people's machines
- macOS or Linux
- old versions of the tools it configures

## Decisions

- Keep the install menu selection readable without a Nerd Font. On a fresh PC those fonts may not be installed.
- Deduplicate packages, not config files. Different modules ship different files with the same name.
- Deploy [Git config](git/setup.ps1) one way. Machine management edits the home file directly; a link would write
  through into Git. Keep the `.orig` include for the machine's original settings.

## Where to look

Repository conventions and package/module authoring rules live in
[.github/copilot-instructions.md](.github/copilot-instructions.md).

### Module lookup

| Module | Start here |
| --- | --- |
| `AI` | [Guide](AI/AGENTS.md): Copilot agents, skills, configuration, and deployment. |
| `clangd` | Platform configs selected by [setup](clangd/setup) and [setup.ps1](clangd/setup.ps1). |
| `cptower` | [Guide](cptower/AGENTS.md): AHP service entrypoints and development. |
| `cptower_tests` | Test project linked from the [cptower guide](cptower/AGENTS.md#layout). |
| `git` | [Deployment](git/setup.ps1), [commitlint guide](git/commitlint.md), and [hook](git/hooks/commit-msg). |
| `mcp` | [server.py](mcp/server.py); launch configuration in the [AI guide](AI/AGENTS.md). |
| `mdview` | [config.toml](mdview/config.toml) and [setup.ps1](mdview/setup.ps1); configuration, not app source. |
| `neovim` | [Guide](neovim/AGENTS.md): startup, plugin configuration, and editor workflow. |
| `powershell` | [Guide](powershell/AGENTS.md): profile startup and module lookup. |
| `tcsh` | [tcshrc](tcsh/tcshrc), including its Completions block, [precmd](tcsh/precmd), and [setup](tcsh/setup). |
| `win_pkgs` | Shared Windows tool packages in [setup.ps1](win_pkgs/setup.ps1). |

Other directories hold one tool's config; list the directory and read its `setup` or `setup.ps1`, if present, for
linked files and destinations.

### Shared entrypoints

- [.commitlint-scopes.json](.commitlint-scopes.json): repository scopes consumed by
  [git/commitlint.config.js](git/commitlint.config.js).
- [.gitmodules](.gitmodules): submodule paths and upstream URLs; see [README.md](README.md) for cloning.
- [mappings.md](mappings.md): Visual Studio and VS Code shortcut reference.
- [menu.sh](menu.sh): standalone Bash menu demo, not the menu used by either installer.

## Rules for changes

### Install and link flow

Run installers only from the root of the checkout that should own the live config links, never a temporary worktree.
Read the selected module's setup first: these scripts change installed software and user configuration.

- [autosetup](autosetup) is the Bash installer. Its `app_list` selects modules; each module's `setup` supplies file
  links and shell commands. The installer backs up existing destinations, links files, then evaluates the commands.
- [autosetup.ps1](autosetup.ps1) requires elevation. It discovers `setup.ps1` modules, selects them with `-install`,
  the interactive menu, or `-update`, then collects their declarations. It deploys configurations and GitHub releases
  before dispatching the deduplicated package lists. Follow `linkConfigs`, `copyOrUpdateConfigs`, and `deployConfigs`
  for destination handling; `-update` skips `linkConfigs` and refreshes only existing copies, which can copy newer
  user settings back into the repository, so new links or copy destinations need `-install`.
  Selecting a module also runs `updateScoopAppPaths`, which rewrites `$scoop_app_paths` in
  [powershell/profile.ps1](powershell/profile.ps1).
  `linkConfigs` links entries in `$files`, such as the MCP launch configuration in [AI setup](AI/setup.ps1).
  For `$files_copy`, only `-update` compares timestamps. `-install` overwrites a differing live file even if it
  is newer. The first backup is kept, not refreshed. `$files_deploy` never copies home edits back.

## Exceptions

- [repo_standard.md](repo_standard.md): what each of the user's repositories should have. This one has no CI or gate,
  because [changes are validated locally](.github/copilot-instructions.md#continuous-integration), and the Auto Update
  job in [powershell/profile.ps1](powershell/profile.ps1) stages all changes Git sees in `D:\dotfiles`, commits
  and pushes the checked-out branch, normally `main`.
