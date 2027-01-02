# Updating dotfiles

Use the [update commands](../README.md#update) to get the latest files and the matching submodule versions.
Run `.\autosetup.ps1 -update` only after both Git commands succeed.

## Programs

The update checks every setup folder, not just the ones you picked. Have npm, pip and WinGet available for a full
update. If one of them fails to list its installed packages, setup skips updates for those packages.

It updates only listed packages already installed on the PC. It can still install Scoop and fonts if they are missing.

## Copied settings

For Copilot and Windows Terminal, setup compares the last modified time of each existing `settings.json` with its
copy in the repository. The newer file replaces the older one without a new backup.
If the file on your PC is newer, the update copies it back into the repository.

`-update` skips new tools and settings links. To add them or create a missing copy of your app settings,
[run the installer again](../README.md#install-with-the-menu).

## Git settings

Even if you skipped `git`, the update can replace `~\.gitconfig` without installing missing tools or linking
the hooks. [Check your Git settings and backup](install.md#git-settings) first.

## Automatic updates

If you installed the `powershell` module, start a tab with `pwsh -NoProfile` to keep your edits local.
A normal PowerShell 7 tab in Windows Terminal pulls the latest files, then commits and pushes **all changes**
in the clone, including settings copied back from your PC. You still need the manual update for installed programs.
