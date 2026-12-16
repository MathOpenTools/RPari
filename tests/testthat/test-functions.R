# SPDX-License-Identifier: GPL-2.0-or-later
# Organization: MathOpenTools
# Copyright (c) 2026 Enrique Pérez Herrero

skip_if_not(gp_available(), "PARI/GP (gp) not found")

test_that("P calls any GP function by name", {
  expect_equal(
    format(P$factor("2^64 + 1")), "[274177, 1; 67280421310721, 1]"
  )
  expect_equal(format(P$znprimroot(23)), "Mod(5, 23)")
  expect_equal(as_r(P[["eulerphi"]](1000)), 400)
  ell <- P$ellinit(c(0, 0, 1, -1, 0))
  expect_equal(as_r(P$ellanalyticrank(ell))[[1]], 1)
  expect_error(P$no_such_gp_function(1), class = "rpari_error")
  expect_error(P[["bad name"]], "not a GP function name")
})

test_that("P works with another session", {
  s <- gp_session()
  on.exit(gp_stop(s))
  x <- P$nextprime(100, session = s)
  expect_identical(pari_session(x), s)
})

test_that("pari_functions lists the GP library", {
  secs <- pari_sections()
  if (!nrow(secs)) print(gp_help_text("? *"))
  expect_s3_class(secs, "data.frame")
  expect_true(any(grepl("ELLIPTIC", secs$title)))
  f <- pari_functions()
  expect_gt(length(f), 1000)
  expect_true(all(c("factor", "isprime", "ellinit", "mfinit") %in% f))
  ell <- pari_functions(section = "elliptic")
  expect_true("ellinit" %in% ell)
  expect_false("mfinit" %in% ell)
  num <- secs$number[grepl("ELLIPTIC", secs$title)]
  expect_identical(pari_functions(section = num), ell)
  expect_true("ellap" %in% utils::.DollarNames(P, "^ella"))
})

test_that("pari_help shows gp's help", {
  h <- pari_help("eulerphi")
  expect_s3_class(h, "pari_help")
  expect_match(h, "totient")
  expect_output(print(h), "eulerphi")
  expect_output(print(P$eulerphi), "GP function eulerphi")
  expect_output(print(P), "P\\$factor")
  expect_error(pari_help("a b"), "not a GP function name")
})

test_that("the function lists belong to one gp", {
  pari_sections()
  key <- .rpari$functions_key
  expect_false(is.null(.rpari$sections))
  .rpari$functions_key <- "another gp"
  check_function_cache()
  expect_null(.rpari$sections)
  expect_identical(.rpari$functions_key, key)
})
