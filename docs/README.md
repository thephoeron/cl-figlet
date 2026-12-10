# cl-figlet API

Every exported symbol of the `cl-figlet` package, with an example run
against the library. The examples' results were produced by
`tools/doc-examples.lisp`, which runs them and writes what they print and
return into these pages; run it again after changing the library:

```sh
WRITE_DOCS=1 sbcl --non-interactive --load tools/doc-examples.lisp
```

A string result that spans lines is shown as it prints, in a separate block,
after `=> the string:`.

| Page | Contents |
|---|---|
| [Rendering](rendering.md) | `render`, `render-lines`, `print-banner`, and how their keywords map to FIGlet's options |
| [Layout](layout.md) | Horizontal layouts and smushing rules, `-m` values, direction, justification, paragraph and Deutsch modes, vertical layout |
| [Fonts](fonts.md) | `font`, `load-font`, `find-font`, `list-fonts`, `clear-font-cache`, `*font-directories*`, `font-search-directories`, `*default-font*`, and the font readers |
| [Control files](control-files.md) | `control-file`, `load-control-file`, `list-control-files`, and how control files are applied |
| [Conditions](conditions.md) | `figlet-error` and its subtypes |
| [Compatibility](compatibility.md) | Where cl-figlet follows FIGlet 2.2.5 exactly, and where it doesn't |
| [Showcase](showcase.md) | Every bundled font, rendering its own name |

## Index

| Symbol | Kind | Page |
|---|---|---|
| `*default-font*` | variable | [Fonts](fonts.md#default-font) |
| `*font-directories*` | variable | [Fonts](fonts.md#font-directories) |
| `font-search-directories` | function | [Fonts](fonts.md#font-search-directories) |
| `clear-font-cache` | function | [Fonts](fonts.md#clear-font-cache) |
| `control-file` | structure class | [Control files](control-files.md#control-file-control-file-p-control-file-name) |
| `control-file-name` | function | [Control files](control-files.md#control-file-control-file-p-control-file-name) |
| `control-file-not-found` | condition | [Conditions](conditions.md#control-file-not-found-control-file-not-found-name) |
| `control-file-not-found-name` | function | [Conditions](conditions.md#control-file-not-found-control-file-not-found-name) |
| `control-file-p` | function | [Control files](control-files.md#control-file-control-file-p-control-file-name) |
| `figlet-error` | condition | [Conditions](conditions.md#figlet-error) |
| `find-font` | function | [Fonts](fonts.md#find-font) |
| `font` | structure class | [Fonts](fonts.md#font-fontp) |
| `font-baseline` | function | [Fonts](fonts.md#font-readers) |
| `font-codes` | function | [Fonts](fonts.md#font-codes) |
| `font-comment` | function | [Fonts](fonts.md#font-comment) |
| `font-format-error` | condition | [Conditions](conditions.md#font-format-error-font-format-error-source) |
| `font-format-error-source` | function | [Conditions](conditions.md#font-format-error-font-format-error-source) |
| `font-full-layout` | function | [Fonts](fonts.md#font-readers) |
| `font-glyph` | function | [Fonts](fonts.md#font-glyph) |
| `font-hardblank` | function | [Fonts](fonts.md#font-readers) |
| `font-height` | function | [Fonts](fonts.md#font-readers) |
| `font-max-length` | function | [Fonts](fonts.md#font-readers) |
| `font-name` | function | [Fonts](fonts.md#font-readers) |
| `font-not-found` | condition | [Conditions](conditions.md#font-not-found-font-not-found-name) |
| `font-not-found-name` | function | [Conditions](conditions.md#font-not-found-font-not-found-name) |
| `font-old-layout` | function | [Fonts](fonts.md#font-readers) |
| `font-print-direction` | function | [Fonts](fonts.md#font-readers) |
| `font-source` | function | [Fonts](fonts.md#font-readers) |
| `font-toilet-p` | function | [Fonts](fonts.md#font-readers) |
| `fontp` | function | [Fonts](fonts.md#font-fontp) |
| `list-control-files` | function | [Control files](control-files.md#list-control-files) |
| `list-fonts` | function | [Fonts](fonts.md#list-fonts) |
| `load-control-file` | function | [Control files](control-files.md#load-control-file) |
| `load-font` | function | [Fonts](fonts.md#load-font) |
| `print-banner` | function | [Rendering](rendering.md#print-banner) |
| `render` | function | [Rendering](rendering.md#render) |
| `render-lines` | function | [Rendering](rendering.md#render-lines) |
