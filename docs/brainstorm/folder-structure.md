# Plan: a link-stable folder structure for the org handbook

## Context

This repo is becoming the org's Confluence/Notion: standards, principles, processes, conventions, how-tos, recipes, checklists, proposals, and boilerplate that apply across repositories and products. Other repos will link here, and GitHub has no redirects for moved files, so every later move breaks someone's link. The goal is to fix the namespace now, while there is only one real doc (`docs/engineering/how-tos/set-up-mise.md`) and nothing links in yet.

Decisions made with the user:

- **Topic-first, not type-first.** Folders are subjects. There are no folders for doc types like `how-tos/`, `cheatsheets/`, or `conventions/`, and doc type isn't recorded in frontmatter either.
- **`development/`** stays as the cross-functional space, using the Scrum sense of "Development Team" (product, design, QA, engineering). Its README states that definition explicitly.
- **`handbook/` is the content root.** `docs/` goes back to its standard per-repo meaning (this repo's contributor notes, `debt.md`, brainstorms).
- **Proposals live per space** (`handbook/<space>/proposals/`).
- **Engineering subjects go in `engineering/general-topics/` or `engineering/technologies/`**, never directly in `engineering/`, so that folder stays small.
- **Boilerplate lives next to its docs** (a `boilerplate/` subfolder inside a topic or technology folder).
- **Recipes go in a `recipes/` subfolder inside a topic or technology folder, starting with the first recipe**, so a recipe never moves.

On "is this typical": yes. `org` / `product` / `engineering` matches Confluence's one-space-per-department pattern, Notion's "Company Home → team wikis" templates, and the GitLab handbook's top level. A shared product+engineering space is less universal, but GitLab ("Product Development Flow") and R&D orgs have one.

## Target structure

```text
handbook/                          # content root: everything other repos link to
  README.md                        # handbook home: what each space is for, how to link here
  org/                             # company-wide: values, glossary/ubiquitous language, communication norms
  product/                         # non-technical product mgmt: discovery, specs/PRDs, personas, metrics
  development/                     # cross-functional: SDLC, project phases, definition of done,
                                   #   epics/stories, consumer types, release lifecycle
  engineering/
    README.md                      # explains the general-topics vs. technologies rule
    principles/                    # engineering-wide principles (Rule of Three, fail fast…)
    proposals/                     # RFC/ADR-style records, numbered, append-only
      README.md
      template.md
    general-topics/
      README.md                    # index of topics
      <topic>/                     # tech-agnostic subjects, e.g. repositories/, monorepos/,
        README.md                  #   oci-containers/, cloud-computing/, testing/, architecture/ …
        principles.md
        <subject>-checklist.md
        recipes/
        boilerplate/
    technologies/
      README.md                    # index of technologies
      <name>/                      # named tools, products, languages, e.g. mise/, git/, docker/, aws/
        README.md
        recipes/
        boilerplate/
      mise/
        README.md
        workstation-setup.md
        repository-setup.md
        dev-tasks.md
docs/                              # THIS repo's own docs
  brainstorm/                      # unstable drafts; "don't link here"
  engineering/debt.md
CONTRIBUTING.md                    # how to add/move handbook docs (rules below)
```

`engineering/` itself stays small: a README, `principles/`, `proposals/`, `general-topics/`, and `technologies/`. New subjects never go directly at this level.

The other spaces (`org/`, `product/`, `development/`) use the same shape: a `README.md`, optional `principles/` and `proposals/`, and a `general-topics/` folder for their subjects (e.g. `development/general-topics/work-items/`). That way one rule covers every space, and a space can add a sibling axis like `technologies/` later without moving anything. Only `engineering/proposals/`, `engineering/general-topics/`, and `engineering/technologies/` are created now. Topic folders are created when their first doc arrives.

## General topics vs. technologies

This split is the brainstorm's "scenario" and "tool" axes. Paths below are relative to `handbook/engineering/`.

- **`technologies/<name>/`** is for a _named_ tool, product, service, or language: `mise`, `git`, `vs-code`, `docker`, `podman`, `aws`, `typescript`, `vitest`. If it has a vendor or a project homepage, it's a technology.
- **`general-topics/<topic>/`** is for a tech-agnostic subject: a concept, discipline, or open standard with several implementations. Examples: `repositories`, `monorepos`, `oci-containers`, `cloud-computing`, `testing`, `architecture`, `source-control`, `code-review`, `local-development`, `ci-cd`, `observability`, `security`, `documentation`, `ai-assisted-development`.
  - `general-topics/oci-containers/` holds container principles and an image checklist that apply to any runtime. `technologies/docker/` holds Docker specifics and links up to `general-topics/oci-containers/`.
- **Topics are flat siblings, never nested.** `general-topics/monorepos/` sits next to `general-topics/repositories/`, not inside it, because nesting is a classification decision that can change later. A topic's README links to its related topics.
- **Name a topic with the most common industry term**, plural where it's natural, in kebab-case. When a doc could fit two topics, put it in the narrower one and link to it from the broader one.
- **What goes in a topic or technology folder:** anything about that subject, such as principles, practices, conventions, standards, checklists, how-tos, cheatsheets, and doc templates. Name files by subject (`principles.md`, `image-checklist.md`, `workstation-setup.md`). There are two reserved subfolders:
  - `recipes/<goal>.md`: narrow, snippet-style "how do I do X" docs. It exists from a folder's first recipe. A multi-tech scenario recipe goes in the recipes folder of the topic for the goal it serves (e.g. `general-topics/testing/recipes/debug-a-single-test-in-vs-code.md`), and each technology's README links to it.
  - `boilerplate/`: files meant to be copied, keeping their real names (`technologies/prettier/boilerplate/prettier.config.ts`, `general-topics/repositories/boilerplate/CONTRIBUTING.md`).
- **Standards vs. conventions** are expressed in the doc itself, using RFC 2119 keywords (MUST / SHOULD / MAY). Promoting a convention to a standard means editing its wording, not moving the file.
- **Proposals** (`proposals/NNNN-slug.md`) carry a status line in the body: proposed, accepted, rejected, or superseded. An accepted proposal gets distilled into the topic docs and links to them. A proposal that spans spaces lives in the space whose docs it changes most.

## Stability rules (go in CONTRIBUTING.md)

1. **Every topic and technology is a folder with a `README.md`.** People link to the folder, so splitting a doc later doesn't break their links. (GitHub redirects `blob/` URLs for folders to `tree/`.)
2. **Name files by subject, not by position or date.** No ordering prefixes, and don't repeat the folder name (`technologies/mise/workstation-setup.md`). Use kebab-case. Include a doc-type word only when it's part of what the doc is (`image-checklist.md`). The only exception is `proposals/NNNN-slug.md`.
3. **Keep it shallow.** At most `space/{general-topics,technologies}/name/doc.md`, plus the reserved `recipes/` and `boilerplate/`. Nothing new goes directly in a space folder except `principles/` and `proposals/`. If a recipe grows into a full how-to, it stays where it is.
4. **Moving a file means leaving a tombstone.** A stub stays at the old path with "Moved to [new](https://example.com)". When a doc is split, the old path becomes an index.
5. **Consumers link to `main`**, at a file or folder, and avoid deep heading anchors where they can.
6. **Boilerplate paths are part of the public contract.** Never rename a boilerplate file without a tombstone.
7. **`docs/brainstorm/` is unstable.** Drafts graduate into `handbook/` once they settle.

## Changeset steps

0. Precondition: the user commits or stashes their current WIP (`.gitattributes`, `.gitignore`, `set-up-mise.md`, `mise.toml`) so the restructure is its own commit. Use `git mv` for the mise doc so history follows the move.
1. Load the `drenner-toolkit:markdown` skill before writing any `.md`.
2. Split `docs/engineering/how-tos/set-up-mise.md` into `handbook/engineering/technologies/mise/`:
   - `README.md`: purpose, the Disclaimers section, links to the three docs.
   - `workstation-setup.md`: the current "Workstation setup" section.
   - `repository-setup.md`: the current "Repository setup" section.
   - `dev-tasks.md`: the current "Post-clone setup" section, under "After cloning". Add no empty sections; the missing ones go in debt.
   - Each file keeps its own "last vetted" line. No tombstone is needed because nothing links in yet.
3. Create the space READMEs (`handbook/README.md`, `org/`, `product/`, `development/`, `engineering/`), each with a purpose statement and its starter topic list.
   - `development/README.md` defines "development" in the Development Team sense.
   - `engineering/README.md` explains the general-topics vs. technologies rule.
   - `engineering/general-topics/README.md` and `engineering/technologies/README.md` are indexes. `general-topics` lists the starter topic names as planned; `technologies` lists `mise`.
4. Create `handbook/engineering/proposals/README.md` (lifecycle, numbering, the cross-space rule, index) and `template.md`.
5. Add `docs/brainstorm/README.md` marking the folder as unstable.
6. Create `CONTRIBUTING.md` with the general-topics vs. technologies rules and the stability rules, and link it from `README.md`. Point the root `README.md` "Features" list at `handbook/`.
7. Update `docs/brainstorm/ideas-brainstorm.md` § Organization with a pointer to the adopted structure.
8. Create `docs/engineering/debt.md` with these entries:
   - `dev-tasks.md` still needs after-switching-commits, nuke, and hygiene sections.
   - Add a link checker (e.g. lychee) to pre-commit/CI.
   - Boilerplate sync tooling will need to glob `handbook/**/boilerplate/**`. Revisit shareable-config packages for tools that support `extends`.
   - If a docs site comes later, set its source dir to `handbook/`, use a redirect plugin, and decide whether `boilerplate/` files publish as downloads.

Where future content will likely go (no moves now):

- `local-dev-commands.md` → `engineering/general-topics/local-development/`
- `contributor-docs-instructions.md` → `engineering/general-topics/documentation/`
- `project-specs-instructions.md` → `engineering/general-topics/documentation/` as a template
- consumer types and project phases → `development/general-topics/`
- epics/stories → `development/general-topics/work-items/`
- test categories → `engineering/general-topics/testing/`
- this repo's `.editorconfig` and `prettier.config.ts` → `engineering/technologies/editorconfig/boilerplate/` and `engineering/technologies/prettier/boilerplate/`

## Verification

- `git status` shows the mise doc as a rename on at least one split file, and `docs/engineering/how-tos/` is gone.
- `npx prettier --check .` passes, and so does the pre-commit hook.
- Every relative link in the new and edited `.md` files resolves to an existing path (`grep -o '](\.[^)]*)'` and check each one).
- The four mise files together cover every section of the original. Diff the original against their concatenation.

## Suggested commit

`docs: establish link-stable handbook structure and split mise guide`
