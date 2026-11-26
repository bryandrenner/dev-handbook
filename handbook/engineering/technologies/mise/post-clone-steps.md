# mise post-clone steps

## Disclaimer

This document assumes you use VS Code.

This information is contemporary as of 2026-11-25.

## The steps

1. (Optional) Create a dedicated VS Code profile for the repository.

   This is recommended to keep extensions and configuration needed for this repository contained to this repository.

1. Make sure the recommended mise-related extensions are installed.

1. Enable the mise MCP server.

   In your VS Code profile's `settings.json`:

   ```json
   {
     "mise.mcpServers": ["mise"]
   }
   ```

1. Trust the repository's config file.

   Run from the repository root:

   ```sh
   mise trust
   ```

## Sources

- [mise VS Code extension docs | AI agents (MCP)](https://hverlin.github.io/mise-vscode/reference/ai-agents)
