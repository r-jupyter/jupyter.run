#' A link that runs R code
#'
#' @description
#' `run_link()` makes a link that runs `code`, to show in the output of a
#' notebook. A click puts the code in a new cell below the output, so that the
#' notebook shows what ran, and keeps it.
#'
#' The new cell runs at once if this R session made the link. Otherwise, as in
#' a notebook that was saved, or that someone else shared, the cell is only
#' inserted: run it yourself, once you have read it.
#'
#' Links need the
#' [jupyterlab-r-run](https://github.com/r-jupyter/jupyterlab-r-run)
#' extension. Where no frontend has said that it handles them, the code shows
#' without a link.
#'
#' @param code The R code to run, a string. It must be valid R code.
#' @param text The text of the link, the code itself by default. With another
#'   text, the code shows when the pointer is on the link.
#'
#' @returns A `jupyter_run_link` object. In a notebook, it shows as a link.
#'   `format()` gives its text, and `as.character()` its HTML, to use it in the
#'   HTML of another output.
#'
#' @examples
#' run_link("rlang::last_trace()")
#'
#' as.character(run_link("summary(cars)", text = "Summarise the cars"))
#' @export
run_link <- function(code, text = code) {
  check_string(code)
  check_string(text)
  code <- enc2utf8(code)
  tryCatch(
    parsed <- parse(text = code, keep.source = FALSE),
    error = function(cnd) {
      cli::cli_abort("{.arg code} must be valid R code.", parent = cnd)
    }
  )
  if (length(parsed) == 0L) {
    cli::cli_abort("{.arg code} must have code to run.")
  }
  structure(list(code = code, text = text), class = "jupyter_run_link")
}

check_string <- function(
  x,
  arg = rlang::caller_arg(x),
  call = rlang::caller_env()
) {
  if (!rlang::is_string(x) || !nzchar(x)) {
    cli::cli_abort("{.arg {arg}} must be a non-empty string.", call = call)
  }
}

#' @export
format.jupyter_run_link <- function(x, ...) {
  if (identical(x$text, x$code)) x$code else paste0(x$text, " (", x$code, ")")
}

#' @export
print.jupyter_run_link <- function(x, ...) {
  cat(format(x), "\n", sep = "")
  invisible(x)
}

# The token is made here rather than in run_link(), for the links that show.
#' @export
as.character.jupyter_run_link <- function(x, ...) {
  code <- html_escape(x$code)
  if (!frontend_speaks()) {
    if (identical(x$text, x$code)) {
      return(paste0("<code>", code, "</code>"))
    }
    return(paste0(html_escape(x$text), " (<code>", code, "</code>)"))
  }
  text <- html_escape(x$text)
  if (identical(x$text, x$code)) {
    text <- paste0("<code>", text, "</code>")
  }
  sprintf(
    '<a href="x-r-run:%s#%s" title="%s">%s</a>',
    code,
    link_token(x$code),
    code,
    text
  )
}

html_escape <- function(x) {
  x <- gsub("&", "&amp;", x, fixed = TRUE)
  x <- gsub("<", "&lt;", x, fixed = TRUE)
  x <- gsub(">", "&gt;", x, fixed = TRUE)
  x <- gsub('"', "&quot;", x, fixed = TRUE)
  gsub("\n", "&#10;", x, fixed = TRUE)
}

#' @exportS3Method hera::mime_types
mime_types.jupyter_run_link <- function(x) {
  c("text/plain", "text/html")
}

#' @exportS3Method hera::mime_bundle
mime_bundle.jupyter_run_link <- function(
  x,
  mimetypes = hera::mime_types(x),
  ...
) {
  data <- list()
  if ("text/plain" %in% mimetypes) {
    data[["text/plain"]] <- format(x)
  }
  if ("text/html" %in% mimetypes) {
    data[["text/html"]] <- as.character(x)
  }
  list(data = data, metadata = list())
}
