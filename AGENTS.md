# AGENTS.md

Instructions for coding agents and contributors.

## What this is

The R package `jupyter.run`: links that run R code, in the outputs of notebooks,
through the [xeus-r](https://github.com/jupyter-xeus/xeus-r) kernel and
[hera](https://github.com/r-jupyter/hera). The JupyterLab extension
[jupyterlab-r-run](https://github.com/r-jupyter/jupyterlab-r-run) handles the
clicks, and defines the protocol in its PROTOCOL.md.

- `R/run_link.R`: `run_link()`, and how a link shows.
- `R/links.R`: the links this session made, and their tokens.
- `R/errors.R`: sends the tokens of the links in an error, before its panel shows.
- `R/text.R`: sends the links of cli's messages, which a theme of cli sees.
- `R/frontend.R`: the comm target, which says whether to run the code of a link.

## Build and check

```r
devtools::document()
devtools::test()
devtools::check()
```

Format with [Air](https://posit-dev.github.io/air/) (`air format .`); CI
checks it. Run R with `LANGUAGE=en`, so that messages are in English.

## Invariants

- R never runs the code of a link: it only answers, and the frontend runs it in a
  cell, where the user sees it.
- Only a link that this session made, with exactly this code, can run. Tokens are
  never saved, and a new session makes others.
- Making a link doesn't change the state of R's random numbers.
- Without a frontend that announced `r-jupyter.run`, there is no link, only code:
  a browser doesn't know `x-r-run:` URLs.
- cli's links stay off: they put escape codes in text outputs. The only option of
  cli that changes is `cli.theme`, which keeps what is there. Not `cli.user_theme`:
  it is the user's, and also changes how xeus-r reads the code in errors.
- The text that cli writes is the same with or without jupyter.run.
- It must load and work outside a kernel.
- `R (>= 4.6.0)` in DESCRIPTION and the oldest R in
  `.github/workflows/R-CMD-check.yaml` change together.

## The website

https://paon.science/jupyter.run/, built by pkgdown with the r-jupyter template,
[jupyter.pkgdown](https://github.com/r-jupyter/jupyter.pkgdown), and published by the
pkgdown workflow from main. `_pkgdown.yml` holds only what is this package's own: its
URL, reference sections and articles.

The figures of `vignettes/articles/links.Rmd` are of JupyterLab, in light and dark, at
twice the pixel density, with no cell active in view.
