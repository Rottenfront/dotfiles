Neovim SystemVerilog support uses slang-server for completion, navigation, and
diagnostics, Verible for formatting, and the `systemverilog` Tree-sitter parser
for both Verilog and SystemVerilog buffers.

Apply the NixOS configuration to install `slang-server`, `verible`, and
`tree-sitter`. The existing C toolchain, curl, and tar are also needed to install
parsers. Restart Neovim afterward. Parser installation runs asynchronously on
startup; `:TSUpdate` updates existing parsers. Use `:checkhealth vim.lsp` and
`:ConformInfo` to inspect server attachment and formatter availability.

Keys:

- `<leader>ld`: go to definition.
- `<leader>le`: show the diagnostic under the cursor.
- `<leader>lf`: format through Conform (also runs on save).
- `<leader>lv`: run project Verilator lint in an HDL buffer.
- `:cnext` / `:cprevious`: navigate lint results.

For project linting, create `verilator.f` at the project root, with the same
sources, include directories, defines, and top module as your build. For example:

```text
+incdir+rtl/include
+define+SIMULATION
--top-module top
rtl/types_pkg.sv
rtl/counter.sv
rtl/top.sv
```

`:SVLint` searches upward from the current file for `verilator.f` and runs
Verilator asynchronously from that directory. `:SVLint path/to/other.f` selects
an explicit file list; relative paths inside it are resolved from its directory.
Save edited HDL files before linting: Verilator reads from disk. Add simulator
options such as `--timing` to the file list when your design requires them.

Configure slang-server separately through the project's `.slang/server.json`.
For example, with a slang-compatible source/flag file called `slang.f`:

```json
{
  "flags": "-f slang.f",
  "incdirs": ["rtl/include"],
  "index": [{ "dirs": ["rtl", "tb"] }]
}
```

Keep its sources and defines consistent with the simulation build. Verilator
and slang accept different tool-specific options, so use separate flag files
where necessary. See the [slang-server configuration documentation](https://hudson-trading.github.io/slang-server/start/config/).

Tree-sitter highlighting and indentation use the current plugin API; the old
`incremental_selection` module is no longer available in this version.
