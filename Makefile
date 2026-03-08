.PHONY: all clean

all: main.pdf

# compile OCaml to a native executable
huffman_encoding: huffman_encoding.ml
	ocamlopt -o huffman_encoding huffman_encoding.ml

# compile LaTeX
main.pdf: main.tex huffman_encoding
	lualatex --shell-escape main.tex

clean:
	rm -f *.cmi *.cmo *.cmx *.o huffman_encoding
	rm -f *.aux *.log *.fls *.fdb_latexmk *.pdf *.synctex.gz