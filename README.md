# dotfiles

Config files for various applications on my Windows PCs. I can install just the tools I need and reuse my settings
without configuring each app again.

## Start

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

To install LazyGit with these settings, read [the installer](autosetup.ps1) and [the LazyGit setup](lazygit/setup.ps1)
first. Back up settings you want to keep: setup can replace them and keeps only the first `.orig` backup.
It installs Scoop if needed and can update Scoop paths in the clone's PowerShell profile.

Open PowerShell 7 **as Administrator** and run:

```ps1
Set-Location "D:\dotfiles"
.\autosetup.ps1 -install lazygit
(Get-Item -LiteralPath "$env:APPDATA\lazygit\config.yml").Target
```

The last line should show `D:\dotfiles\lazygit\config.yml`. To check the program as well as the link, open a new
PowerShell 7 window and run `lazygit --version`. It should print the installed version.

To choose other tools, read each tool's `setup.ps1`, then run `.\autosetup.ps1` from `D:\dotfiles` as Administrator.
Use Up and Down to move, Space to mark tools and Enter to install the marked ones.

If you install `powershell`, opening a PowerShell 7 tab in Windows Terminal can pull updates, then commit and push
all changes Git sees in `D:\dotfiles`. To skip the profile, launch `pwsh -NoProfile` directly.

## More

- [Copilot sessions with cptower](cptower/README.md)
- [Git commit checks](git/commitlint.md)
- [Neovim settings and Markdown preview](neovim/README.md#gui-settings)
- [PowerShell directory and command suggestions](powershell/PSDirectoryPredictor/README.md)
- [Vim commands](vim/README.md)
- [Visual Studio and VS Code shortcuts](mappings.md)
