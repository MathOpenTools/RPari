# SPDX-License-Identifier: GPL-2.0-or-later
# Organization: MathOpenTools
# Copyright (c) 2026 Enrique Pérez Herrero

skip_if_not(gp_available(), "PARI/GP (gp) not found")

test_that("R values are written as GP code", {
  expect_equal(to_gp(5L), "5")
  expect_equal(to_gp(TRUE), "1")
  expect_equal(to_gp(c(1L, 2L, 3L)), "[1, 2, 3]")
  expect_equal(to_gp("x^2 + 1"), "x^2 + 1")
  expect_equal(to_gp(list(1L, "y")), "[1, y]")
  expect_equal(to_gp(matrix(1:4, 2, byrow = TRUE)), "[1, 2; 3, 4]")
  expect_equal(to_gp(matrix(0L, 0, 2)), "matrix(0, 2)")
  expect_warning(to_gp(2^60), "2\\^53")
  expect_equal(to_gp(2^52), "4503599627370496")
  expect_error(to_gp(NA), "NA")
  expect_error(to_gp(NULL), "NULL")
  expect_equal(gp_string("a \"b\" \\"), "\"a \\\"b\\\" \\\\\"")
})

test_that("as_r converts each PARI type", {
  expect_identical(as_r(gp("7")), 7L)
  expect_equal(as_r(gp("1.5")), 1.5)
  expect_equal(as_r(gp("[1, 2, 3]")), 1:3)
  expect_equal(as_r(gp("2 + 3*I")), complex(real = 2, imaginary = 3))
  expect_equal(as_r(gp("\"héllo\"")), "héllo")
  expect_equal(as_r(gp("[1, 2; 3, 4]")), matrix(1:4, 2, byrow = TRUE))
  expect_type(as_r(gp("x^2 + 1")), "character")
  expect_type(as_r(gp("[1, \"a\"]")), "list")
})

test_that("big integers follow the bigint rule", {
  x <- gp("2^100")
  expect_type(as_r(x, bigint = "character"), "character")
  expect_equal(
    as_r(x, bigint = "character"), "1267650600228229401496703205376"
  )
  expect_type(as_r(x, bigint = "double"), "double")
  skip_if_not_installed("gmp")
  expect_s3_class(as_r(x), "bigz")
  expect_s3_class(as_r(gp("2/3")), "bigq")
  big <- "123456789012345678901234567890"
  expect_equal(format(pari(gmp::as.bigz(big))), big)
})

test_that("vectors of integers keep the type of their largest entry", {
  expect_identical(as_r(gp("vector(5000, k, k)")), seq_len(5000L))
  expect_identical(as_r(gp("[1, 2^40]")), c(1, 2^40))
  expect_identical(as_r(gp("[1, 2]~"), bigint = "character"), c("1", "2"))
  expect_identical(as_r(gp("[1, 2; 3, 4]")), matrix(1:4, 2, byrow = TRUE))
  skip_if_not_installed("gmp")
  expect_identical(
    as_r(gp("[1, 2^70]")),
    gmp::as.bigz(c("1", "1180591620717411303424"))
  )
})

test_that("arithmetic and comparisons work on pari objects", {
  a <- pari(10)
  expect_equal(as_r(a + 5), 15)
  expect_equal(as_r(2 * a), 20)
  expect_equal(format(a / 4), "5/2")
  expect_equal(as_r(a^2), 100)
  expect_equal(as_r(a %% 3), 1)
  expect_equal(as_r(a %/% 3), 3)
  expect_equal(as_r(-a), -10)
  expect_true(a > 3)
  expect_false(a == 3)
  expect_equal(as_r(sqrt(pari(16))), 4)
  expect_equal(as_r(abs(pari(-3))), 3)
})

test_that("indexing and length follow GP", {
  v <- gp("primes(10)")
  expect_equal(pari_length(v), 10)
  expect_equal(as_r(v[4]), 7)
  m <- gp("[1, 2; 3, 4]")
  expect_equal(as_r(m[2, 1]), 3)
  expect_error(v[1:2], "single positions")
  expect_equal(as.numeric(v[1]), 2)
  expect_equal(as.character(gp("x + 1")), "x + 1")
})

test_that("fractions come back as one bigq vector or matrix", {
  skip_if_not_installed("gmp")
  expect_equal(as_r(gp("[1/2, -1/3]")), gmp::as.bigq(c("1/2", "-1/3")))
  expect_equal(as_r(gp("[1/2, 3, 2^70]~")), gmp::as.bigq(c(
    "1/2", "3", "1180591620717411303424"
  )))
  m <- as_r(gp("[1/2, 1; 3, 2/3]"))
  expect_s3_class(m, "bigq")
  expect_equal(dim(m), c(2L, 2L))
  expect_equal(as.character(pari(m)), "[1/2, 1; 3, 2/3]")
  # with a real or a polynomial among them, they stay in a list
  expect_type(as_r(gp("[1/2, 2.5]")), "list")
  expect_type(as_r(gp("[1/2, x]")), "list")
})

test_that("fractions follow the bigint rule", {
  x <- gp("[1/2, 3]")
  expect_equal(as_r(x, bigint = "character"), c("1/2", "3"))
  expect_equal(as_r(x, bigint = "double"), c(0.5, 3))
  expect_equal(as.numeric(gp("[1/2, 1; 3, 1/4]")), c(0.5, 3, 1, 0.25))
  local_mocked_bindings(has_gmp = function() FALSE)
  expect_equal(as_r(x), c("1/2", "3"))
  expect_equal(as_r(x, bigint = "double"), c(0.5, 3))
})

test_that("a number too large for a double gives a warning", {
  overflow <- function(expr, value, ...) {
    expect_warning(x <- as_r(gp(expr), ...), "too large for an R double")
    expect_equal(x, value)
  }
  overflow("1e400", Inf)
  overflow("-1e400", -Inf)
  overflow("[1.5, 1e400]", c(1.5, Inf))
  overflow("10^400", Inf, bigint = "double")
  overflow("[1, -10^400]", c(1, -Inf), bigint = "double")
  overflow("10^400 / 3", Inf, bigint = "double")
  expect_no_warning(as_r(gp("1.7e308")))
  expect_no_warning(as_r(gp("10^400")))
  expect_no_warning(as_r(gp("[1, 10^400]")))
  expect_true(as_r(gp("10^400 + 1")) > 0 && gp("1e400") > gp("1e399"))
})

test_that("a fraction of huge terms has its double value", {
  skip_if_not_installed("gmp")
  expect_equal(as.numeric(gp("10^400 / (10^400 + 1)")), 1)
  expect_equal(as.numeric(gp("[1/10^400, 1/2]")), c(0, 0.5))
})

test_that("gmp matrices keep their dimensions in PARI", {
  skip_if_not_installed("gmp")
  z <- gmp::matrix.bigz(gmp::as.bigz(2)^(70:73), 2, 2)
  expect_equal(as_r(pari(z)), z)
  q <- gmp::matrix.bigq(gmp::as.bigq(1:3, 7), 1, 3)
  expect_equal(as_r(pari(q)), q)
})

test_that("a matrix with one row is a matrix in PARI", {
  for (m in list(matrix(1:3, 1), matrix(5L, 1, 1), matrix(c(0.5, 2), 1))) {
    expect_equal(as_r(pari_call("type", m)), "t_MAT")
    expect_equal(as_r(pari(m)), m)
  }
  expect_equal(as_r(pari(matrix(1:3, 3))), matrix(1:3, 3))
})

test_that("a NULL argument leaves its place empty", {
  code <- function(...) call_code("f", ..., session = NULL)
  expect_equal(code(), "f()")
  expect_equal(code(NULL), "f()")
  expect_equal(code(1, NULL, NULL), "f(1)")
  expect_equal(code(1, NULL, 4), "f(1, , 4)")
  expect_equal(code(NULL, 2, NULL), "f(, 2)")
  expect_equal(code(1, NULL, NULL, 4), "f(1, , , 4)")
})

test_that("pari_call keeps the place of the arguments after a NULL", {
  expect_equal(as_r(pari_call("vecsort", c(3, 1, 2), NULL, 4)), c(3, 2, 1))
  expect_equal(as_r(P$vecsort(c(3, 1, 2), NULL, 4)), c(3, 2, 1))
  gp_run("rpari_test(a, b = 7, c = 0) = [a, b, c]")
  expect_equal(as_r(pari_call("rpari_test", 1, NULL, 3)), c(1, 7, 3))
  gp_run("kill(rpari_test)")
})

test_that("pari_call builds the call and drops NULL arguments", {
  expect_equal(as_r(pari_call("binomial", 6, 2)), 15)
  expect_equal(as_r(pari_call("sigma", 12, NULL)), 28)
  expect_error(pari_call("bad name", 1))
})

test_that("round() and log() take their second argument", {
  x <- gp("314159/100000")
  expect_equal(format(round(x, 2)), "157/50")
  expect_equal(format(round(x, digits = 2)), "157/50")
  expect_equal(format(round(x)), "3")
  expect_equal(format(round(gp("1234"), -2)), "1200")
  expect_equal(as.numeric(round(gp("3.14159"), 2)), 3.14)
  r <- round(gp("3.14159"), 2)
  expect_equal(format(pari_call("type", r)), "t_REAL")
  expect_equal(as.numeric(log(gp("1000"), base = 10)), 3)
  expect_equal(as.numeric(log(gp("8"), 2)), 3)
  expect_error(round(x, 1.5), "whole number")
  expect_error(trunc(x, 2), "only x")
  expect_error(round(x, foo = 2), "only x")
})

test_that("pari() checks a session given explicitly", {
  s <- gp_session()
  on.exit(gp_stop(s))
  x <- gp("7")
  expect_identical(pari(x), x)
  expect_identical(pari(x, session = gp_default()), x)
  expect_error(pari(x, session = s), "different gp sessions")
})
