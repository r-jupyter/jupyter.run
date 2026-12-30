test_that("a session knows the links it made", {
  token <- link_token("f(1)")
  expect_true(link_is_ours("f(1)", token))
  expect_false(link_is_ours("f(2)", token))
  expect_false(link_is_ours("f(1)", "another"))
  expect_false(link_is_ours("f(1)", ""))
  expect_false(link_is_ours("f(1)", NULL))
  expect_false(link_is_ours(NULL, token))
  expect_false(link_is_ours(NULL, "another"))
})

test_that("the same code has the same token, and other code another", {
  expect_identical(link_token("same()"), link_token("same()"))
  expect_false(link_token("same()") == link_token("other()"))
})

test_that("another session doesn't know them", {
  token <- link_token("f(1)")
  links_reset()
  expect_false(link_is_ours("f(1)", token))
  expect_false(link_token("f(1)") == token)
})

test_that("tokens leave R's random numbers alone", {
  set.seed(1)
  before <- .Random.seed
  links_reset()
  link_token("random()")
  expect_identical(.Random.seed, before)
})
