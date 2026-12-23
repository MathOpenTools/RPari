# SPDX-License-Identifier: GPL-2.0-or-later
# Organization: MathOpenTools
# Copyright (c) 2026 Enrique Pérez Herrero
# A persistent gp process driven through pipes. gp writes its errors to
# the same stream as its output (stderr is merged), so the order is kept:
# every command is followed, on a line of its own, by a unique marker,
# and the lines before the marker are the answer. An error makes gp drop
# the rest of its line, which is why the marker never shares it.

.rpari <- new.env(parent = emptyenv())

#' Locate the gp program
#'
#' The `rpari.gp` option, then the `RPARI_GP` environment variable, then
#' `gp` on the `PATH`.
#'
#' @return The path to `gp`, or `""` when it is not found.
#' @noRd
gp_path <- function() {
  path <- getOption("rpari.gp", Sys.getenv("RPARI_GP", ""))
  if (!nzchar(path)) path <- Sys.which("gp")
  unname(path)
}

#' Is PARI/GP available?
#'
#' @return `TRUE` when the `gp` program can be found (option `rpari.gp`,
#'   environment variable `RPARI_GP` or the `PATH`).
#' @export
#' @examples
#' gp_available()
gp_available <- function() nzchar(gp_path())

#' Start a gp session
#'
#' Starts the PARI/GP calculator `gp` as a background process that stays
#' open, so that values computed in one call are still there in the next.
#' Most users never call this: the first call to [gp()] or any `pari_*`
#' function starts a default session (see [gp_default()]).
#'
#' @param parisize Initial size of the PARI stack, in bytes.
#' @param parisizemax Size the stack may grow to, in bytes.
#' @param timeout Seconds to wait for each command; a longer computation
#'   is interrupted and raises an error of class `rpari_timeout`. The
#'   session stays usable, except where the interrupt ends `gp` (Windows
#'   sends CTRL+BREAK): then it stops, and [gp_default()] starts a new one.
#' @param path Path to the `gp` program.
#' @return A `gp_session` object.
#' @seealso [gp_stop()], [gp_default()]
#' @export
#' @examples
#' if (gp_available()) {
#'   s <- gp_session()
#'   gp("2^64 + 1", session = s)
#'   gp_stop(s)
#' }
gp_session <- function(parisize = 8e6, parisizemax = 1e9, timeout = 60,
                       path = gp_path()) {
  if (!nzchar(path)) {
    stop(
      "PARI/GP not found: install it or set option 'rpari.gp' ",
      "to the path of the gp program",
      call. = FALSE
    )
  }
  args <- c(
    "-q", "-f", "-s", format(parisize, scientific = FALSE),
    "-D", paste0("parisizemax=", format(parisizemax, scientific = FALSE)),
    "-D", "colors=no", "-D", "breakloop=0", "-D", "debugmem=0"
  )
  session <- new.env(parent = emptyenv())
  session$proc <- processx::process$new(
    path, args,
    stdin = "|", stdout = "|", stderr = "2>&1", cleanup = TRUE
  )
  session$path <- path
  session$timeout <- timeout
  session$counter <- 0L
  session$pending <- character()
  session$generation <- paste(Sys.getpid(), session$proc$get_pid(),
    format(Sys.time(), "%H%M%OS6"),
    sep = "-"
  )
  class(session) <- "gp_session"
  helpers <- system.file("gp", "rpari.gp", package = "rpari")
  gp_lines(session, sprintf(
    "read(\"%s\");",
    normalizePath(helpers, winslash = "/")
  ))
  session
}

#' The default gp session
#'
#' Returns the session used when no `session` argument is given,
#' starting it (or restarting it, if it has stopped) when needed.
#'
#' @return A `gp_session` object.
#' @export
#' @examples
#' if (gp_available()) gp_default()
gp_default <- function() {
  s <- .rpari$default
  if (is.null(s) || !gp_alive(s)) {
    s <- gp_session()
    .rpari$default <- s
  }
  s
}

#' Stop a gp session
#'
#' Ends the `gp` process. PARI objects that belong to the session can no
#' longer be used.
#'
#' @param session A `gp_session`; the default session if missing.
#' @return `NULL`, invisibly.
#' @export
#' @examples
#' if (gp_available()) {
#'   s <- gp_session()
#'   gp_stop(s)
#' }
gp_stop <- function(session = .rpari$default) {
  if (!is.null(session) && session$proc$is_alive()) session$proc$kill()
  if (identical(session, .rpari$default)) .rpari$default <- NULL
  invisible(NULL)
}

gp_alive <- function(session) {
  inherits(session, "gp_session") && session$proc$is_alive()
}

#' @export
print.gp_session <- function(x, ...) {
  state <- if (gp_alive(x)) "running" else "stopped"
  cat("<gp_session> ", x$path, " (", state, ")\n", sep = "")
  invisible(x)
}

#' Send code to gp and return the lines it prints
#'
#' Frees the gp variables of PARI objects that R has garbage-collected,
#' sends `code` and a marker line, and reads until the marker. Lines
#' starting with `***` are PARI errors: they become an R error of class
#' `rpari_error`. A command that runs past the session timeout is
#' interrupted (SIGINT), which leaves the session usable.
#'
#' @param session A `gp_session`.
#' @param code GP code, one line (several only inside braces).
#' @return The lines printed by gp, without the error lines.
#' @noRd
gp_lines <- function(session, code) {
  if (!gp_alive(session)) {
    stop_session("the gp session has stopped")
  }
  session$counter <- session$counter + 1L
  marker <- sprintf("<<rpari:%d>>", session$counter)
  free <- session$pending
  session$pending <- character()
  input <- c(
    if (length(free)) paste0(free, " = 0;", collapse = " "),
    code,
    sprintf("print(\"%s\");", marker)
  )
  session$proc$write_input(paste0(paste(input, collapse = "\n"), "\n"))
  out <- read_until(session, marker, session$timeout)
  if (is.null(out)) {
    session$proc$interrupt()
    marker2 <- sprintf("<<rpari:%d:int>>", session$counter)
    alive <- tryCatch(
      {
        session$proc$write_input(sprintf("print(\"%s\");\n", marker2))
        !is.null(read_until(session, marker2, 10))
      },
      error = function(e) FALSE
    )
    if (!alive) gp_stop(session)
    stop(errorCondition(
      sprintf(
        "PARI/GP: no answer after %s s; the command was interrupted%s",
        session$timeout, if (alive) "" else " and the gp session stopped"
      ),
      class = c("rpari_timeout", if (!alive) "rpari_session_error"),
      timeout = session$timeout
    ))
  }
  is_err <- grepl("^\\s*\\*\\*\\*", out)
  if (any(is_err)) {
    text <- sub("^\\s*\\*\\*\\*\\s*", "", out[is_err])
    stop(errorCondition(
      paste("PARI/GP error:", text[length(text)]),
      class = "rpari_error", gp_output = text
    ))
  }
  out
}

# The session is of no use any more.
stop_session <- function(...) {
  stop(errorCondition(paste0(...), class = "rpari_session_error"))
}

read_until <- function(session, marker, timeout) {
  proc <- session$proc
  out <- character()
  deadline <- proc.time()[[3L]] + timeout
  repeat {
    left <- deadline - proc.time()[[3L]]
    if (left <= 0) {
      return(NULL)
    }
    state <- proc$poll_io(as.integer(min(left, 1) * 1000))
    # gp for Windows ends its lines with \r\n
    new <- sub("\r$", "", proc$read_output_lines())
    hit <- match(marker, new)
    if (!is.na(hit)) {
      return(c(out, new[seq_len(hit - 1L)]))
    }
    out <- c(out, new)
    # processx says "ready", not "closed", once gp has ended
    if (state[["output"]] == "closed" || !proc$is_incomplete_output()) {
      stop_session("the gp process has ended: ", paste(out, collapse = "\n"))
    }
  }
}

#' Run GP code
#'
#' Runs one or more GP statements, for example a function definition, and
#' returns what they print. Use [gp()] to evaluate an expression and keep
#' its value.
#'
#' @param code GP code. Several lines are sent as they are, so statements
#'   that span lines must be inside braces, as in a GP script.
#' @param session A `gp_session`.
#' @return The lines printed by gp, invisibly.
#' @export
#' @examples
#' if (gp_available()) {
#'   gp_run("f(n) = n^2 + n + 41")
#'   gp("vector(5, n, f(n))")
#' }
gp_run <- function(code, session = gp_default()) {
  invisible(gp_lines(session, paste(code, collapse = "\n")))
}

#' PARI/GP version
#'
#' @param session A `gp_session`.
#' @return The version of PARI/GP used by the session, as a
#'   [numeric_version].
#' @export
#' @examples
#' if (gp_available()) gp_version()
gp_version <- function(session = gp_default()) {
  v <- gp_lines(session, paste0(
    "print(Str(version()[1], \".\", version()[2], \".\", ",
    "version()[3]))"
  ))
  numeric_version(v[length(v)])
}
