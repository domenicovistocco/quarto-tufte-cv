# Guida a quarto-tufte-cv

[English](GUIDE.md) | **Italiano**

## File

| File | Che cosa contiene |
|---|---|
| `template.qmd`, `template-it.qmd` | l'intestazione e le sezioni del CV |
| `data/*.yaml` | le voci: posizioni, formazione, didattica, ... |
| `publications.bib` | le pubblicazioni |
| `translations/it.yaml` | le traduzioni dei dati, per la seconda lingua |
| `_extensions/` | il formato; non serve modificarlo |

I nomi dei file dei dati sono liberi: ogni sezione indica il file da leggere.

## Intestazione

| Opzione | Significato |
|---|---|
| `cv-name`, `cv-role` | nome e ruolo |
| `cv-contacts` | elenco di righe; i link si scrivono in Markdown. Negli indirizzi e-mail scrivi `\\@` |
| `cv-version` | `full` (completa, predefinita) o `short` (breve) |
| `cv-bib` | il file BibTeX |
| `lang` | lingua del documento |
| `cv-translations` | file delle traduzioni (vedi [Lingue](#lingue)) |
| `cv-data-lang` | lingua dei dati, `en` (predefinita) o `it`: serve a segnalare le traduzioni mancanti |
| `cv-timeline-from` | primo anno delle linee del tempo (predefinito 2000) |
| `cv-timeline-to` | le linee del tempo arrivano almeno a quest'anno (predefinito: il prossimo) |

La pagina è in formato A4.

## Voci

Un file di dati è un elenco di voci. Solo `what` è obbligatorio.

```yaml
entries:
- when: "2014–2021"
  what: "Professoressa associata di Statistica"
  with: "Dipartimento di Matematica e Statistica"
  where: "Università di Northbridge"
  note: "In congedo nel 2018"
```

Scrivi sempre i testi tra virgolette doppie; al loro interno puoi usare Markdown (`*corsivo*`, `**grassetto**`, link). Una sezione mostra le voci di un file nell'ordine in cui sono scritte:

```markdown
# Posizione

::: {.entries file="data/positions.yaml"}
:::
```

| Nei dati | Nella sezione | Effetto |
|---|---|---|
| `group: current` | `group="current"` | mostra solo le voci di quel gruppo |
| `invited: true` | `filter="invited"` | mostra solo le voci con quel campo, ordinate per anno. Il nome è libero |
| `short: false` | | esclude la voce dalla versione breve |
| | `compact="true"` | what, with e where di seguito, senza andare a capo |

## Versione completa e breve

Quello che sta dentro `::: {.only-full}` o `::: {.only-short}` compare solo in quella versione. Per compilare la versione breve senza cambiare il file:

```bash
quarto render mio-cv.qmd -M cv-version:short -o mio-cv-breve.pdf
```

## Pubblicazioni

```markdown
## Articoli su rivista

::: {.publications type="article" short-since="2021"}
:::
```

| Opzione | Significato |
|---|---|
| `type` | tipo BibTeX delle voci: `article`, `book`, `incollection`, `inproceedings`, `collection`, `misc`, ... |
| `short-since` | nella versione breve, solo da quest'anno in poi |
| `exclude` | chiavi da escludere, separate da virgole |
| `file` | un file `.bib` diverso da `cv-bib` |

Le pubblicazioni sono ordinate per anno, dalla più recente; nello stesso anno mantengono l'ordine del file. I titoli conservano le maiuscole che hanno nel file `.bib`. Un volume come `in press` compare così com'è.

## Linee del tempo

```markdown
::: {.timeline file="data/positions.yaml" adjacent="true"}
:::
```

La linea del tempo disegna le voci che hanno una `label`:

```yaml
- when: "2021–"
  what: "Professoressa ordinaria di Statistica"
  label: "Professoressa ordinaria"   # sopra la linea
  sublabel: "Northbridge"            # sotto la linea
```

- Le date vengono da `when`: `2014–2021`, `2021–` (ancora aperto, con una freccia), `2010/11` (un anno accademico), `2019–2022, 2014–2017` (con un'interruzione).
- Per i mesi, o quando `when` è un testo libero, usa `start: "2023-09"` ed `end: "2025-06"`.
- Le righe si dispongono da sole. Con `adjacent="true"` un tratto può seguirne un altro sulla stessa riga. `group="..."` sceglie le voci, come sopra.
- Un tratto che finisce dopo l'ultimo anno dell'asse è disegnato come aperto; uno che comincia dopo non si disegna ancora.
- La linea del tempo mostra tutta la carriera anche nella versione breve, comprese le voci con `short: false`.

## Pubblicazioni per anno

```markdown
::: {.publications-by-year type="article"}
Articoli su rivista per anno
:::
```

Il grafico va nel margine, accanto al paragrafo che segue. Il testo al suo interno è la didascalia.

## Lingue

Il template adatta a `lang` la congiunzione tra gli autori e i nomi dei mesi nelle linee del tempo. I titoli e i testi stanno nel file `.qmd`, uno per lingua.

I dati si scrivono una volta sola. Nel secondo CV `cv-translations` indica un file con una coppia per riga:

```yaml
"University of Northbridge": "Università di Northbridge"
"Professor of Statistics": "Professoressa ordinaria di Statistica"
"and": "e"
```

Prima si cerca il testo intero di un campo; se non c'è, si sostituiscono le espressioni che contiene, dalla più lunga alla più corta. Così i nomi dei luoghi e le parole comuni si traducono una volta sola. Se restano parole della lingua originale, `quarto render` segnala il testo: aggiungilo al file, oppure ripetilo identico se deve restare così. Le pubblicazioni non si traducono, tranne le note.

Se il tuo CV è in una sola lingua, scrivi i dati in quella lingua e togli `cv-translations`.

## Cambiare stile

[quarto-hyndman-cv](https://github.com/domenicovistocco/quarto-hyndman-cv) legge gli stessi dati e le stesse sezioni. Aggiungilo con `quarto add domenicovistocco/quarto-hyndman-cv` e cambia `format` in `hyndman-cv-typst`. Quello stile ignora le linee del tempo e il grafico.

## Problemi

| Messaggio o sintomo | Che cosa fare |
|---|---|
| `file not found` | i percorsi partono dalla cartella del file `.qmd` |
| `no 'entries:' in ...` | l'elenco nel file dei dati deve cominciare con `entries:` |
| `missing translation` | aggiungi il testo al file delle traduzioni |
| `no entries of type ...` | non ci sono voci BibTeX di quel tipo: controlla `type` o togli la sezione |
