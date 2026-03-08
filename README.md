# OCaml-LaTeX Huffman Tree Generator

Generates Huffman trees from character frequencies using OCaml, rendered dynamically with LuaLaTeX and `forest`. The input should contain only letters and spaces.

## Prerequisites

To build and run this project, you will need:
* **OCaml**: Specifically `ocamlopt` to compile the native executable.
* **LaTeX Distribution**: A modern distribution like TeX Live or MiKTeX that includes `lualatex`.
* **LaTeX Packages**: `forest`, `luacode` (typically included in all modern TeX distributions).

## Building the Project

Run the following command in the root directory:

```bash
$ make
```

This will:
* Compile `huffman_encoding.ml` into a native executable.
* Run `lualatex` with the `--shell-escape` flag on `main.tex` to generate the PDF.

To clean up build artifacts:

```bash
$ make clean
```

## How it Works

The LaTeX file defines custom commands (`\huffmantree` and `\huffmanstep`) that execute a Lua script. This script runs the OCaml binary with the specified string, parses the output, and formats it directly into a `\begin{forest}...\end{forest}` environment.