# Ideas for what to include in this repository

These are brainstorm ideas, not commitments.

This repository came about because I've been copy-pasting standards documents (reference/instructions for humans and LLM agents) between repositories. These slowly drift as each repository's copies receive separate improvements.

It would be nice if I could maintain them in this repository, link to them from other repositories, or copy them in and autoupdate them.

## Unsorted ideas

- what "development" means vs. "engineering"
- boilerplate configurations and alternatives for various tools
- a breakdown of types of users/consumers to consider when developing a feature
- LLM agent configurations
- setup steps for various tools or scenarios
  - setting up Python
  - setting up TypeScript
- cheatsheets for various tools or scenarios
- software project phases (local dev only, internal dev environment, gated demo, public demo, public prod, etc.)
- standard commands (prep, catchup, test, verify, check, format, etc.)
- standard test/check categories

## Organization

> [!NOTE] Adopted: the structure in [folder-structure.md](folder-structure.md) supersedes this section. The rules are in [CONTRIBUTING.md](../../CONTRIBUTING.md).

One way to potentially organize this is by tool and by scenario. An example directory structure:

- tool
  - claude
  - git
  - node
  - npm
  - react
  - typescript
  - vite
  - vitest
  - vs-code
- scenario
  - writing-epics
  - writing-stories
