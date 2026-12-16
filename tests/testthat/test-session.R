# SPDX-License-Identifier: GPL-2.0-or-later
# Organization: MathOpenTools
# Copyright (c) 2026 Enrique Pérez Herrero

skip_if_not(gp_available(), "PARI/GP (gp) not found")

test_that("a session starts, reports its version and stops", {
  s <- gp_session()
  expect_s3_class(s, "gp_session")
  expect_true(gp_version(s) >= "2.15")
  expect_output(print(s), "gp")
  gp_stop(s)
  expect_error(gp("1 + 1", s), "stopped")
})

test_that("gp_run returns what gp prints", {
  s <- gp_session()
  on.exit(gp_stop(s))
  expect_equal(gp_run("print(6 * 7)", s), "42")
  gp_run("f(n) = n^2 + n + 41", s)
  expect_equal(as_r(gp("f(10)", s)), 151)
})

test_that("errors raise rpari_error and the session goes on", {
  s <- gp_session()
  on.exit(gp_stop(s))
  expect_error(gp("1/0", s), class = "rpari_error")
  expect_error(gp("factor(", s), class = "rpari_error")
  expect_error(gp_run("undefined_fun_xyz(1)", s), class = "rpari_error")
  err <- tryCatch(gp("1/0", s), rpari_error = identity)
  expect_match(conditionMessage(err), "PARI/GP error")
  expect_equal(as_r(gp("2 + 2", s)), 4)
})

test_that("a command past the timeout is interrupted", {
  s <- gp_session(timeout = 1)
  on.exit(gp_stop(s))
  expect_error(gp_run("while(1, )", s), "interrupted")
  if (.Platform$OS.type == "windows" && !gp_alive(s)) {
    skip("the interrupt (CTRL+BREAK) ends gp on Windows")
  }
  expect_equal(as_r(gp("3 * 3", s)), 9)
})

test_that("objects of a stopped session cannot be used", {
  s <- gp_session()
  x <- gp("5", s)
  gp_stop(s)
  expect_error(format(x), "stopped")
})

test_that("objects from different sessions cannot be mixed", {
  s1 <- gp_session()
  s2 <- gp_session()
  on.exit({
    gp_stop(s1)
    gp_stop(s2)
  })
  expect_error(gp("1", s1) + gp("2", s2), "different gp sessions")
})

test_that("collected objects free their gp variables", {
  s <- gp_session()
  on.exit(gp_stop(s))
  x <- gp("vector(1000, i, i)", s)
  name <- x$ref$name
  rm(x)
  gc()
  expect_true(name %in% s$pending)
  gp_run("print(1)", s)
  expect_length(s$pending, 0L)
  expect_equal(as_r(gp(name, s)), 0)
})

test_that("the default session is shared and restarts after gp_stop", {
  s <- gp_default()
  expect_identical(gp_default(), s)
  gp_stop()
  s2 <- gp_default()
  expect_false(identical(s, s2))
  expect_equal(as_r(gp("1 + 1")), 2)
})
