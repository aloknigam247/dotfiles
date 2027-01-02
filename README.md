# dotfiles

Set up a Windows PC with the tools you choose. Keep their settings in Git so you can reuse them on another PC
without configuring each app again.

## Features

- **Choose what to install.** Pick tools from a menu and get their settings at the same time.
- **Share settings across PCs.** Edit a linked file once and pull the change on another PC.
- **Update in one run.** Refresh installed tools and copied settings together.
- **See Git status as you work.** The PowerShell prompt shows your branch and local changes.
- **Type less.** The PowerShell profile suggests past commands and completes Git commands with Tab.
- **Use matching colors.** Windows Terminal and Neovim share light and dark Catppuccin themes.
- **Edit with plugins ready to use.** Neovim sets up code completion and highlights Git changes.
- **Give Copilot your own shortcuts.** Reuse your instructions and skills across projects.

## Start

Install [Git for Windows](https://git-scm.com/install/windows) and the
[PowerShell 7 MSI](https://learn.microsoft.com/en-us/powershell/scripting/install/install-powershell-on-windows).
From `D:\` in PowerShell 7, clone the repository with its submodules:

```ps1
git clone --recurse-submodules https://github.com/aloknigam247/dotfiles.git
```

You can also [clone with SSH or GitHub CLI](docs/install.md#clone-with-ssh-or-github-cli).
Keep the clone at `D:\dotfiles`. The PowerShell profile and Copilot expect that path, and some apps link to its files.

### Install with the menu

**Back up settings you want to keep.** Setup can replace them. [Check what your tools need](docs/install.md) first.
Start `pwsh -NoProfile` **as Administrator** to skip [automatic pushes](docs/update.md#automatic-updates).

```ps1
Set-Location "D:\dotfiles" && .\autosetup.ps1
```

The menu starts at the top with nothing marked. Here's part of it after you mark `lazygit` and move down one row:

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

Setup installs Scoop if needed. Browse the clone with `lazygit.exe --path D:\dotfiles` in a new `pwsh -NoProfile`.

## Usage

If you install `powershell`, opening a PowerShell 7 tab in Windows Terminal can commit and push **all changes**
in `D:\dotfiles`. To keep edits local, start `pwsh -NoProfile` from **Win+R** each time, even after an update.

### Install more tools
Start `pwsh -NoProfile` **as Administrator** in `D:\dotfiles` and use the menu or give names separated by commas.
For this example, [Neovim needs npm and WinGet](docs/install.md#what-each-tool-needs):

```ps1
.\autosetup.ps1 -install lazygit, neovim
```

### Find a command you used before
Select [`powershell`](docs/install.md#what-each-tool-needs) in the menu, then open PowerShell 7 without `-NoProfile`.
Type the start of a command, such as `git`, then use **Up** and **Down** to move through matches.

### Browse a project in LazyGit
Run `lazygit` in a Git repository. Press **h** or **l** to move between panels and **Home** or **End** to jump
to the first or last item.

### Open a file in Neovim
If you use `pwsh -NoProfile` or didn't install `powershell`, [set the theme and paths](docs/install.md#neovim) first.
Run `nvim README.md` from `D:\dotfiles` and let the plugins install on first launch.

### Share a setting with another PC
From `D:\dotfiles` in `pwsh -NoProfile`, edit `lazygit\config.yml` and review the change with
`git --no-pager diff HEAD -- lazygit\config.yml` before committing:

```ps1
git commit --only -m "chore(git): adjust lazygit settings" -- lazygit\config.yml
git --no-pager log --oneline --stat "@{u}..HEAD"
```

If all listed commits are safe to publish, run `git push`, then `git pull` on the same branch in `D:\dotfiles`
on the other PC and reopen LazyGit.

### Update tools and settings
[Check what will change](docs/update.md), then start `pwsh -NoProfile` **as Administrator**.
The update itself does not push your changes.

```ps1
Set-Location "D:\dotfiles" && git pull && git submodule update --init --recursive && .\autosetup.ps1 -update
```

- Setup updates only installed packages, with [some exceptions](docs/update.md#programs).
- Newer [Copilot and Windows Terminal settings](docs/update.md#copied-settings) are copied back into the clone.
- The repository's [Git settings](docs/update.md#git-settings) replace yours, even if you skipped `git`.
- For new tools or settings links, [run the installer again](#install-with-the-menu).

### Ask Copilot to draw a flowchart
Install [`AI`](docs/install.md#what-each-tool-needs), run `copilot.exe` in `D:\dotfiles` and sign in if prompted.
At the Copilot prompt, type `/skills` to list your skills or try `diagram`:

```text
/diagram Show how autosetup.ps1 chooses which tools to install as a flowchart.
```

## More

These links open user guides in this repository, including one for Visual Studio, which you install separately.

- [Before you install](docs/install.md): check tool requirements and back up settings.
- [cptower](cptower/README.md#run): run the service for Copilot sessions and choose a GitHub account.
- [Git commit checks](git/commitlint.md#commit-format): see the commit message format and find the rules it must pass.
- [Neovim](docs/install.md#markdown-preview): preview a saved Markdown file with mdview.
- [PowerShell predictor](powershell/PSDirectoryPredictor/README.md): get folder and command suggestions from history.
- [Updates](docs/update.md): see which programs and settings change and what gets pushed.
- [Vim](vim/README.md): look up commands for tabs, marks and repeated edits.
- [Visual Studio](mappings.md#visual-studio-ide): find shortcuts for definitions and references.
- [VS Code](mappings.md#visual-studio-code): look up shortcuts for file navigation and editing with multiple cursors.
