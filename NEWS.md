# jupyter.run (development version)

* `run_link()` makes a link that runs R code, for the outputs of notebooks. A
  click puts the code in a new cell, which runs if this R session made the
  link.

* The code in errors, from cli's `{.run pkg::fun()}` markup, is a link in the
  panels of jupyterlab-r-errors. It runs if the error is of this R session.

* The code in cli's messages, from the same markup, is a link in text outputs.
  The text itself doesn't change.
