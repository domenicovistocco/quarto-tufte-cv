# Guide to quarto-tufte-cv

**English** | [Italiano](GUIDA.md)

## Files

| File | What it contains |
|---|---|
| `template.qmd`, `template-it.qmd` | the header and the sections of the CV |
| `data/*.yaml` | the entries: positions, education, teaching, ... |
| `publications.bib` | the publications |
| `translations/it.yaml` | translations of the data, for the second language |
| `_extensions/` | the format; you do not need to change it |

The names of the data files are free: each section says which file it reads.

## Header

| Option | Meaning |
|---|---|
| `cv-name`, `cv-role` | name and role |
| `cv-contacts` | list of lines; links are written in Markdown. In an e-mail address write `\\@` |
| `cv-version` | `full` (default) or `short` |
| `cv-bib` | the BibTeX file |
| `lang` | language of the document |
| `cv-translations` | file of translations (see [Languages](#languages)) |
| `cv-data-lang` | language of the data, `en` (default) or `it`: used to report missing translations |
| `cv-timeline-from` | first year of the timelines (default 2000) |
| `cv-timeline-to` | the timelines reach at least this year (default: next year) |

The page is A4.

## Entries

A data file is a list of entries. Only `what` is required.

```yaml
entries:
- when: "2014–2021"
  what: "Associate Professor of Statistics"
  with: "Department of Mathematics and Statistics"
  where: "University of Northbridge"
  note: "On leave in 2018"
```

Always write the texts in double quotes; inside them you can use Markdown (`*italic*`, `**bold**`, links). A section shows the entries of a file in the order in which they are written:

```markdown
# Positions

::: {.entries file="data/positions.yaml"}
:::
```

| In the data | In the section | Effect |
|---|---|---|
| `group: current` | `group="current"` | shows only the entries of that group |
| `invited: true` | `filter="invited"` | shows only the entries with that field, sorted by year. Any name will do |
| `short: false` | | leaves the entry out of the short version |
| | `compact="true"` | what, with and where run on in a single paragraph |

## Full and short version

Anything inside `::: {.only-full}` or `::: {.only-short}` appears in that version only. To render the short version without changing the file:

```bash
quarto render my-cv.qmd -M cv-version:short -o my-cv-short.pdf
```

## Publications

```markdown
## Journal articles

::: {.publications type="article" short-since="2021"}
:::
```

| Option | Meaning |
|---|---|
| `type` | BibTeX type of the entries: `article`, `book`, `incollection`, `inproceedings`, `collection`, `misc`, ... |
| `short-since` | in the short version, only from this year on |
| `exclude` | keys to leave out, separated by commas |
| `file` | a `.bib` file other than `cv-bib` |

Publications are sorted by year, the most recent first; within a year they keep the order of the file. Titles keep the capitals they have in the `.bib` file. A volume such as `in press` is shown as it is.

## Timelines

```markdown
::: {.timeline file="data/positions.yaml" adjacent="true"}
:::
```

The timeline draws the entries that have a `label`:

```yaml
- when: "2021–"
  what: "Professor of Statistics"
  label: "Professor"         # above the line
  sublabel: "Northbridge"    # below the line
```

- The dates come from `when`: `2014–2021`, `2021–` (still open, with an arrow), `2010/11` (an academic year), `2019–2022, 2014–2017` (with an interruption).
- For the months, or when `when` is a free text, use `start: "2023-09"` and `end: "2025-06"`.
- Rows are assigned automatically. With `adjacent="true"` one span can follow another on the same row. `group="..."` selects the entries, as above.
- A span that ends after the last year of the axis is drawn as open; one that starts after it is not drawn yet.
- The timeline shows the whole career in the short version too, including the entries with `short: false`.

## Publications per year

```markdown
::: {.publications-by-year type="article"}
Journal articles per year
:::
```

The chart goes in the margin, next to the paragraph that follows. The text inside is the caption.

## Languages

The template sets the word "and" between authors and the names of the months in the timelines according to `lang`. The headings and the texts are in the `.qmd` file, one for each language.

The data are written once. In the second CV, `cv-translations` points to a file with one pair per line:

```yaml
"University of Northbridge": "Università di Northbridge"
"Professor of Statistics": "Professoressa ordinaria di Statistica"
"and": "e"
```

The whole text of a field is looked up first; if it is not there, the expressions it contains are replaced, from the longest to the shortest. So names of places and common words need to be translated only once. If some words of the original language are left, `quarto render` reports the text: add it to the file, or repeat it unchanged if it must stay as it is. Publications are not translated, except for their notes.

If your CV is in one language only, write the data in that language and remove `cv-translations`.

## Changing style

[quarto-hyndman-cv](https://github.com/domenicovistocco/quarto-hyndman-cv) reads the same data and the same sections. Add it with `quarto add domenicovistocco/quarto-hyndman-cv` and change `format` to `hyndman-cv-typst`. That style ignores the timelines and the chart.

## Problems

| Message or symptom | What to do |
|---|---|
| `file not found` | paths are relative to the folder of the `.qmd` file |
| `no 'entries:' in ...` | the list in the data file must start with `entries:` |
| `missing translation` | add the text to the file of translations |
| `no entries of type ...` | there are no BibTeX entries of that type: check `type`, or remove the section |
