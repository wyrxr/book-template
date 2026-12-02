# Saint Rosa's Cathedral Press — Book Template

A single-source publishing template powered by [Quarto](https://quarto.org/), Pandoc, LuaLaTeX, and two small Lua filters. Write chapters in plain Markdown (e.g., in iA Writer or Neovim) and compile them into a **6×9" print-ready PDF**, a clean **EPUB3**, and a searchable **HTML web edition** from one repository.

## Features

- **Pure Markdown drafting:** Zero raw LaTeX or HTML inside chapter files.
- **Print-ready 6×9" PDF:** LuaLaTeX layout using EB Garamond, custom running headers, half-title, title page, copyright/CIP block, optional dedication, two-column back-of-book index, and colophon/QR page.
- **Per-chapter citation styles & bibliographies:** Assign a different CSL stylesheet (APA, MLA, Chicago footnotes, IEEE, etc.) and section heading to each chapter—or omit them to use one project-wide default.
- **Portable indexing & book elements:** Standard Pandoc spans and fenced divs handle print indexes (`[term]{.index}`), centered `* * *` dinkus scene breaks (`***`), and anthology contributor bylines (`::: {.chapterauthor}`) across all output formats.
- **Multi-format parity:** Outputs print PDF, EPUB3 (with hanging-indent bibliographies and custom CSS), and HTML from the same chapters.

---

## Directory Structure

```text
.
├── _quarto.yml                 # Master config: metadata, chapter order, PDF/EPUB/HTML targets
├── index.md                    # Required Quarto entry point (Preface / Introduction)
├── chapters/                   # Plain Markdown chapter drafts
├── bib/
│   ├── references.bib          # Shared BibTeX/BibLaTeX bibliography
│   └── csl/                    # Committed CSL citation stylesheets (APA, MLA, Chicago, IEEE, etc.)
├── images/
│   ├── logo.png                # Imprint emblem (print title page)
│   ├── cover.png               # Cover art (EPUB / HTML)
│   └── qrcode.png              # Colophon QR code (print backmatter)
├── tex/
│   ├── preamble.tex            # Print typography, headers, dinkus, chapterauthor, imakeidx
│   ├── before-body.tex         # Half-title, title page, copyright/CIP block, dedication
│   └── after-body.tex          # Backmatter index and colophon QR page
├── styles/
│   └── epub-styles.css         # Ebook typography, scene breaks, and hanging indents
├── filters/
│   ├── book-elements.lua       # Maps .index, .scenebreak, *** , and .chapterauthor per format
│   └── chapter-cites.lua       # Runs citeproc per chapter with isolated CSL styles and ref IDs
├── LICENSE
└── README.md
```

---

## Prerequisites

1. **[Quarto](https://quarto.org/docs/get-started/)** (includes Pandoc 3 and built-in `citeproc`).
2. **TeX Live** (e.g., MacTeX or TinyTeX) with `lualatex` and the following packages:
   - `ebgaramond`
   - `titlesec`
   - `fancyhdr`
   - `caption`
   - `ccicons`
   - `csquotes`
   - `censor`
   - `luatexja`
   - `imakeidx`
   - `xurl`
3. *(Optional)* **[EPUBCheck](https://www.w3.org/publishing/epubcheck/)** for validating `_book/*.epub` prior to KDP or IngramSpark upload.

---

## Starting a New Book

1. Click **Use this template** on GitHub to create a fresh repository for your book, then clone it locally.
2. Edit the book metadata and chapter list at the top of **`_quarto.yml`** (`title`, `subtitle`, `author`, `date`, `output-file`, `isbn`, `edition`, `author-role`, `cover-credit`, `repo-url`, and optional `dedication`).
3. Replace **`images/cover.png`** and **`images/qrcode.png`** (and **`images/logo.png`** if publishing under a different imprint).
4. Write your preface in **`index.md`**, add chapters in **`chapters/`**, and register them in `_quarto.yml`.
5. Run a build:

```bash
# Build all formats (PDF, EPUB3, HTML) into _book/
quarto render

# Build a single format
quarto render --to pdf
quarto render --to epub
quarto render --to html

# Live-preview the HTML edition locally
quarto preview
```

---

## Drafting Cheat Sheet

Keep chapters in `chapters/*.md` free of raw LaTeX or HTML by using these portable patterns:

### Per-Chapter Citations & Styles
Attach a `csl` path and optional `bib-title` to any chapter's level-1 heading. Omit them to fall back to the default `csl:` in `_quarto.yml`.

```markdown
# Chapter Title {csl="bib/csl/apa.csl" bib-title="References"}
```

Cite entries from `bib/references.bib` using standard Pandoc syntax:
- Parenthetical: `[@mccarthy1960, p. 42]`
- Narrative: `@mccarthy1960`
- Multiple sources: `[@sneed2025; @scriblerus2024]`

A per-chapter bibliography is appended automatically at the end of any chapter containing citations. To place it earlier (e.g., before an appendix), insert `::: {#refs} :::` where you want it to appear.

*(Tip: Wrap acronyms and Roman numerals in curly braces inside `references.bib`—e.g., `Part {I}`, `{ACM}`—so CSL sentence-casing preserves their capitalization.)*

### Back-of-Book Indexing (Print PDF)
```markdown
[symbolic expressions]{.index}
[recursion]{.index entry="Lisp!Recursion"}
[]{.index entry="Invisible topic marker"}
```
Index spans emit `\index{...}` in LuaLaTeX and strip cleanly down to plain text in EPUB and HTML.

### Scene Breaks (Dinkus)
Type three asterisks on a standalone line—or use a fenced div—to render a centered `*   *   *` break in all formats:

```markdown
***
```
*(or `::: {.scenebreak}` / `:::`)*

### Contributor Bylines (Anthologies)
Places the author name in small caps beneath the chapter title and injects it in italics into the print Table of Contents:

```markdown
::: {.chapterauthor}
Contributor Name
:::
```

### Footnotes
Attach footnote markers directly to words or punctuation and prefix IDs by chapter so they never collide across files:

```markdown
End of sentence.[^ch1-note]

[^ch1-note]: Compiles to native LaTeX footnotes in PDF and pop-up notes in EPUB.
```

### Format-Specific Content
Use conditional divs for content that belongs only in print or only in digital editions (such as an EPUB copyright notice):

```markdown
::: {.content-visible when-format="epub"}
Copyright © 2026 by Nathaniel Ingle. Published by Saint Rosa's Cathedral Press.
:::
```

---

## License & Excluded Marks

- **Code & Layout (`tex/`, `filters/`, `styles/`, `_quarto.yml`):** Licensed under the [GNU General Public License v3.0](https://www.gnu.org/licenses/gpl-3.0.html) (GPL-3.0).
- **Sample Text & Documentation:** Licensed under [CC BY-SA 4.0](https://creativecommons.org/licenses/by-sa/4.0/).

### Excluded Identity & Press Marks
The imprint name **Saint Rosa's Cathedral Press**, the author name **Nathaniel Ingle**, and the edited press emblem (**`images/logo.png`**) are excluded from the open licenses above and are reserved as source-identifying marks. The underlying 19th-century Hero of Alexandria illustration used in the emblem is in the public domain; this exclusion applies only to the edited composite mark and its use to imply affiliation with or publication by Saint Rosa's Cathedral Press.

If you reuse this template for your own publications, please replace `images/logo.png` and update the `imprint` and `author` fields in `_quarto.yml`.
