# The code to run in errors, cli's `{.run pkg::fun()}` markup, which
# jupyterlab-r-errors shows as links in its panels.
#
# The kernel makes the data of the panels, which has the code but no token. So
# for each error that ends a cell, R sends the frontend the tokens of its links,
# before the panel shows. The frontend keeps them with the cell. They aren't in
# the output: the links of a saved panel only insert a cell.

errors_start <- function() {
  if (is.null(the$stop_errors)) {
    the$stop_errors <- hera::on_uncaught_error(errors_on_uncaught)
  }
  invisible()
}

errors_stop <- function() {
  if (!is.null(the$stop_errors)) {
    the$stop_errors()
    the$stop_errors <- NULL
  }
  invisible()
}

errors_on_uncaught <- function(cnd) {
  if (!frontend_speaks() || !hera::xeusr_has_capability("error_data")) {
    return(invisible())
  }
  codes <- error_codes(hera::error_data(cnd))
  if (length(codes)) {
    links <- lapply(codes, function(code) {
      list(code = code, token = link_token(code))
    })
    comm <- hera::comm_new(run_target, description = "links")
    comm$open(data = list(version = run_protocol_version, links = links))
    comm$close()
  }
  invisible()
}

# The code that the text of an error, and of its causes, says to run.
error_codes <- function(data) {
  spans <- unlist(
    lapply(data$conditions, function(condition) {
      bullets <- c(condition$bullets, condition$footer)
      c(condition$message, unlist(lapply(bullets, `[[`, "text"), FALSE))
    }),
    recursive = FALSE
  )
  is_run <- vapply(
    spans,
    function(span) {
      # The innermost class, as the panel shows it.
      identical(utils::tail(as.character(span$classes), 1L), "run")
    },
    logical(1)
  )
  codes <- lapply(spans[is_run], function(span) {
    span[["code"]] %||% if (is_call_code(span$text)) span$text
  })
  as.character(unique(unlist(codes)))
}

# Whether a text is the call of a named function, as fun() or pkg::fun(). For
# `{.run [text](code)}`, the data of xeus-r 1.1.0 and earlier only has the text,
# which is not the code to run. Later, the code is there too.
is_call_code <- function(text) {
  parsed <- tryCatch(
    parse(text = text, keep.source = FALSE),
    error = function(cnd) NULL
  )
  if (length(parsed) != 1L || !is.call(parsed[[1L]])) {
    return(FALSE)
  }
  fun <- parsed[[1L]][[1L]]
  if (rlang::is_call(fun, c("::", ":::"))) {
    return(TRUE)
  }
  is.symbol(fun) && grepl("^[[:alpha:].][[:alnum:]._]*$", as.character(fun))
}
