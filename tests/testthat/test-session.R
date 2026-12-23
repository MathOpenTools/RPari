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
  expect_error(gp("1 + 1", s), "stopped", class = "rpari_session_error")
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
  expect_match(err$gp_output, "impossible inverse", all = FALSE)
  expect_equal(as_r(gp("2 + 2", s)), 4)
})

test_that("a command past the timeout is interrupted", {
  s <- gp_session(timeout = 1)
  on.exit(gp_stop(s))
  err <- tryCatch(gp_run("while(1, )", s), rpari_timeout = identity)
  expect_match(conditionMessage(err), "interrupted")
  expect_equal(err$timeout, 1)
  # not an error of GP; a session error only if gp ended
  expect_false(inherits(err, "rpari_error"))
  expect_equal(inherits(err, "rpari_session_error"), !gp_alive(s))
  if (.Platform$OS.type == "windows" && !gp_alive(s)) {
    skip("the interrupt (CTRL+BREAK) ends gp on Windows")
  }
  expect_equal(as_r(gp("3 * 3", s)), 9)
})

test_that("objects of a stopped session cannot be used", {
  s <- gp_session()
  x <- gp("5", s)
  gp_stop(s)
  expect_error(format(x), "stopped", class = "rpari_session_error")
})

test_that("a gp that ends by itself raises rpari_session_error", {
  s <- gp_session()
  on.exit(gp_stop(s))
  expect_error(gp_run("quit", s), "ended", class = "rpari_session_error")
  expect_error(gp("1 + 1", s), class = "rpari_session_error")
})

test_that("a timeout that ends gp is a session error too", {
  s <- gp_session(timeout = 1)
  on.exit(gp_stop(s))
  local_mocked_bindings(read_until = function(...) NULL)
  err <- tryCatch(gp_run("1", s), rpari_session_error = identity)
  expect_s3_class(err, "rpari_timeout")
  expect_match(conditionMessage(err), "session stopped")
  expect_false(gp_alive(s))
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

test_that("each forked process has its own session", {
  skip_on_os("windows")
  pid <- gp_default()$proc$get_pid()
  x <- gp("7")
  forked <- parallel::mclapply(1:4, function(i) {
    list(
      value = as_r(pari_call("eulerphi", 100 + i)),
      pid = gp_default()$proc$get_pid(),
      parent = tryCatch(as_r(x), rpari_session_error = function(e) "stopped")
    )
  }, mc.cores = 2)
  expect_equal(vapply(forked, `[[`, 1, "value"), c(100, 32, 102, 48))
  expect_false(pid %in% vapply(forked, `[[`, 1L, "pid"))
  expect_equal(vapply(forked, `[[`, "", "parent"), rep("stopped", 4))
  # the session of the parent is untouched
  expect_equal(gp_default()$proc$get_pid(), pid)
  expect_equal(as_r(x), 7)
})

test_that("the default session is shared and restarts after gp_stop", {
  s <- gp_default()
  expect_identical(gp_default(), s)
  gp_stop()
  s2 <- gp_default()
  expect_false(identical(s, s2))
  expect_equal(as_r(gp("1 + 1")), 2)
})
