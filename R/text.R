# The code that cli's messages say to run, its `{.run pkg::fun()}` markup, in
# text outputs.
#
# cli's own links are escape codes, which JupyterLab doesn't read, and which would
# stay in saved notebooks. They stay off. A theme sees the code instead, where
# cli writes it, and the frontend gets it apart from the text, which doesn't
# change. It then makes a link of this text, in the outputs of the cell.

text_start <- function() {
  theme <- as.list(getOption("cli.theme"))
  style <- as.list(theme[["span.run"]])
  # Someone else's stays: there are no links then.
  if (is.null(style$transform)) {
    the$cli_transform <- cli::builtin_theme()[["span.run"]]$transform
    style$transform <- text_transform
    theme[["span.run"]] <- style
    text_theme(theme)
  }
  invisible()
}

# The option `cli.theme` is the default theme: that of the user, in the option
# `cli.user_theme`, comes over it, and an app of cli that has its own doesn't use
# it. xeus-r has one to find the code in errors, which ours must not change.
#
# cli reads its theme once, when it writes its first message. Stopping its app
# makes it read the new one, at the next message.
text_theme <- function(theme) {
  options(cli.theme = theme)
  cli::stop_app()
}

text_stop <- function() {
  theme <- getOption("cli.theme")
  if (identical(theme[["span.run"]]$transform, text_transform)) {
    theme[["span.run"]]$transform <- NULL
    if (!length(theme[["span.run"]])) {
      theme[["span.run"]] <- NULL
    }
    text_theme(if (length(theme)) theme)
  }
  invisible()
}

# What cli calls to write `{.run}`. The text is cli's own, whatever happens here.
text_transform <- function(x, ...) {
  text <- the$cli_transform(x)
  tryCatch(text_send(x, text), error = function(cnd) NULL)
  text
}

text_send <- function(x, text) {
  if (!frontend_speaks()) {
    return(invisible())
  }
  codes <- text_codes(x)
  text <- cli::ansi_strip(text)
  # A cell can write the same link many times, in a loop.
  keys <- paste(codes, text, sep = "\r")
  new <- !is.na(codes) & !duplicated(keys) & !keys %in% text_sent()
  if (any(new)) {
    send_links(codes[new], text[new])
    the$text_sent <- c(the$text_sent, keys[new])
  }
  invisible()
}

# The code to run of each `{.run code}` or `{.run [text](code)}`, or NA. As in
# errors, a text that isn't a call isn't code.
text_codes <- function(x) {
  x <- cli::ansi_strip(x)
  link <- regmatches(x, regexec("^\\[(.*)\\]\\((.*)\\)$", x))
  codes <- vapply(
    seq_along(x),
    function(i) {
      if (length(link[[i]])) {
        link[[i]][[3L]]
      } else if (is_call_code(x[[i]])) {
        x[[i]]
      } else {
        NA_character_
      }
    },
    ""
  )
  enc2utf8(codes)
}

# The links already sent for the request that the kernel handles.
text_sent <- function() {
  request <- if (hera::xeusr_has_capability("parent_header")) {
    hera::parent_header()$msg_id
  }
  if (is.null(request) || !identical(request, the$text_request)) {
    the$text_request <- request
    the$text_sent <- character()
  }
  the$text_sent
}
