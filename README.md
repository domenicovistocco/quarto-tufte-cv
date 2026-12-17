# quarto-tufte-cv

**English** | [Italiano](README.it.md)

A CV in the style of Edward R. Tufte's books for [Quarto](https://quarto.org): a narrow column of text and a wide margin. The PDF is made with **Typst**: no LaTeX, no R.

![The full CV, first pages](images/preview.png)

## Features

- **Text and margin**: dates, notes and DOIs sit in a wide margin, always aligned with the text
- **Timelines** for positions, teaching and service, drawn from the same data, with a common axis
- A small chart of **publications per year**
- Entries in **YAML** files, publications in **BibTeX**: the CV updates itself when the data change
- A **full** and a **short** version from the same source
- The same data in **more than one language**, with a file of translations
- Fonts included

## Installation

To start a new CV from the template:

```bash
quarto use template domenicovistocco/quarto-tufte-cv
```

or, to add the format to an existing project:

```bash
quarto add domenicovistocco/quarto-tufte-cv
```

You need Quarto 1.9 or later.

## Usage

Replace the data of Ada Linwood, who does not exist, with your own: the files in `data/`, `publications.bib`, and the header of the `.qmd` file. Then:

```bash
quarto render my-cv.qmd                                      # full version
quarto render my-cv.qmd -M cv-version:short -o my-cv-short.pdf   # short version
```

`template.qmd` (English) and `template-it.qmd` (Italian) are complete examples that share the same data.

| | Full | Short |
|---|---|---|
| English | [cv-full.pdf](examples/cv-full.pdf) | [cv-short.pdf](examples/cv-short.pdf) |
| Italian | [cv-completo.pdf](examples/cv-completo.pdf) | [cv-breve.pdf](examples/cv-breve.pdf) |

## Documentation

[GUIDE.md](GUIDE.md) covers data files, sections, publications, timelines, languages and all the options.

## See also

[quarto-hyndman-cv](https://github.com/domenicovistocco/quarto-hyndman-cv) reads the same files in the style of Rob J Hyndman.

## Credits

- The layout follows the books and handouts of [Edward R. Tufte](https://www.edwardtufte.com).
- The names of the fields (`what`, `when`, `with`, `where`) come from [vitae](https://pkg.mitchelloharawild.com/vitae/).
- Fonts: [ET Book](https://github.com/edwardtufte/et-book) (MIT) and [Fira Sans](https://github.com/mozilla/Fira) (OFL); their licenses are in the `fonts` folder of the extension.

Written by Domenico Vistocco with Claude (Anthropic). MIT license: see [LICENSE](LICENSE).
