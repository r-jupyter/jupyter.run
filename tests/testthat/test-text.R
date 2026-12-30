local_links <- function(env = parent.frame()) {
  kernel <- hera::local_mock_kernel(.local_envir = env)
  kernel$frontend_announce(list("r-jupyter.run" = list(protocols = 1)))
  local_theme(NULL, env)
  text_start()
  the$text_request <- NULL
  kernel
}

local_theme <- function(theme, env = parent.frame()) {
  rlang::local_options(cli.user_theme = theme, .frame = env)
}

sent_links <- function(kernel) {
  unlist(
    lapply(kernel$comms("r-jupyter.run"), function(comm) {
      kernel$sent(comm)[[1]]$data$links
    }),
    recursive = FALSE
  )
}

field <- function(links, name) vapply(links, `[[`, "", name)

written <- function(expr) {
  cli::ansi_strip(capture.output(expr, type = "message"))
}

test_that("the links of a message are sent, with their text", {
  kernel <- local_links()
  written(cli::cli_inform(c(
    "Run {.run a::b(1)}",
    i = "or {.run [this one](c::d('x'))}, not {.run this}."
  )))
  links <- sent_links(kernel)
  expect_identical(field(links, "code"), c("a::b(1)", "c::d('x')"))
  expect_identical(field(links, "text"), c("`a::b(1)`", "`this one`"))
  expect_true(link_is_ours("a::b(1)", links[[1]]$token))
})

test_that("interpolated values are links", {
  kernel <- local_links()
  codes <- c("a::b()", "c::d()")
  out <- written(cli::cli_text("Run {.run {codes}}"))
  expect_identical(out, "Run `a::b()` and `c::d()`")
  expect_identical(field(sent_links(kernel), "code"), codes)
})

test_that("a cell sends a link once", {
  kernel <- local_links()
  local_mocked_bindings(
    parent_header = function() list(msg_id = request),
    .package = "hera"
  )
  request <- "one"
  for (i in 1:3) {
    written(cli::cli_text("{.run a::b()}"))
  }
  expect_length(sent_links(kernel), 1L)
  request <- "two"
  written(cli::cli_text("{.run a::b()}"))
  expect_length(sent_links(kernel), 2L)
})

test_that("the text is cli's, and nothing is sent without a frontend", {
  message <- function() {
    capture.output(
      cli::cli_text("{.run a::b()} {.run [c](d::e())} {.run f(`x y`)}"),
      type = "message"
    )
  }
  for (colors in c(1L, 256L)) {
    rlang::local_options(cli.num_colors = colors)
    kernel <- local_links()
    ours <- message()
    text_stop()
    expect_null(getOption("cli.user_theme"))
    expect_identical(message(), ours)
  }

  kernel <- hera::local_mock_kernel()
  text_start()
  message()
  expect_length(kernel$comms("r-jupyter.run"), 0L)
})

test_that("a failure to send doesn't break the message", {
  local_links()
  local_mocked_bindings(send_links = function(...) stop("no"))
  expect_identical(written(cli::cli_text("{.run a::b()}")), "`a::b()`")
})

test_that("the user's theme stays", {
  user <- list(span.run = list(color = "red"), h1 = list(color = "blue"))
  local_theme(user)
  text_start()
  theme <- getOption("cli.user_theme")
  expect_identical(theme$h1, user$h1)
  expect_identical(theme$span.run$color, "red")
  expect_identical(theme$span.run$transform, text_transform)
  text_stop()
  expect_identical(getOption("cli.user_theme"), user)

  mine <- list(span.run = list(transform = toupper))
  local_theme(mine)
  text_start()
  text_stop()
  expect_identical(getOption("cli.user_theme"), mine)
})

test_that("links work when cli has already written a message", {
  rlang::local_options(cli.user_theme = NULL)
  cli::stop_app()
  written(cli::cli_text("Before"))
  kernel <- local_links()
  written(cli::cli_text("{.run a::b()}"))
  expect_length(sent_links(kernel), 1L)
})
