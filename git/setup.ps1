$npm_pkgs = @(
    "@commitlint/cli",
    "@commitlint/config-conventional"
)

$scoop_pkgs = @(
    "delta"
)

$files = @{
    "catppuccin.gitconfig" = "~\.config\git\catppuccin.gitconfig";
    "commitlint.config.js" = "~\.config\git\commitlint.config.js";
    "hooks/commit-msg" = "~\.config\git\hooks\commit-msg";
    "hooks/post-checkout" = "~\.config\git\hooks\post-checkout"
}

$files_deploy = @{
    ".gitconfig" = "~\.gitconfig"
}
