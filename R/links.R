# The links this session made: the code of each, by token.
#
# A frontend sends back the code and the token of a link that is clicked, and
# its cell runs only if this session made that link (frontend.R). A link of a
# saved notebook has the token of another session, or none.
#
# Making the same link again gives the same token, so that code that makes
# links in a loop doesn't make the table grow.

the <- new.env(parent = emptyenv())

links_reset <- function() {
  the$secret <- new_secret()
  the$count <- 0L
  # Codes by token, and tokens by code.
  the$codes <- new.env(parent = emptyenv())
  the$tokens <- new.env(parent = emptyenv())
  invisible()
}

# What makes the tokens of this session unlike those of others. Not from R's
# random numbers, which would change the user's. The system's random source
# doesn't exist on Windows: the rest differs between processes.
new_secret <- function() {
  random <- tryCatch(
    suppressWarnings({
      source <- file("/dev/urandom", "rb", raw = TRUE)
      on.exit(close(source), add = TRUE)
      readBin(source, "raw", 32L)
    }),
    error = function(cnd) NULL
  )
  rlang::hash(list(
    random,
    Sys.getpid(),
    as.numeric(Sys.time()),
    proc.time(),
    tempfile("")
  ))
}

# Records the code of a link, and returns its token.
link_token <- function(code) {
  key <- rlang::hash(code)
  token <- the$tokens[[key]]
  if (is.null(token)) {
    the$count <- the$count + 1L
    token <- rlang::hash(list(the$secret, the$count))
    the$tokens[[key]] <- token
    the$codes[[token]] <- code
  }
  token
}

# Whether this session made a link to run this code, with this token.
link_is_ours <- function(code, token) {
  rlang::is_string(code) &&
    rlang::is_string(token) &&
    nzchar(token) &&
    identical(the$codes[[token]], enc2utf8(code))
}
