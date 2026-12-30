# jupyter.run <img src="man/figures/logo.png" align="right" height="139" alt="" />

An R package that makes code in outputs clickable in notebooks of the
[xeus-r](https://github.com/jupyter-xeus/xeus-r) kernel. A click puts the code in
a new cell, so that the notebook shows what ran, and keeps it.

> [!NOTE]
> An experiment, discussed in
> [r-jupyter/roadmap#16](https://github.com/r-jupyter/roadmap/issues/16).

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

## Install

Neither part is released yet. You need both:

- **jupyter.run**, this R package, where the kernel runs:

  ``` r
  pak::pak("r-jupyter/jupyter.run")
  ```

- [**jupyterlab-r-run**](https://github.com/r-jupyter/jupyterlab-r-run), the
  JupyterLab extension that handles the clicks.

Without the extension, code shows as code, without a link.

## In errors

With [jupyterlab-r-errors](https://github.com/r-jupyter/jupyterlab-r-errors), the
code that an error says to run is a link in its panel:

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

## cli's links

cli's `{.run}` markup becomes a link in RStudio and Positron, in text. jupyter.run
doesn't turn these on: JupyterLab doesn't read the escape codes that they are made
of, and they would stay in saved notebooks, as stray characters.

## License

MIT, see [LICENSE.md](LICENSE.md).
