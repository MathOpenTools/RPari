# SPDX-License-Identifier: GPL-2.0-or-later
# Organization: MathOpenTools
# Copyright (c) 2026 Enrique Pérez Herrero
#
# Performance of rpari: what each call costs beyond the time gp itself
# spends computing. Run from the package folder, after installing it:
#   Rscript bench/bench.R [quick]
# Prints one table (seconds) and writes bench/results-<date>.csv.

suppressPackageStartupMessages(library(rpari))
quick <- identical(commandArgs(TRUE), "quick")
stopifnot(gp_available())

rows <- list()
note <- function(group, case, n, secs, gp_secs = NA_real_) {
  rows[[length(rows) + 1L]] <<- data.frame(
    group = group, case = case, n = n, total = secs,
    per_call = secs / max(n, 1), gp = gp_secs
  )
  cat(sprintf(
    "%-10s %-34s n=%-8s %9.4f s  %10.2f us/call%s\n",
    group, case, format(n), secs, 1e6 * secs / max(n, 1),
    if (is.na(gp_secs)) "" else sprintf("  (gp %.4f s)", gp_secs)
  ))
}
timed <- function(expr) {
  gc(FALSE)
  t <- proc.time()[["elapsed"]]
  force(expr)
  proc.time()[["elapsed"]] - t
}
# time gp spends on code, measured inside gp (ms -> s)
gp_time <- function(code, s) {
  out <- gp_run(sprintf(
    "rpari_t0 = getabstime(); %s; print(getabstime() - rpari_t0);",
    code
  ), session = s)
  as.numeric(out[length(out)]) / 1000
}

# 1. Session start --------------------------------------------------------
note("start", "gp_session() + helpers", 1, timed(s <- gp_session()))
gp_stop(s)
s <- gp_session()

# 2. Round trip of a call that does nothing -------------------------------
n <- if (quick) 200 else 2000
note("latency", "gp_run(\"1;\")", n,
  timed(for (i in seq_len(n)) gp_run("1;", session = s)))
note("latency", "gp(\"1\") (new object)", n,
  timed(for (i in seq_len(n)) gp("1", session = s)))
x <- gp("12345", session = s)
note("latency", "as_r(small integer)", n,
  timed(for (i in seq_len(n)) as_r(x)))
note("latency", "pari_isprime(1e9 + 7)", n,
  timed(for (i in seq_len(n)) pari_isprime(1e9 + 7, session = s)))
note("latency", "P$eulerphi(1000)", n,
  timed(for (i in seq_len(n)) P$eulerphi(1000, session = s)))
note("latency", "x + 1 (Ops)", n,
  timed(for (i in seq_len(n)) x + 1))

# 3. Heavy computation: overhead should vanish ---------------------------
code <- "sum(k = 1, 3*10^6, eulerphi(k) % 7)"
g <- gp_time(code, s)
note("compute", "eulerphi sum (gp only)", 1, g, g)
note("compute", "eulerphi sum via gp() + as_r", 1,
  timed(as_r(gp(code, session = s))), g)

# 4. Moving results to R --------------------------------------------------
sizes <- if (quick) c(1e3, 1e4) else c(1e3, 1e4, 5e4, 1e5)
for (m in sizes) {
  v <- gp(sprintf("vector(%d, k, k)", m), session = s)
  ser <- gp_time(sprintf("rpari_ser(%s)", rpari:::pari_name(v)), s)
  note("transfer", sprintf("as_r(vector of %d ints)", m), m,
    timed(as_r(v)), ser)
  note("transfer", sprintf("print vector of %d ints", m), m,
    timed(gp_run(sprintf("print(vector(%d, k, k));", m), session = s)))
}
big <- gp("2^200000", session = s)
note("transfer", "as_r(2^200000) (60206 digits)", 1, timed(as_r(big)))
mat <- gp("matrix(200, 200, i, j, i + j)", session = s)
note("transfer", "as_r(200x200 matrix)", 40000, timed(as_r(mat)))
re <- gp("vector(2000, k, sqrt(k))", session = s)
note("transfer", "as_r(2000 reals)", 2000, timed(as_r(re)))

# 5. Many objects and their release ---------------------------------------
m <- if (quick) 1000 else 10000
objs <- NULL
note("objects", sprintf("create %d objects", m), m,
  timed(objs <- lapply(seq_len(m), function(i) gp("1", session = s))))
rm(objs)
invisible(gc())
note("objects", sprintf("next call frees %d", m), 1,
  timed(gp_run("1;", session = s)))

# 6. Timeout: how soon a long command is stopped --------------------------
st <- gp_session(timeout = 1)
note("timeout", "interrupt after 1 s", 1, timed(try(
  gp_run("for(k = 1, 10^12, 1);", session = st), silent = TRUE
)))
note("timeout", "session usable afterwards", 1,
  timed(stopifnot(as_r(gp("2 + 2", session = st)) == 4)))
gp_stop(st)
gp_stop(s)

res <- do.call(rbind, rows)
out <- file.path("bench", sprintf("results-%s.csv", Sys.Date()))
utils::write.csv(res, out, row.names = FALSE)
cat("\nWritten:", out, "\n")
