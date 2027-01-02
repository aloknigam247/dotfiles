# Updating dotfiles

Use the [update commands](../README.md#update) to get the latest files and the matching submodule versions.
Run `.\autosetup.ps1 -update` only after both Git commands succeed.

## Programs

The update checks every setup folder, not just the ones you picked. Have npm, pip and WinGet available for a full
update. If one of them fails to list its installed packages, setup skips updates for those packages.

Setup can install Scoop and fonts if they are missing.

## Copied settings

For Copilot and Windows Terminal, setup compares the last modified time of each existing `settings.json` with its
copy in the repository. The newer file replaces the older one without a new backup.

If a settings file is missing on your PC, [run the installer again](../README.md#install-with-the-menu) to create it.

## Git settings

[Check your Git settings and backup](install.md#git-settings) first. The update does not install missing tools
or link the hooks those settings use.

## Automatic updates

The PowerShell profile pulls the latest files before checking for changes. Its push includes settings copied back
from your PC. You still need the manual update for installed programs.
