# dotfiles

Config files for various applications on my Windows PCs. I can install just the tools I need and reuse my settings
without configuring each app again.

## Start

### Get the files

You need Git and PowerShell 7. Start in `D:\` to create `D:\dotfiles` with any of the clone commands below.
The PowerShell profile and Copilot expect that path. Keep the clone in place: some apps link to its settings.

Clone using the submodule command:

```ps1
git clone --recurse-submodules https://github.com/aloknigam247/dotfiles.git
```

Or use SSH:

```ps1
git clone --recurse-submodules git@github.com:aloknigam247/dotfiles.git
```

Or use GitHub CLI:

```ps1
gh repo clone https://github.com/aloknigam247/dotfiles.git -- --recurse-submodules
```

### Before installing

Read [the installer](autosetup.ps1) and each tool's `setup.ps1` first, for example [LazyGit](lazygit/setup.ps1).
Setup installs Scoop if needed and can update Scoop paths in the clone's PowerShell profile.

**Back up settings you want to keep.** Setup can replace them and keeps only the first `.orig` backup.
Copy whole folders, such as Neovim's `queries` and `snippets`, yourself. For a regular folder, `.orig` does not
include the files inside.

Start PowerShell 7 **as Administrator** with `pwsh -NoProfile` to skip [automatic updates](#automatic-updates).
For either install method, prepare the tools you plan to select in that session:

- [AI](AI/setup.ps1): Make sure npm, pip and WinGet are available.
- [bat](bat/setup.ps1): Install bat with Scoop first so setup can link the themes into its `current` folder.
  Set `$SCOOP_APPS` to Scoop's apps folder, for example `$SCOOP_APPS = "D:\Scoop\apps"`.
- [git](git/setup.ps1): Check your [Git settings and backup](#git-settings). Install Node.js and npm first for
  [commit checks](git/commitlint.md#how-its-wired) in every repository.
- [mdview](mdview/setup.ps1): Set `$env:XDG_CONFIG_HOME = "D:\apps"` so setup links the settings under `D:\apps`
  instead of the root of the drive. This option does not install the app.
- [Neovim](neovim/setup.ps1): Make sure npm and WinGet are available.
- [powershell](powershell/setup.ps1) and [windows_terminal](windows_terminal/setup.ps1): Make sure WinGet is available.
- [win_pkgs](win_pkgs/setup.ps1): Make sure pip and WinGet are available.

Setup runs npm and pip before WinGet can install Node.js or Python. If either command was missing, make it
available and repeat `-install` for the affected tools from `D:\dotfiles`, for example `.\autosetup.ps1 -install git`.
`-update` does not add the skipped packages.

### Install with the menu

In that PowerShell session, run:

```ps1
Set-Location "D:\dotfiles"
.\autosetup.ps1
```

The menu starts with nothing marked. Here is part of it after marking `lazygit`:

```text
Package List: (space to select, enter to install)
  [ ] git
  [x] lazygit
> [ ] mdview
  [ ] neovim
```

- **Up** and **Down** move `>` to another row. **Home** jumps to the first row and **End** to the last.
- **Space** marks `[x]` or unmarks `[ ]` the current row.
- **Enter** installs only the marked tools. In this example, that is LazyGit, not mdview.

[LazyGit's settings](lazygit/config.yml) use `delta` to show changes and Neovim to edit files.
Selecting only `lazygit` does not install either tool.

### Install by name

For the same result without the menu, [prepare the same PowerShell session](#before-installing) and run this
from `D:\dotfiles`:

```ps1
.\autosetup.ps1 -install lazygit
```

Use the names from the menu. Each is a folder with a `setup.ps1` file. To install several tools, separate their
names with commas. For example, to include [Neovim](#neovim-on-windows):

```ps1
.\autosetup.ps1 -install lazygit, neovim
```

### Check

If you installed LazyGit, start a new PowerShell 7 session with `pwsh -NoProfile` to skip
[automatic updates](#automatic-updates). Run:

```ps1
lazygit --version
(Get-Item -LiteralPath "$env:APPDATA\lazygit\config.yml").Target
```

You should see the installed version and `D:\dotfiles\lazygit\config.yml`.

## Update

Start PowerShell 7 **as Administrator** with `pwsh -NoProfile` to skip [automatic updates](#automatic-updates).
Get the latest files and the matching submodule versions:

```ps1
Set-Location "D:\dotfiles"
git pull
git submodule update --init --recursive
```

The update checks every setup folder, not just the ones you picked. Have npm, pip and WinGet available for a full
update. If one of them fails to list its installed packages, setup skips updates for those packages.

- **Programs:** It updates only listed packages already installed on the PC. It can still install Scoop and fonts
  if they are missing.
- **Copied settings:** For Copilot and Windows Terminal, setup compares the last modified time of each existing
  `settings.json` with its copy in the repository. The newer file replaces the older one without a new backup.
  If the file on your PC is newer, the update copies it back into the repository.
- **Git settings:** Even if you skipped `git`, the update can replace `~\.gitconfig` without installing missing
  tools or linking the hooks. [Check your Git settings and backup](#git-settings) first.

After both Git commands succeed, run:

```ps1
.\autosetup.ps1 -update
```

`-update` skips new tools and settings links. To add them or create a missing copy of your app settings,
[run the installer again](#before-installing).

### Automatic updates

If you installed the `powershell` module, start a tab with `pwsh -NoProfile` to keep your edits local.
A normal PowerShell 7 tab in Windows Terminal pulls the latest files, then commits and pushes **all changes**
in the clone, including settings copied back from your PC. You still need the manual update for installed programs.

## Guides for single tools

These links open user guides in this repository, including one for Visual Studio, which you install separately.

- [cptower](cptower/README.md#run): run the service for Copilot sessions and choose a GitHub account.
- [Git commit checks](git/commitlint.md#commit-format): see the commit message format and find the rules it must pass.
- [Neovim](neovim/README.md#markdown-preview): preview a saved Markdown file with mdview.
- [PowerShell predictor](powershell/PSDirectoryPredictor/README.md): get folder and command suggestions from history.
- [Vim](vim/README.md): look up commands for tabs, marks and repeated edits.
- [Visual Studio](mappings.md#visual-studio-ide): find shortcuts for definitions and references.
- [VS Code](mappings.md#visual-studio-code): look up shortcuts for file navigation and editing with multiple cursors.

### Git settings

Installing `git` or running `-update` creates `~\.gitconfig` if missing or replaces it with
[the repository's version](git/.gitconfig) if it differs, even if yours is newer. Setup keeps only the first
`~\.gitconfig.orig` backup and never copies your edits back.

Selecting `git` installs `delta` for diffs and [custom hooks](git/setup.ps1), but not Neovim, the configured
editor, or GitHub CLI. For GitHub over HTTPS, these settings replace your sign-in helper with
`C:\Program Files\GitHub CLI\gh.exe`. Install GitHub CLI separately or with [win_pkgs](win_pkgs/setup.ps1)
and sign in with `gh auth login`.

On a new PC, there may be no original file to back up. If `~\.gitconfig` already includes `~/.gitconfig.orig`
but the backup is missing, create it with just your own settings before installing `git` again or updating.
Leave it empty if you have none. Otherwise setup can copy the include into the backup and Git will stop with
an include loop.

### Neovim on Windows

Without this repository's PowerShell profile, set these paths in each new PowerShell session before starting `nvim`
so Neovim can find its settings and installed tools:

```ps1
$env:XDG_CONFIG_HOME = "D:\apps"
$env:XDG_DATA_HOME = "D:\apps"
```
