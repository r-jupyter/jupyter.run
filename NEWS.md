# jupyter.run (development version)

# jupyter.run 0.1.0

First release: the code that outputs say to run becomes a link in Jupyter, for
xeus-r 1.0.0 and hera 1.0.0. It needs R 4.6.0 or later. A click puts the code in
a new cell, so that the notebook shows what ran, and keeps it. Links need the
[jupyterlab-r-run](https://github.com/r-jupyter/jupyterlab-r-run) extension.

* `run_link()` makes a link that runs R code, for the outputs of notebooks.

* The code in messages, from the `{.run pkg::fun()}` markup of cli, is a link in
  text outputs. The text itself doesn't change.

* The code in errors, from the same markup, is a link in the panels of
  jupyterlab-r-errors 0.2.0 or later.

* A click runs the code only if this R session made the link. Otherwise, as in a
  saved or shared notebook, it only inserts the cell.
