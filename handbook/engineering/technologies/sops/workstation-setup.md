# SOPS-age workstation setup guide

## Disclaimer

This document assumes you use macOS and Zsh.

This information is contemporary as of 2026-10-24.

## Rationale

[Skip to the setup steps.](#steps)

The problem: Store your age identity where:

- It is secured and encrypted at rest.
- It must be unlocked by a human _once_.
- It automatically relocks after a duration, or on logout or sleep.
- Once unlocked, Sops may retrieve it in new Terminal sessions and LLM agent automation _without additional human interaction_.

**The solution: Store your sops age identity in a dedicated, non-login keychain.**

## Benefits and risks

Benefits:

- Nothing secret is ever in plaintext on disk - the keychain file is ciphertext at rest.
- The keychain is automatically re-locked on logout (or restart).
- While unlocked, Sops can decrypt unattended.
- The keychain item's ACL trusts only `/usr/bin/security`, so the **keychain lock is the sole gate**.

Risks:

While the keychain is unlocked, any process running as you can read the item by invoking `security`. That is the accepted trade for unattended automation. This is a similar vulnerability to calling `aws login`, after which any process running as you can invoke AWS CLI commands.

## Steps

### Prerequisites

SOPS and age _will_ be installed, preferably later by a version manager (e.g. mise) and scoped to a repository.

### 1. Configure SOPS to edit secrets files using a hermetically sealed editor

Vim is strongly recommended and is SOPS's default editor on macOS.

For Vim add to `.zshrc`:

```sh
export SOPS_EDITOR='vim -n -u NONE -i NONE --cmd "set nobackup nowritebackup noundofile shell=/bin/false"'
```

Swap `vim` with `neovim` to invoke Neovim instead.

### 2. Configure SOPS to look up age identities in keychains

Add to `.zshrc`:

```sh
export SOPS_AGE_KEY_CMD='sh -c "security find-generic-password -a \"$USER\" -s sops-age-identity -w $HOME/Library/Keychains/*$SOPS_AGE_RECIPIENT.keychain-db"'
```

This command allows SOPS to resolve an age identity (private key) from a macOS keychain. It looks for a keychain with a name ending with the age recipient (public key). This allows keychains to be given a custom prefix, e.g. the repository name, for easy identification and sorting. It assumes one secret per keychain, allowing secrets to be unlocked one-at-a-time. It looks for keychains in the standard location.
