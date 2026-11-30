# rumdl repository setup guide

## Disclaimer

This document assumes you use VS Code.

This information is contemporary as of 2026-11-30.

## 2. Set up the VS Code extensions

1. Add these VS Code extensions to the recommendations:

   - [rumdl - Markdown Linter (`rvben.rumdl`)](https://marketplace.visualstudio.com/items?itemName=rvben.rumdl)
   - [Tombi (`tombi-toml.tombi`)](https://marketplace.visualstudio.com/items?itemName=tombi-toml.tombi)

   In `.vscode/extensions.json`:

   ```json
   {
     "recommendations": ["rvben.rumdl", "tombi-toml.tombi"]
   }
   ```

   > [!TIP] Install these in a dedicated VS Code profile to avoid bloating the default profile.

1. Configure the Tombi VSCode extension.

   In `.vscode/settings.json`:

   ```json
   {
     "[toml]": {
       "editor.defaultFormatter": "tombi-toml.tombi"
     }
   }
   ```

## 3. Add a rumdl configuration file

1. Create `.rumdl.toml` at the root of the repository:

   ```toml
   [global]
   flavor = "standard"
   cache = false

   # These rules deliberately leave out formatting opinions, which are enforced by
   # Prettier in this repository.
   enable = [
     # Rules that catch invalid syntax
     "no-reversed-links",  # MD011
     "no-missing-space-atx",  # MD018
     "no-missing-space-closed-atx",  # MD020
     "no-space-in-emphasis",  # MD037
     "no-empty-links",  # MD042
     "reference-links-images",  # MD052
     "table-column-count",  # MD056
     "footnote-validation",  # MD066
     "nested-code-fence",  # MD070
     "orphaned-table-rows",  # MD075
     "no-unclosed-comments",  # MD086
     "no-markdown-in-html",  # MD091
     "merge-conflict",  # MD092
     "invalid-encoding",  # MD094

     # Rules that catch structural, link, and accessibility problems
     "heading-increment",  # MD001
     "single-title",  # MD025
     "no-trailing-punctuation",  # MD026
     "fenced-code-language",  # MD040
     "no-bare-urls",  # MD034
     "link-fragments",  # MD051
     "link-image-reference-definitions",  # MD053
     "existing-relative-links",  # MD057
     "descriptive-link-text",  # MD059
     "link-destination-whitespace",  # MD062
     "no-alt-text",  # MD045
     "heading-anchor-collision",  # MD080
     "mojibake",  # MD083
     "invisible-characters",  # MD084
     "link-confusables",  # MD095
     "unused-disable-comment",  # MD087
   ]
   ```

## 4. Configure Git for rumdl

1. In `.gitignore`:

   ```text
   .rumdl_cache/
   ```
