click <- function(kernel, ...) {
  comm <- kernel$frontend_open("r-jupyter.run", list(...))
  sent <- kernel$sent(comm)
  expect_length(sent, 1L)
  expect_identical(sent[[1]]$type, "close")
  sent[[1]]$data
}

test_that("a link of this session runs", {
  kernel <- hera::local_mock_kernel()
  frontend_start()
  token <- link_token("f()")
  expect_identical(
    click(kernel, version = 1, code = "f()", token = token),
    list(run = TRUE)
  )
})

test_that("other links don't", {
  kernel <- hera::local_mock_kernel()
  frontend_start()
  token <- link_token("f()")
  refused <- list(run = FALSE, reason = "unknown-link")
  expect_identical(
    click(kernel, version = 1, code = "g()", token = token),
    refused
  )
  expect_identical(
    click(kernel, version = 1, code = "f()", token = "saved"),
    refused
  )
  expect_identical(click(kernel, version = 1, code = "f()"), refused)
})

test_that("a version R doesn't speak doesn't run", {
  kernel <- hera::local_mock_kernel()
  frontend_start()
  answer <- click(
    kernel,
    version = 2,
    code = "f()",
    token = link_token("f()")
  )
  expect_false(answer$run)
  expect_identical(answer$reason, "unsupported-version")
  expect_equal(unlist(answer$versions), 1)
  expect_false(click(kernel, code = "f()")$run)
})

test_that("the package loads outside a kernel", {
  hera::local_mock_kernel(capabilities = character())
  expect_false(frontend_start())
})
