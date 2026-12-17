# quarto-tufte-cv

[English](README.md) | **Italiano**

Un CV nello stile dei libri di Edward R. Tufte per [Quarto](https://quarto.org): una colonna di testo stretta e un ampio margine. Il PDF è prodotto con **Typst**: non servono LaTeX né R.

![Le prime pagine del CV completo](images/preview-it.png)

## Funzioni

- **Testo e margine**: date, note e DOI stanno in un ampio margine, sempre allineati al testo
- **Linee del tempo** per posizioni, didattica e attività istituzionali, disegnate dagli stessi dati e con un asse comune
- Un piccolo grafico delle **pubblicazioni per anno**
- Voci in file **YAML**, pubblicazioni in **BibTeX**: il CV si aggiorna quando cambiano i dati
- Versione **completa** e versione **breve** dallo stesso sorgente
- Gli stessi dati in **più lingue**, con un file di traduzioni
- Caratteri inclusi

## Installazione

Per creare un nuovo CV dal template:

```bash
quarto use template domenicovistocco/quarto-tufte-cv
```

oppure, per aggiungere il formato a un progetto esistente:

```bash
quarto add domenicovistocco/quarto-tufte-cv
```

Serve Quarto 1.9 o successivo.

## Uso

Sostituisci i dati di Ada Linwood, che non esiste, con i tuoi: i file in `data/`, `publications.bib` e l'intestazione del file `.qmd`. Poi:

```bash
quarto render template-it.qmd                                     # versione completa
quarto render template-it.qmd -M cv-version:short -o cv-breve.pdf   # versione breve
```

`template.qmd` (inglese) e `template-it.qmd` (italiano) sono esempi completi che usano gli stessi dati. Se ti serve solo l'italiano, scrivi i dati direttamente in italiano e togli la riga `cv-translations` dall'intestazione.

| | Completo | Breve |
|---|---|---|
| Italiano | [cv-completo.pdf](examples/cv-completo.pdf) | [cv-breve.pdf](examples/cv-breve.pdf) |
| Inglese | [cv-full.pdf](examples/cv-full.pdf) | [cv-short.pdf](examples/cv-short.pdf) |

## Documentazione

[GUIDA.md](GUIDA.md) spiega i file dei dati, le sezioni, le pubblicazioni, le linee del tempo, le lingue e tutte le opzioni.

## Vedi anche

[quarto-hyndman-cv](https://github.com/domenicovistocco/quarto-hyndman-cv) legge gli stessi file nello stile di Rob J Hyndman.

## Crediti

- L'impaginazione segue i libri e le dispense di [Edward R. Tufte](https://www.edwardtufte.com).
- I nomi dei campi (`what`, `when`, `with`, `where`) vengono da [vitae](https://pkg.mitchelloharawild.com/vitae/).
- Caratteri: [ET Book](https://github.com/edwardtufte/et-book) (MIT) e [Fira Sans](https://github.com/mozilla/Fira) (OFL); le licenze sono nella cartella `fonts` dell'estensione.

Scritto da Domenico Vistocco con Claude (Anthropic). Licenza MIT: vedi [LICENSE](LICENSE).
