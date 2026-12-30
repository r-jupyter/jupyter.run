# The kernel's side of the protocol (PROTOCOL.md of jupyterlab-r-run).
#
# A frontend opens a comm for a click, with the code and the token of the link.
# R closes it, and says whether to run the code. R never runs it here: the
# frontend does, in a cell.

run_target <- "r-jupyter.run"
run_protocol_version <- 1L

frontend_start <- function() {
  if (!hera::xeusr_has_capability("comm")) {
    return(invisible(FALSE))
  }
  hera::comm_register_target(run_target, frontend_on_click)
  invisible(TRUE)
}

frontend_stop <- function() {
  if (hera::xeusr_has_capability("comm")) {
    hera::comm_unregister_target(run_target)
  }
  invisible()
}

frontend_on_click <- function(comm, message) {
  comm$close(data = click_answer(message$content$data))
  invisible()
}

click_answer <- function(data) {
  if (!identical(as.integer(data$version), run_protocol_version)) {
    return(list(
      run = FALSE,
      reason = "unsupported-version",
      versions = I(run_protocol_version)
    ))
  }
  if (!link_is_ours(data$code, data$token)) {
    return(list(run = FALSE, reason = "unknown-link"))
  }
  list(run = TRUE)
}

# Whether a frontend announced the protocol, with a version R speaks.
frontend_speaks <- function() {
  tryCatch(
    hera::frontend_has(run_target, protocol = run_protocol_version),
    error = function(cnd) FALSE
  )
}

# Gives the frontend the tokens of links in the outputs of the cell that runs.
# With `text`, the outputs don't have the links: the frontend makes them, of this
# text.
send_links <- function(codes, text = NULL) {
  links <- lapply(seq_along(codes), function(i) {
    link <- list(code = codes[[i]], token = link_token(codes[[i]]))
    if (!is.null(text)) {
      link$text <- text[[i]]
    }
    link
  })
  comm <- hera::comm_new(run_target, description = "links")
  comm$open(data = list(version = run_protocol_version, links = links))
  comm$close()
  invisible()
}
