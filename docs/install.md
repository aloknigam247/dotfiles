# Before you install

Read [the installer](../autosetup.ps1) and each tool's `setup.ps1` first, for example [LazyGit](../lazygit/setup.ps1).
Setup installs Scoop if needed and can update Scoop paths in the clone's PowerShell profile.
If Scoop is already installed, check for `D:\Scoop\shims` or, if `D:\Scoop` is absent, `$HOME\scoop\shims`.

## Clone with SSH or GitHub CLI

From `D:\`, use either command instead of [cloning over HTTPS](../README.md#start).

With SSH:

```ps1
git clone --recurse-submodules git@github.com:aloknigam247/dotfiles.git
```

With GitHub CLI:

```ps1
gh repo clone https://github.com/aloknigam247/dotfiles.git -- --recurse-submodules
```

## Back up your settings

Setup can replace your settings and keeps only the first `.orig` backup.
Copy whole folders, such as Neovim's `queries` and `snippets`, yourself. For a regular folder, `.orig` does not
include the files inside.

## What each tool needs

Each name in [the menu](../README.md#install-with-the-menu) is a folder with a `setup.ps1` file.
For either install method, prepare the tools you plan to select in the same PowerShell session you use for setup:

- [AI](../AI/setup.ps1): Make sure npm, pip and WinGet are available.
  The [calculator](../mcp/server.py) needs the `mcp` package in the Python environment Copilot uses.
- [bat](../bat/setup.ps1): Install bat with Scoop first so setup can link the themes into its `current` folder.
  Set `$SCOOP_APPS` to Scoop's apps folder, for example `$SCOOP_APPS = "D:\Scoop\apps"`.
- [git](../git/setup.ps1): Check your [Git settings and backup](#git-settings). Install Node.js and npm first for
  [commit checks](../git/commitlint.md#how-its-wired) in every repository.
- [lazygit](../lazygit/config.yml): The default diff view needs `delta`. Without it, press `|` in LazyGit to use
  Git's own diff view.
- [mdview](../mdview/setup.ps1): Set `$env:XDG_CONFIG_HOME = "D:\apps"` so setup links the settings under `D:\apps`
  instead of the root of the drive. This option does not install the app.
- [Neovim](../neovim/setup.ps1): Make sure npm and WinGet are available.
- [powershell](../powershell/setup.ps1) and [windows_terminal](../windows_terminal/setup.ps1): Have WinGet available.
  For `powershell`, if Scoop is already installed, check that `D:\Scoop\apps` points to its apps folder.
  Also select `win_pkgs` if ripgrep or MSYS2 is missing. It installs packages but does not move Scoop.
- [win_pkgs](../win_pkgs/setup.ps1): Make sure pip and WinGet are available.

Setup runs npm and pip before WinGet can install Node.js or Python. If either command was missing, make it
available and repeat `-install` for the affected tools from `D:\dotfiles`, for example `.\autosetup.ps1 -install git`.
`-update` does not add the skipped packages.

## Git settings

Installing `git` or running `-update` creates `~\.gitconfig` if missing or replaces it with
[the repository's version](../git/.gitconfig) if it differs, even if yours is newer. Setup keeps only the first
`~\.gitconfig.orig` backup and never copies your edits back.

Selecting `git` installs `delta` for diffs and [custom hooks](../git/setup.ps1), but not Neovim, the configured
editor, or GitHub CLI. For GitHub over HTTPS, these settings replace your sign-in helper with
`C:\Program Files\GitHub CLI\gh.exe`. Install GitHub CLI separately or with [win_pkgs](../win_pkgs/setup.ps1)
and sign in with `gh auth login`.

On a new PC, there may be no original file to back up. If `~\.gitconfig` already includes `~/.gitconfig.orig`
but the backup is missing, create it with just your own settings before installing `git` again or updating.
Leave it empty if you have none. Otherwise setup can copy the include into the backup and Git will stop with
an include loop.

## Neovim

Without this repository's PowerShell profile, set the theme (`dark` or `light`) and paths in each new PowerShell
session before starting `nvim` so Neovim can find its settings and installed tools:

```ps1
$env:THEME = "dark"
$env:XDG_CONFIG_HOME = "D:\apps"
$env:XDG_DATA_HOME = "D:\apps"
```

### Markdown preview

Save the file, then run `:Mdview`. It needs the local mdview release configured in [init.lua](../neovim/init.lua).
Unnamed, modified, unreadable or non-file buffers are rejected.
