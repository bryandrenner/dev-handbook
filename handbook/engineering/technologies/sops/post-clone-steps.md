# SOPS-age post-clone steps

## Disclaimer

This document assumes you use macOS and Zsh.

This information is contemporary as of 2026-10-25.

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

### 1. Create an age identity and keychain for the repository

```sh
AGE_IDENTITY=$(age-keygen | grep '^AGE-SECRET-KEY-')
RECIPIENT=$(printf '%s' "$AGE_IDENTITY" | age-keygen -y)
KEYCHAIN=self-hosting-experiment.$RECIPIENT.keychain-db
security create-keychain $KEYCHAIN
security add-generic-password -a "$USER" -s sops-age-identity -T /usr/bin/security -w "$AGE_IDENTITY" $KEYCHAIN

# Optional: Copy the identity to paste it into a password manager:

# printf '%s' "$AGE_IDENTITY" | pbcopy

unset AGE_IDENTITY

# Optional: Set the keychain to lock on sleep and relock after 10 minutes. (The
# default is lock on sleep and relock after 5 minutes.):

# security set-keychain-settings -lut 600 $KEYCHAIN
```

### Step 2: Configure Sops to associate that identity with the repository

In `~/.sops.yaml`:

```yaml
creation_rules:
  - path_regex: path/to/your-repo/.*
    age: age16kafw8kg9wlpltdp3yzmlvux6p7q69j88ehsdsj6enjucamg3gaszfsgfp
```

Alternatively, if the repository uses SOPS with age to encrypt checked-in files, then this configuration likely belongs in the repository's `.sops.yaml`.
