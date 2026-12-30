span <- function(text, ...) list(text = text, classes = I(c(...)))

error_with <- function(...) {
  list(
    conditions = list(
      list(
        message = list(list(text = "See "), span("a::b()", "run")),
        bullets = list(list(type = "info", text = list(...))),
        footer = list()
      )
    )
  )
}

test_that("the code to run is found in messages and bullets, once", {
  data <- error_with(
    span("f(1)", "run"),
    span("a::b()", "run"),
    span("g()", "code"),
    list(text = "h()")
  )
  expect_identical(error_codes(data), c("a::b()", "f(1)"))
  expect_length(error_codes(list(conditions = list())), 0L)
})

test_that("the code of a link with a text is its code, not its text", {
  link <- c(span("Create f()", "run"), code = "pkg::create('a')")
  call <- c(span("f()", "run"), code = "pkg::f()")
  expect_identical(
    error_codes(error_with(link, call)),
    c("a::b()", "pkg::create('a')", "pkg::f()")
  )
})

test_that("only calls of functions are code to run", {
  for (code in c("f()", "pkg::f(1, 'a')", "pkg:::f()", ".f()")) {
    expect_true(is_call_code(code))
  }
  for (text in c("Go", "click here", "Re-run", "f(); g()", "", "pkg::f")) {
    expect_false(is_call_code(text), info = text)
  }
})

test_that("an error sends the tokens of its links", {
  kernel <- hera::local_mock_kernel()
  local_mocked_bindings(
    error_data = function(cnd) error_with(span("f(1)", "run")),
    .package = "hera"
  )
  errors_on_uncaught(simpleError("no frontend"))
  expect_length(kernel$comms("r-jupyter.run"), 0L)

  kernel$frontend_announce(list("r-jupyter.run" = list(protocols = 1)))
  errors_on_uncaught(simpleError("oops"))
  comms <- kernel$comms("r-jupyter.run")
  expect_length(comms, 1L)
  sent <- kernel$sent(comms[[1]])
  expect_identical(vapply(sent, `[[`, "", "type"), c("open", "close"))
  link <- sent[[1]]$data$links[[2]]
  expect_identical(link$code, "f(1)")
  expect_true(link_is_ours("f(1)", link$token))
})

test_that("an error without code to run sends nothing", {
  kernel <- hera::local_mock_kernel()
  kernel$frontend_announce(list("r-jupyter.run" = list(protocols = 1)))
  errors_on_uncaught(simpleError("oops"))
  expect_length(kernel$comms("r-jupyter.run"), 0L)
})
