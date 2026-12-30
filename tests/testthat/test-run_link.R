announce <- function(kernel, protocols = 1) {
  kernel$frontend_announce(list("r-jupyter.run" = list(protocols = protocols)))
}

test_that("run_link() is a link where a frontend handles it", {
  kernel <- hera::local_mock_kernel()
  announce(kernel)
  token <- link_token("rlang::last_trace()")
  expect_identical(
    as.character(run_link("rlang::last_trace()")),
    paste0(
      '<a href="x-r-run:rlang::last_trace()#',
      token,
      '" title="rlang::last_trace()"><code>rlang::last_trace()</code></a>'
    )
  )
  expect_match(
    as.character(run_link("f()", text = "Go & see")),
    '" title="f()">Go &amp; see</a>',
    fixed = TRUE
  )
})

test_that("run_link() is code elsewhere", {
  html <- "<code>f()</code>"
  expect_identical(as.character(run_link("f()")), html)
  kernel <- hera::local_mock_kernel()
  expect_identical(as.character(run_link("f()")), html)
  announce(kernel, protocols = 99)
  expect_identical(as.character(run_link("f()")), html)
  expect_identical(
    as.character(run_link("f()", text = "Go")),
    "Go (<code>f()</code>)"
  )
})

test_that("the code is escaped in HTML", {
  kernel <- hera::local_mock_kernel()
  announce(kernel)
  html <- as.character(run_link('f("<b>", x && y)\ng()'))
  expect_match(
    html,
    'href="x-r-run:f(&quot;&lt;b&gt;&quot;, x &amp;&amp; y)&#10;g()#',
    fixed = TRUE
  )
  expect_no_match(html, "<b>", fixed = TRUE)
})

test_that("a link shows in a notebook", {
  kernel <- hera::local_mock_kernel()
  announce(kernel)
  bundle <- hera::mime_bundle(run_link("f()", text = "Go"))
  expect_identical(bundle$data[["text/plain"]], "Go (f())")
  expect_match(bundle$data[["text/html"]], "^<a href=\"x-r-run:f\\(\\)#")
})

test_that("a link prints as its text", {
  expect_output(print(run_link("f()")), "^f\\(\\)$")
})

test_that("run_link() wants valid code", {
  expect_error(run_link("f("), "valid R code")
  expect_error(run_link("# nothing"), "code to run")
  expect_error(run_link(""), "non-empty string")
  expect_error(run_link(1), "non-empty string")
  expect_error(run_link("f()", text = NA_character_), "non-empty string")
})
