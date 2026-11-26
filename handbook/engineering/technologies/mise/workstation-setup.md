# mise workstation setup guide

## Disclaimer

This document assumes you use macOS and Zsh.

This information is contemporary as of 2026-11-25.

## 1. Install mise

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

## 2. Activate mise for interactive shells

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

## 3. Activate mise for non-interactive shells

mise can enable processes spawned by GUI-launched apps, like VS Code's tasks and debug sessions, which inherit the login shell's environment and have a working directory with `mise.toml`, to resolve mise-managed tools.

1. Add this line to `~/.zprofile`:

   ```sh
   eval "$(mise activate zsh --shims)"
   ```

## Sources

- [mise docs | Installing mise](https://mise.jdx.dev/installing-mise.html)
- [mise docs | Activate mise in your shell | Zsh](https://mise.jdx.dev/shell-setup.html#zsh)
- [mise docs | Activate mise in your shell | Completions](https://mise.jdx.dev/shell-setup.html#autocompletion)
- [mise docs | Shims | Add shims to PATH](https://mise.jdx.dev/dev-tools/shims.html#how-to-add-mise-shims-to-path)
