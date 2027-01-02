# Updating dotfiles

[The update](../README.md#update-tools-and-settings) stops before setup if `git pull` fails.
If edits in the clone block the pull, run `git status`, then commit or stash the edits before retrying.

## Programs

The update checks every setup folder, not just the ones you picked. Have npm, pip and WinGet available for a full
update. If one of them fails to list its installed packages, setup skips updates for those packages.

Setup can install Scoop and fonts if they are missing.

## Copied settings

**Before pulling**, back up any edits to the `settings.json` files used by [Copilot](../AI/setup.ps1) and
[Windows Terminal](../windows_terminal/setup.ps1). Git cannot stash changes outside the clone.

Setup compares the last modified times of each pair of files and replaces the older one without a new backup.
If a pull rewrites a file in the clone, the time of the pull can make that copy look newer than your edits.

If a settings file is missing on your PC, [run the installer again](../README.md#install-with-the-menu) to create it.

## Git settings

[Check your Git settings and backup](install.md#git-settings) first. The update does not install missing tools
or link the hooks those settings use.

## Automatic updates

The PowerShell profile tries to pull the latest files. Even if the pull fails, it tries to commit and push any
changes Git reports, including settings copied back from your PC. You still need the manual update for programs.

Opening another tab with a clean working tree does not retry a failed push. Run `git status` in `D:\dotfiles`.
If your branch is ahead, review the unpushed commits before retrying `git push`.
