# SOPS-age post-clone steps

## Disclaimer

This document assumes you use macOS and Zsh.

This information is contemporary as of 2026-10-25.

## Steps

See also: [The rationale for this approach](workstation-setup.md#rationale)

### 1. Create an age identity and keychain for the repository

Follow these steps in order in the same shell session.

1. Define `KEYCHAIN_FILENAME_PREFIX`. This is a codename that describes the key's purpose so you can identify it later (e.g. the repository's name).

   ```sh
   KEYCHAIN_FILENAME_PREFIX=your-repository-name-or-custom-value
   ```

1. Come up with an unlock password for the keychain.

   You're going to type this frequently. Make it PIN-like.

1. Create the identity and keychain.

   ```sh
   AGE_IDENTITY=$(age-keygen | grep '^AGE-SECRET-KEY-')
   RECIPIENT=$(printf '%s' "$AGE_IDENTITY" | age-keygen -y)
   KEYCHAIN=$KEYCHAIN_FILENAME_PREFIX.$RECIPIENT.keychain-db
   security create-keychain $KEYCHAIN
   security add-generic-password -a "$USER" -s sops-age-identity -T /usr/bin/security -w "$AGE_IDENTITY" $KEYCHAIN
   ```

1. (Optional) Copy the identity and paste it into your password manager.

   ```sh
   printf '%s' "$AGE_IDENTITY" | pbcopy
   ```

1. Unset the local variable containing the age identity.

   ```sh
   unset AGE_IDENTITY
   ```

1. (Optional) Set the keychain to lock on sleep and relock after 10 minutes.

   The default is lock on sleep and relock after 5 minutes.

   ```sh
   security set-keychain-settings -lut 600 $KEYCHAIN
   ```

### Step 2: Configure SOPS to associate that identity with the repository

In `~/.sops.yaml`:

```yaml
creation_rules:
  - path_regex: path/to/your-repo/.*
    age: age16kafw8kg9wlpltdp3yzmlvux6p7q69j88ehsdsj6enjucamg3gaszfsgfp
```

Alternatively, if the repository uses SOPS with age to encrypt checked-in files, then this configuration likely belongs in the repository's `.sops.yaml`.
