# Checked Answerability dependency

The unmodified `checked.ml` and `checked.mli` are from [Checked Answerability at commit 75c6b4046242c42b162416ab2bb8566ed68d80a2](https://github.com/dhwcmoore/checked-answerability/tree/75c6b4046242c42b162416ab2bb8566ed68d80a2/ocaml/extracted), copyright Duston Moore, under Apache 2.0. See the accompanying LICENSE and NOTICE.

The comparisons call the generic extracted `check` function. Its metatheory is in the pinned repository's `theories/Answerability.v`. The cases and agreement checks in this repository are OCaml definitions. The generic proofs apply relative to equality and coverage of the declared model.
