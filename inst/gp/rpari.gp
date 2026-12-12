\\ SPDX-License-Identifier: GPL-2.0-or-later
\\ Copyright (c) 2026 Enrique Pérez Herrero
\\ Helpers loaded into every gp session started by rpari.
\\ rpari_ser(x) writes x as one line of JSON that R reads back: numbers
\\ as decimal strings, every other text as its character codes, so no
\\ value can break the JSON.

rpari_join(v) = {
  my(s = "");
  for (i = 1, #v, s = Str(s, if (i > 1, ",", ""), v[i]));
  s;
}

rpari_codes(s) = rpari_join(Vec(Vecsmall(Str(s))));

rpari_ser(x) = {
  my(t = type(x));
  if (t == "t_INT" || t == "t_FRAC",
    return(Str("{\"t\":\"", t, "\",\"v\":\"", x, "\"}")));
  if (t == "t_REAL",
    return(Str("{\"t\":\"t_REAL\",\"s\":[", rpari_codes(x), "]}")));
  if (t == "t_COMPLEX",
    return(Str("{\"t\":\"t_COMPLEX\",\"re\":", rpari_ser(real(x)),
               ",\"im\":", rpari_ser(imag(x)), "}")));
  if (t == "t_VEC" || t == "t_COL",
    return(Str("{\"t\":\"", t, "\",\"v\":[",
               rpari_join(apply(rpari_ser, x)), "]}")));
  if (t == "t_MAT",
    my(d = matsize(x), e = if (d[1] * d[2], concat(Vec(x)), []));
    return(Str("{\"t\":\"t_MAT\",\"nrow\":", d[1], ",\"ncol\":", d[2],
               ",\"v\":[", rpari_join(apply(rpari_ser, e)), "]}")));
  if (t == "t_STR",
    return(Str("{\"t\":\"t_STR\",\"s\":[", rpari_join(Vec(Vecsmall(x))),
               "]}")));
  Str("{\"t\":\"", t, "\",\"s\":[", rpari_codes(x), "]}");
}
