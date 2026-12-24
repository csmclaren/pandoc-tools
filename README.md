# Pandoc Tools

This project is a stylesheet, [Lua](https://www.lua.org) filters, and templates, supporting an opinionated, [Pandoc](https://pandoc.org)-based documentation pipeline. It is intended for use as a build tool dependency in projects with more extensive or structured documentation requirements.

## Filters

To use a filter, specify its path using Pandoc's `--lua-filter` option.

### Filters for all formats

- `replace.lua`

  Replaces placeholders with values from the metadata, which can be specified in the document or using Pandoc's `--metadata` option. For example, `{{version}}` is replaced with the value of `version`. This applies to normal text, and to the addresses and titles of images and links.

  Options (`filter_replace`):

  - `code`: Specify `true` to replace placeholders in inline code as well.
  - `codeblocks`: Specify a list of languages to replace placeholders in their code blocks as well.

- `toc.lua`

  Replaces the placeholder `{{TOC}}` with a table of contents. The placeholder must be in a paragraph of its own. The table of contents includes all headers except those of level 1, which is meant for the title of the document.

  Options (`filter_toc`):

  - `exclude_pattern`: Specify a [Lua pattern](https://www.lua.org/manual/5.4/manual.html#6.4.1) to exclude each header with a matching identifier, together with all headers below it.

Options are specified in the metadata of the document, under the name of the filter with the prefix `filter_`. For example:

```yaml
---
filter_replace:
  code: true
  codeblocks: [toml]
filter_toc:
  exclude_pattern: "table%-of%-contents"
---
```

In this example, placeholders are also replaced in inline code and in TOML code blocks. The header "Table of contents" is excluded from the table of contents, because its identifier is `table-of-contents`. In a Lua pattern, a hyphen is written as `%-`.

### Filters for Texinfo

These filters prepare a document for conversion to [Texinfo](https://www.gnu.org/software/texinfo/), the format from which Info manuals are built. They take no options.

- `convert-kbd.lua`

  Converts keys from HTML to Texinfo. For example, `<kbd>C-x</kbd>` is converted to `@kbd{C-x}`.

- `prepare-info.lua`

  Removes the placeholder `{{TOC}}` and the header before it, because an Info manual has menus instead of a table of contents. Replaces each link to a file with the text of the link, because the file is not part of the Info manual.

- `raise-headers.lua`

  Raises headers by one level: level 2 becomes level 1, level 3 becomes level 2, and so on. This is because the chapters of a Texinfo document are on level 1. The original headers of level 1 are removed, because Texinfo takes the title from the metadata. Levels 5 and 6 both become level 4, because Texinfo has only four levels.

## Author and copyright

This project was written and copyrighted in 2025-2026 by Chris McLaren ([@csmclaren](https://github.com/csmclaren)).

## License

Unless otherwise noted, all files in this project are licensed under the [MIT License](https://choosealicense.com/licenses/mit/). See the [LICENSE](/LICENSE.txt) file for details.
