# SPDX-License-Identifier: GPL-2.0-or-later
# Organization: MathOpenTools
# Copyright (c) 2026 Enrique Pérez Herrero

skip_if_not(gp_available(), "PARI/GP (gp) not found")

test_that("arithmetic functions return the known values", {
  expect_equal(as_r(pari_eulerphi(1000)), 400)
  expect_equal(as_r(pari_primes(5)), c(2, 3, 5, 7, 11))
  expect_equal(as_r(pari_divisors(28)), c(1, 2, 4, 7, 14, 28))
  expect_equal(as_r(pari_primepi(1e6)), 78498)
  expect_equal(as_r(pari_nextprime(100)), 101)
  expect_equal(as_r(pari_precprime(100)), 97)
  expect_equal(as_r(pari_prime(10)), 29)
  expect_equal(as_r(pari_sigma(12)), 28)
  expect_equal(as_r(pari_sigma(12, 2)), 210)
  expect_equal(as_r(pari_numdiv(12)), 6)
  expect_equal(as_r(pari_moebius(30)), -1)
  expect_equal(as_r(pari_omega(360)), 3)
  expect_equal(as_r(pari_bigomega(360)), 6)
  expect_equal(as_r(pari_core(48)), 3)
  expect_equal(as_r(pari_gcd(12, 18)), 6)
  expect_equal(as_r(pari_lcm(12, 18)), 36)
  expect_equal(as_r(pari_binomial(10, 3)), 120)
})

test_that("predicates return R logicals", {
  expect_identical(pari_isprime("2^61 - 1"), TRUE)
  expect_identical(pari_isprime(91), FALSE)
  expect_identical(pari_ispseudoprime(97), TRUE)
  expect_identical(pari_issquarefree(12), FALSE)
})

test_that("exact results survive beyond doubles", {
  expect_equal(
    format(pari_factor("2^64 + 1")), "[274177, 1; 67280421310721, 1]"
  )
  expect_equal(format(pari_factor(1000, 5)), "[2, 3; 5, 3]")
  expect_equal(format(pari_fibonacci(100)), "354224848179261915075")
  expect_equal(format(pari_bernfrac(10)), "5/66")
})

test_that("polcyclo takes an optional variable", {
  expect_equal(format(pari_polcyclo(12)), "x^4 - x^2 + 1")
  expect_equal(format(pari_polcyclo(6, "y")), "y^2 - y + 1")
})
