# jupyter.run <img src="man/figures/logo.png" align="right" height="139" alt="" />

An R package that makes code in outputs clickable in notebooks of the
[xeus-r](https://github.com/jupyter-xeus/xeus-r) kernel. Examples are
`jupyter_sitrep()` in the startup message of
[`library(jupyter)`](https://github.com/r-jupyter/jupyter), and
`rlang::last_trace()` in rlang's errors. A click runs the code.

> [!NOTE]
> This repository holds the anticipated design. There is no code yet. The
> design and its open options are in
> [r-jupyter/roadmap#16](https://github.com/r-jupyter/roadmap/issues/16).

You need both:

- **jupyter.run**, this R package, where the kernel runs;
- [**jupyterlab-r-run**](https://github.com/r-jupyter/jupyterlab-r-run), the
  JupyterLab extension that handles the clicks.

## Anticipated design

R already has a convention for clickable code: cli's `{.run}` markup, which
becomes an `x-r-run:` hyperlink. RStudio and Positron run such links in the
console. In Jupyter, nothing handles them yet. jupyter.run would:

- **Turn on cli's run links** when a frontend announces `r-jupyter.run`,
  through
  [jupyterlab-frontend-capabilities](https://github.com/r-jupyter/jupyterlab-frontend-capabilities),
  so that every package's `{.run}` links work, not only r-jupyter's.
- **Know which links this session made.** Each link it writes carries a token
  for this session. A link from a saved or shared notebook has no token the
  session knows.
- **Parse the code a click sends back** with R, rather than with a pattern.
- **Declare itself** as a feature of
  [`jupyter`](https://github.com/r-jupyter/jupyter), with the
  `Config/jupyter/*` fields, so that `jupyter_sitrep()` reports it.

What a click may run, and how trust is asked and remembered, are still open:
see the options in
[r-jupyter/roadmap#16](https://github.com/r-jupyter/roadmap/issues/16).

## License

MIT, see [LICENSE.md](LICENSE.md).
