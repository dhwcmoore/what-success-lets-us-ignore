OCAMLC ?= ocamlc
OCAMLRUN ?= ocamlrun

.PHONY: check paper clean
check: _build/comparisons
	$(OCAMLRUN) _build/comparisons

_build/comparisons: vendor/checked.ml vendor/checked.mli comparisons.ml
	mkdir -p _build
	cp $^ _build/
	cd _build && $(OCAMLC) -o comparisons checked.mli checked.ml comparisons.ml

paper:
	mkdir -p _build
	pdflatex -halt-on-error -interaction=nonstopmode -output-directory=_build paper/note.tex
	pdflatex -halt-on-error -interaction=nonstopmode -output-directory=_build paper/note.tex

clean:
	rm -rf _build
