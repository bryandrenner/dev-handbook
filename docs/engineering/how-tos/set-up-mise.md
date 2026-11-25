# How to set up mise

Recommended set-up steps and configuration for [mise](https://mise.jdx.dev)

## Disclaimers

This document assumes you're using macOS, Zsh, Visual Studio Code, and Claude Code.

For your convenience, this document includes instructions that **will go stale over time** and should be periodically vetted against the official instructions and emerging practices. These instructions were last vetted against official documentation on 2026-11-25.

## Workstation setup

### 1. Install mise

1. Install mise:

   ```sh
   curl -fsSL https://mise.run | sh
   ```

1. Enable mise self-update:

   ```sh
   mise settings self_update.auto=true
   ```

1. Confirm your mise install:

   ```sh
   mise doctor
   ```

Source: mise documentation, [Installing mise](https://mise.jdx.dev/installing-mise.html)

### 2. Activate mise for interactive shells

mise can ensure that a Terminal session automatically uses the tools and environment variables specified by the current directory's config (`mise.toml`). mise can also auto-install tools on first use.

1. Set up activation:

   ```sh
   zshrc="${ZDOTDIR:-$HOME}/.zshrc"
   activation='eval "$(mise activate zsh)"'
   mkdir -p "$(dirname "$zshrc")"
   grep -qxF "$activation" "$zshrc" 2>/dev/null || printf '%s\n' "$activation" >> "$zshrc"
   ```

1. Install completions:

   > [!CAUTION] If you installed mise via Homebrew, then it already installed completions, and you can skip this step.

   ```sh
   mise completion zsh --install
   ```

Source: mise documentation, [Activate mise in your shell | Zsh](https://mise.jdx.dev/shell-setup.html#zsh) and [Activate mise in your shell | Completions](https://mise.jdx.dev/shell-setup.html#autocompletion)

### 3. Activate mise for non-interactive shells

mise can enable processes spawned by GUI-launched apps, like VS Code's tasks and debug sessions, which inherit the login shell's environment and have a working directory with `mise.toml`, to resolve mise-managed tools.

1. Add this line to `~/.zprofile`:

   ```sh
   eval "$(mise activate zsh --shims)"
   ```

Source: mise documentation, [Shims | Add shims to PATH](https://mise.jdx.dev/dev-tools/shims.html#how-to-add-mise-shims-to-path)

## Repository setup

### 1. Enable VS Code tasks and debug sessions to inherit the login shell profile (and therefore the mise shims)

1. In `.vscode/settings.json`:

   ```json
   {
     "terminal.integrated.automationProfile.osx": {
       "path": "/bin/zsh",
       "args": ["--login"]
     }
   }
   ```

Source: mise documentation, [Editors and IDEs | VS Code | Task and debug terminals](https://mise.jdx.dev/ide-integration.html#vscode-automation-profile-for-macos)

### 2. Set up the VS Code extensions

1. Add these VS Code extensions to the recommendations:

   - [Mise VSCode (`hverlin.mise-vscode`)](https://marketplace.visualstudio.com/items?itemName=hverlin.mise-vscode)
   - [Tombi (`tombi-toml.tombi`)](https://marketplace.visualstudio.com/items?itemName=tombi-toml.tombi)

   In `.vscode/extensions.json`:

   ```json
   {
     "recommendations": ["hverlin.mise-vscode", "tombi-toml.tombi"]
   }
   ```

   > [!TIP] Install these in a later step, once you have a dedicated VS Code profile.

1. Configure the Mise VSCode extension.

   In `.vscode/settings.json`:

   ```json
   {
     "mise.configureExtensionsAutomatically": true,
     "mise.configureExtensionsIncludeGlobalTools": false,
     "mise.configureExtensionsUseSymLinks": true,
     "mise.mcpServers": ["mise"]
   }
   ```

   `mise.configureExtensionsAutomatically` allows the extension to configure extensions corresponding with mise-managed tools to use the mise-managed versions.

   `mise.configureExtensionsIncludeGlobalTools` as `false` forces the extension to only consider tools from the local project configuration.

   `mise.configureExtensionsUseSymLinks` has the extension create Git-ignored symlinks to make the configuration portable between contributors, whose tools may be installed at different paths.

Sources:

- mise documentation, [Editors and IDEs | VS Code](https://mise.jdx.dev/ide-integration.html#vscode)
- the mise VS Code extension documentation, [Setting up the extension](https://hverlin.github.io/mise-vscode/tutorials/settinguptheextension)

### 3. Add a mise configuration file

1. Create `mise.toml` at the root of the repository:

   ```toml
   min_version = "2026.11.14"

   [settings]
   lockfile = true
   ```

   Replace the `min_version` with the desired minimum version.

### 4. Configure Git for mise

1. In `.gitignore`:

   ```text
   .vscode/mise-tools/
   mise.*.local.lock
   mise.*.local.toml
   mise.local.lock
   mise.local.toml
   ```

1. In `.gitattributes`:

   ```text
   mise.*.lock         linguist-generated=true
   mise.lock           linguist-generated=true
   ```

## Post-clone setup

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

   Source: the mise VS Code extension documentation, [AI agents (MCP)](https://hverlin.github.io/mise-vscode/reference/ai-agents)
