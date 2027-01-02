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

### Install with the menu

Read [the installer](autosetup.ps1) and each tool's `setup.ps1` first, for example [LazyGit](lazygit/setup.ps1).
**Back up settings you want to keep.** Setup can replace them and keeps only the first `.orig` backup.
It installs Scoop if needed and can update Scoop paths in the clone's PowerShell profile.
For [Neovim](neovim/setup.ps1), make sure npm and WinGet are available before you start.

Open PowerShell 7 **as Administrator** and run:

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

### Install by name

To skip the menu, run this instead from `D:\dotfiles` in PowerShell 7 **as Administrator**. Use the names from the
menu, separated by commas. Each name is a folder containing `setup.ps1`.

```ps1
.\autosetup.ps1 -install lazygit, neovim
```

Without this repository's PowerShell profile, set these paths in each new PowerShell session before starting `nvim`
so Neovim can find its settings and installed tools:

```ps1
$env:XDG_CONFIG_HOME = "D:\apps"
$env:XDG_DATA_HOME = "D:\apps"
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
- **Git settings:** Setup creates `~\.gitconfig` if missing or replaces it with the repository's version if it
  differs, even if yours is newer. It keeps only the first `~\.gitconfig.orig` backup and never copies your edits back.

After both Git commands succeed, run:

```ps1
.\autosetup.ps1 -update
```

`-update` skips new tools and settings links. To add them or create a missing copy of your app settings,
[run the installer again](#install-with-the-menu).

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
