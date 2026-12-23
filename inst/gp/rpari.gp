\\ SPDX-License-Identifier: GPL-2.0-or-later
\\ Organization: MathOpenTools
\\ Copyright (c) 2026 Enrique Pérez Herrero
\\ Helpers loaded into every gp session started by rpari.
\\ rpari_ser(x) writes x as one line of JSON that R reads back: numbers
\\ as decimal strings, every other text as its character codes, so no
\\ value can break the JSON.

\\ strjoin, not Str in a loop: the loop copies the string each time
\\ and a 10^4 vector took 3 s. strjoin itself is fast on strings
\\ only: given 10^5 numbers it took 8 s, so they are made strings
\\ first (bench/bench.R, 2026-12-13).
rpari_join(v) = strjoin(apply(y -> Str(y), v), ",");

rpari_codes(s) = rpari_join(Vec(Vecsmall(Str(s))));

\\ The entries of a vector or matrix: integers, reals or fractions (with
\\ or without integers) all in one string ("ints", "reals", "fracs"),
\\ which R splits in one step; anything else one JSON value each ("v").
rpari_flat(e) = {
  if (#e && #select(y -> type(y) != "t_INT", e) == 0,
    return(Str(",\"ints\":\"", rpari_join(e), "\"")));
  if (#e && #select(y -> type(y) != "t_REAL", e) == 0,
    return(Str(",\"reals\":\"", rpari_join(e), "\"")));
  if (#e && #select(y -> type(y) != "t_INT" && type(y) != "t_FRAC", e) == 0,
    return(Str(",\"fracs\":\"", rpari_join(e), "\"")));
  Str(",\"v\":[", rpari_join(apply(rpari_ser, e)), "]");
}

rpari_ser(x) = {
  my(t = type(x));
  if (t == "t_INT" || t == "t_FRAC",
    return(Str("{\"t\":\"", t, "\",\"v\":\"", x, "\"}")));
  if (t == "t_REAL",
    return(Str("{\"t\":\"t_REAL\",\"v\":\"", x, "\"}")));
  if (t == "t_COMPLEX",
    return(Str("{\"t\":\"t_COMPLEX\",\"re\":", rpari_ser(real(x)),
               ",\"im\":", rpari_ser(imag(x)), "}")));
  if (t == "t_VEC" || t == "t_COL",
    return(Str("{\"t\":\"", t, "\"", rpari_flat(x), "}")));
  if (t == "t_MAT",
    my(d = matsize(x), e = if (d[1] * d[2], concat(Vec(x)), []));
    return(Str("{\"t\":\"t_MAT\",\"nrow\":", d[1], ",\"ncol\":", d[2],
               rpari_flat(e), "}")));
  if (t == "t_STR",
    return(Str("{\"t\":\"t_STR\",\"s\":[", rpari_join(Vec(Vecsmall(x))),
               "]}")));
  Str("{\"t\":\"", t, "\",\"s\":[", rpari_codes(x), "]}");
}
