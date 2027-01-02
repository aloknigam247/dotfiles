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
**Setup replaces your settings; back up what you want to keep.** See [before you install](docs/install.md).
Start PowerShell 7 **as Administrator** with `pwsh -NoProfile`, then run:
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
To skip the menu, [prepare your tools](docs/install.md) and use `pwsh -NoProfile` **as Administrator** in `D:\dotfiles`.
Separate menu names with commas. For example, to install LazyGit and [Neovim](neovim/README.md#neovim-on-windows):
```ps1
.\autosetup.ps1 -install lazygit, neovim
```

### Check
If you installed LazyGit, start a new PowerShell 7 session with `pwsh -NoProfile` to skip
[automatic updates](docs/update.md#automatic-updates). Run:
```ps1
lazygit --version
(Get-Item -LiteralPath "$env:APPDATA\lazygit\config.yml").Target
```
You should see the installed version and `D:\dotfiles\lazygit\config.yml`.

## Update

Start PowerShell 7 **as Administrator** with `pwsh -NoProfile`. [Check what will change](docs/update.md) first.
```ps1
Set-Location "D:\dotfiles"
git pull && git submodule update --init --recursive && .\autosetup.ps1 -update
```
- Setup updates only installed packages, with [some exceptions](docs/update.md#programs).
- Newer [Copilot and Windows Terminal settings](docs/update.md#copied-settings) are copied from your PC to the clone.
- The repository's [Git settings](docs/update.md#git-settings) replace yours, even if you skipped `git`.
- For new tools or settings links, [run the installer again](#install-with-the-menu).

With the `powershell` module, a new PowerShell 7 tab in Windows Terminal commits and pushes **all changes**
in the clone. Use `pwsh -NoProfile` to skip [automatic updates](docs/update.md#automatic-updates).

## More

These links open user guides in this repository, including one for Visual Studio, which you install separately.

- [Before you install](docs/install.md): check tool requirements and back up settings.
- [cptower](cptower/README.md#run): run the service for Copilot sessions and choose a GitHub account.
- [Git commit checks](git/commitlint.md#commit-format): see the commit message format and find the rules it must pass.
- [Neovim](neovim/README.md#markdown-preview): preview a saved Markdown file with mdview.
- [PowerShell predictor](powershell/PSDirectoryPredictor/README.md): get folder and command suggestions from history.
- [Updates](docs/update.md): see which programs and settings change and what gets pushed.
- [Vim](vim/README.md): look up commands for tabs, marks and repeated edits.
- [Visual Studio](mappings.md#visual-studio-ide): find shortcuts for definitions and references.
- [VS Code](mappings.md#visual-studio-code): look up shortcuts for file navigation and editing with multiple cursors.
