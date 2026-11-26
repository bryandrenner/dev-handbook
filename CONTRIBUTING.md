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

## Uncommon tasks

### Format files

This is uncommon because files get formatted on pre-commit hook, and your editor can be configured to autoformat on save.

```
mise run format
```
