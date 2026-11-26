# Contributing

## Workstation prerequisites

Set up mise per the [mise workstation setup guide](handbook/engineering/technologies/mise/workstation-setup.md).

## Post-clone setup

Follow the [mise post-clone steps](handbook/engineering/technologies/mise/post-clone-steps.md).

## Common tasks

### After switching

After moving `HEAD` to a commit with different dependencies:

```sh
mise install
```

This is common when switching branches, pulling to the current branch, freshly cloning, or nuking.

### Run all checks and tests

```sh
mise verify
```

## Uncommon tasks

### Check Markdown

To check Markdown files for syntax errors and broken links between repo files:

```sh
mise check-md
```

Instead of running this directly, rely on it running as a part of `mise verify`.

### Check TOML

To check TOML files for syntax errors and schema violations:

```sh
mise check-toml
```

Instead of running this directly, rely on it running as a part of `mise verify`.

### Check TypeScript

To check TypeScript files:

```sh
mise check-ts
```

Instead of running this directly, rely on it running as a part of `mise verify`.

### Format files

To format all auto-formattable files:

```sh
mise format
```

Instead of running this directly, configure your editor to format on save, and rely on the pre-commit hook to format files you've changed.
