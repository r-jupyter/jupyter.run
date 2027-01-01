# jupyter.run <img src="man/figures/logo.png" align="right" height="139" alt="" />

An R package that makes code in outputs clickable in notebooks of the
[xeus-r](https://github.com/jupyter-xeus/xeus-r) kernel. A click puts the code in
a new cell, so that the notebook shows what ran, and keeps it.

``` r
library(jupyter.run)
run_link("summary(cars)")
run_link("rlang::last_trace()", text = "Where did it fail?")
```

- **A link that this R session made runs** when it is clicked.
- **Any other link only inserts the cell**, such as one in a notebook that was
  saved, or that someone else shared: read the code, then run it yourself.

Each link carries a token that only this session knows, so there is no list of
safe functions to keep, and nothing to answer before the code runs.

## Installation

jupyter.run is on conda-forge, as `r-jupyter.run`, and so is the JupyterLab
extension that handles the clicks,
[jupyterlab-r-run](https://github.com/r-jupyter/jupyterlab-r-run). With
[Pixi](https://pixi.sh), in a project that uses conda-forge:

```bash
pixi add xeus-r jupyterlab r-jupyter.run jupyterlab-r-run
```

or with conda:

```bash
conda install -c conda-forge xeus-r jupyterlab r-jupyter.run jupyterlab-r-run
```

For the development version, from R:

``` r
pak::pak("r-jupyter/jupyter.run")
```

It needs xeus-r 1.0.0 and hera 1.0.0, or later.

Without the extension, code shows as code, without a link.

## In errors

With [jupyterlab-r-errors](https://github.com/r-jupyter/jupyterlab-r-errors) 0.2.0 or
later, the code that an error says to run is a link in its panel:

``` r
cli::cli_abort(c("No project here.", i = "Run {.run usethis::create_project()}."))
```

It works for code that calls a function, once jupyter.run is loaded. With
`{.run [text](code)}`, the link needs a xeus-r later than 1.1.0: until then, the
kernel only gives the text.

## In other packages

`as.character()` gives the HTML of a link, for the HTML of your own outputs:

``` r
paste0("<p>See ", as.character(run_link("jupyter::jupyter_sitrep()")), ".</p>")
```

## In messages

The code that a message of cli says to run is a link too, in any package:

``` r
cli::cli_inform("Run {.run usethis::use_git()}, or {.run [see where you are](getwd())}.")
```

The output is the text that cli writes, and nothing else: it is saved without links
or escape codes. Once the page reloads, there is no link until the cell runs again.

jupyter.run does this with the option `cli.theme`. Your own theme, in the option
`cli.user_theme`, still applies. If it has a `transform` for `span.run`, there are
no links in messages.

The article [Links that run
code](https://paon.science/jupyter.run/articles/links.html) shows all of them.

## License

MIT, see [LICENSE.md](LICENSE.md).
