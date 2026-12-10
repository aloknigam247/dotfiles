$files = @{
    "agents" = "~\.copilot\agents"
    "copilot-instructions.md" = "~\.copilot\copilot-instructions.md"
    "extensions" = "~\.copilot\extensions"
    "mcp-config.json" = "~\.copilot\mcp-config.json"
    "skills" = "~\.copilot\skills"
}

$files_copy = @{
    "settings.json" = "~\.copilot\settings.json"
}

$npm_pkgs = @(
    "@opencode/cli"
)

$pip_pkgs = @(
    "python-pptx"
    "pywin32"
)

$winget_pkgs = @(
    "GitHub.Copilot"
    "GitHub.CopilotApp"
)
