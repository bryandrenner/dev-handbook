# mise repository setup guide

## Disclaimer

This document assumes you use macOS, Zsh, and VS Code.

This information is contemporary as of 2026-11-25.

## 1. Enable VS Code tasks and debug sessions to inherit the login shell profile (and therefore the mise shims)

1. In `.vscode/settings.json`:

   ```json
   {
     "terminal.integrated.automationProfile.osx": {
       "path": "/bin/zsh",
       "args": ["--login"]
     }
   }
   ```

## 2. Set up the VS Code extensions

1. Add these VS Code extensions to the recommendations:

   - [Mise VSCode (`hverlin.mise-vscode`)](https://marketplace.visualstudio.com/items?itemName=hverlin.mise-vscode)
   - [Tombi (`tombi-toml.tombi`)](https://marketplace.visualstudio.com/items?itemName=tombi-toml.tombi)

   In `.vscode/extensions.json`:

   ```json
   {
     "recommendations": ["hverlin.mise-vscode", "tombi-toml.tombi"]
   }
   ```

   > [!TIP] Install these in a dedicated VS Code profile to avoid bloating the default profile.

1. Configure the Mise and Tombi VSCode extensions.

   In `.vscode/settings.json`:

   ```json
   {
     "mise.configureExtensionsAutomatically": true,
     "mise.configureExtensionsIncludeGlobalTools": false,
     "mise.configureExtensionsUseSymLinks": true,
     "mise.mcpServers": ["mise"],
     "[toml]": {
       "editor.defaultFormatter": "tombi-toml.tombi"
     }
   }
   ```

   `mise.configureExtensionsAutomatically` allows the extension to configure extensions corresponding with mise-managed tools to use the mise-managed versions.

   `mise.configureExtensionsIncludeGlobalTools` as `false` forces the extension to only consider tools from the local project configuration.

   `mise.configureExtensionsUseSymLinks` has the extension create Git-ignored symlinks to make the configuration portable between contributors, whose tools may be installed at different paths.

## 3. Add a mise configuration file

1. Create `mise.toml` at the root of the repository:

   ```toml
   min_version = "2026.11.14"

   [settings]
   lockfile = true
   ```

   Replace the `min_version` with the desired minimum version.

## 4. Configure Git for mise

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

## Sources

- [mise docs | Editors and IDEs | VS Code](https://mise.jdx.dev/ide-integration.html#vscode)
- [mise VS Code extension docs | Setting up the extension](https://hverlin.github.io/mise-vscode/tutorials/settinguptheextension)
