# AIL — AI Language

**AIL** (*AI Language*) is a general-purpose, Ruby-inspired programming language targeting [**MLWSVM**](https://github.com/msharpe248/mlws-vm) (`0.30.1`), designed from the ground up with first-class inference-side AI primitives: typed `schema`s, VM-sandboxed `tool`s, programmable `guard`s, scoped `within budget(...)` deadlines, append-only multi-view `Context`s, long-term episodic `Memory`, multimodal `images:`, System 1 `decide`, tiered `router`s & LLM model routing, autonomous streaming `agent`s, durable `flow` graphs with `suspend`/`Flow.resume`, pluggable flat-`f32` RAG (`Knowledge`), instant `mcp_server`s & MCP clients, Agent Skills (`SKILL.md`), live `a2a_agent` servers with SSE streaming & local/remote A2A Registries, `Parallel`/`Channel` concurrency, `HTTP` client/server, `Trace` record/replay + TUI viewer, first-class `Eval` suites (`ail eval`), native `ail test`, and a composable `TUI` standard library.

AIL is written in **plain C11 with zero external compiler dependencies** and compiles directly to MLWSVM assembly (`.masm`) or standalone bundled binaries.

---

## Why AIL?

- **Code never hardcodes providers or databases:** Source files reference typed global resource registries (`$llm[:fast]`, `$s1[:router]`, `$vector_db[:kb]`, `$mcp[:repo_tools]`, `$db[:sessions]`) mapped 1-to-1 to `.ail.env` / `.mlws.env` — with `expect config do ... errors |errs| ... end` for startup contracts and graceful fallbacks. Swap between offline mocks, local Ollama/vLLM, and cloud APIs without editing a line of code.
- **VM-enforced safety, not prompt suggestions:** `tool` capabilities run inside MLWSVM `cap.restrict` sandboxes, `within budget(...)` enforces monotonic wall-clock deadlines via MLWSVM `quota 6`, and `flow` graphs reject unbounded cycles at compile time.
- **Ruby-like ergonomics:** Clean `def`/`class`/`module`/`include`/block/closure syntax, internal iterators, exact decimals (`0.25d`), durations (`30.s`), multi-file `require` (plus bare stdlib `require "tui"`, `"eval"`, `"test"`), an interactive REPL (`ail repl`), deterministic `--record`/`--replay` tracing (`ail trace`), and source-mapped debugging (`ail debug`).

---

## Documentation

| Document | Description |
|---|---|
| [Programming Guide](docs/GUIDE.md) | End-to-end tutorial covering core syntax, modules/mixins, agents, multimodal, memory, routers, durable flows, RAG, concurrency, HTTP, MCP, A2A + registries, tracing/replay, evals, and tests |
| [Class & Type Reference](docs/CLASSES.md) | Complete, self-contained reference for every class, built-in type, AI runtime object, module, and exception in AIL |
| [Standard Library & `.ail.env` Reference](docs/STDLIB.md) | Quick API cheat sheet and `.ail.env` driver configuration schemas |
| [TUI Library Guide](docs/TUI.md) | Complete guide to `require "tui"` (composable styles, layouts, tables, charts, Markdown, prompts, and `TUI.app`) |
| [Worked Examples Index](docs/EXAMPLES.md) | Catalog of runnable single-file, multi-file, mock, and live Ollama examples |
| [Language Specification](docs/SPEC.md) | Concise language overview, constructs, and feature history |

---

## Prerequisites & Build

AIL requires a C11 compiler (`cc`/`clang`/`gcc`) and [**MLWSVM `0.30.1+`**](https://github.com/msharpe248/mlws-vm) either in a sibling directory (`../mlws-vm/mlwsvm`), on your `PATH`, or pointed to via `MLWSVM=/path/to/mlwsvm`.

```sh
# 1. Build MLWSVM (if not already installed)
git clone https://github.com/msharpe248/mlws-vm.git
make -C mlws-vm

# 2. Build AIL
git clone https://github.com/msharpe248/ail.git
cd ail
make
./ail version          # ail 0.5.0
```

---

## Quick Start

```sh
# Run the core Ruby-like language demo
./ail run examples/hello.ail

# Start the interactive REPL
./ail repl

# Run the worked multi-file Support Desk app (require + RAG + System 1 + Flow + Agent + Guard)
./ail run examples/support_desk/main.ail --env examples/support_desk/mock.ail.env

# Showcase mixins, HTTP, Parallel/Channel, Memory, vision, durable Flow suspend/resume, Trace & A2A SSE
./ail run examples/v06_features_demo.ail

# Run concurrent AI eval suites & A/B model comparison
./ail eval examples/eval_demo.ail --env examples/eval_demo.ail.env

# Run native AIL unit tests (*_test.ail)
./ail test

# Record an execution trace & LLM cassette, replay offline, and inspect in the TUI trace viewer
./ail run --record trace.jsonl examples/v06_features_demo.ail
./ail run --replay trace.jsonl examples/v06_features_demo.ail
./ail trace trace.jsonl

# Try the TUI library, tiered intent/model router, and local A2A Agent Registry
./ail run examples/tui_dashboard.ail
./ail run examples/router_demo.ail --env examples/router_demo.ail.env
./ail run examples/a2a_registry_demo.ail

# Run an instant VM-sandboxed MCP server (--stdio or Streamable HTTP)
./ail run examples/mcp_repo_tools.ail -- --stdio
./ail run examples/mcp_repo_tools.ail -- --http 127.0.0.1:8080

# Run a live A2A agent HTTP server (Agent Card + JSON-RPC 2.0 + SSE streaming + graceful SIGTERM)
./ail run examples/a2a_support.ail --env examples/flow_rag.ail.env -- --http 127.0.0.1:9000

# Run live interactive chatbot, coding agent TUI harness & A2A Poker Casino against Ollama
./ail run examples/chatbot/main.ail --env examples/chatbot/ollama.ail.env
./ail run examples/coding_harness/main.ail --env examples/coding_harness/ollama.ail.env
./ail run examples/a2a_poker_casino/casino.ail --env examples/a2a_poker_casino/ollama.ail.env

# Debug with .loc source mapping and pretty-printed AIL values
./ail debug examples/hello.ail

# Bundle any AIL program or MCP/A2A server into a standalone executable
./ail bundle examples/mcp_repo_tools.ail -o repo-tools
```

---

## CLI Commands

```text
ail check  <file.ail>                     Lex, parse, verify schemas, routers & flow graphs
ail build  <file.ail> [-o out.masm]       Compile to MLWSVM assembly (.masm)
ail run    <file.ail> [--env FILE] [--record FILE | --replay FILE] [-- <args...>]
                                          Compile and execute (with optional trace record/replay)
ail trace  <trace.jsonl>                  Inspect recorded spans & LLM calls in the TUI viewer
ail eval   <file.ail> [--env FILE]        Run Eval suites with TUI scorecards & A/B diffs
ail test   [files_or_dirs...]             Discover and run *_test.ail unit test suites
ail debug  <file.ail> [--env FILE]        Launch mlwsvm debugger with .loc source info
ail repl   [--env FILE]                   Start interactive AIL REPL
ail bundle <file.ail> -o <bin>            Bundle into a standalone executable
ail version                               Print version
```

---

## Repository Layout

| Directory | Contents |
|---|---|
| [`src/`](src/README.md) | Zero-dependency C11 compiler (`lexer`, `parser`, `ast`, `require` loader, `sema`, `codegen`, CLI/REPL) |
| [`runtime/ail/`](runtime/ail/README.md) | Layered MLWSVM `0.30.1` runtime modules (`core`, `agent`, `llm`, `mcp`, `skill`, `context`, `budget`, `s1`, `flow`, `router`, `memory`, `trace`, `http_mod`, `concurrency`, `vector`, `a2a`, `a2a_registry`) |
| [`lib/`](lib/tui.ail) | Standard AIL libraries loaded via bare `require`: `tui` (composable terminal UI & apps), `eval` (AI eval suites & model comparison), `test` (`ail test` assertions), `trace_viewer` (`ail trace` TUI viewer) |
| [`examples/`](examples/README.md) | Runnable single-file & multi-file examples ([`support_desk/`](examples/support_desk/README.md), [`a2a_poker_casino/`](examples/a2a_poker_casino/README.md), [`router_demo.ail`](examples/router_demo.ail), [`a2a_registry_demo.ail`](examples/a2a_registry_demo.ail), [`eval_demo.ail`](examples/eval_demo.ail), [`v06_features_demo.ail`](examples/v06_features_demo.ail), [`tui_dashboard.ail`](examples/tui_dashboard.ail)), plus mock and Ollama `.ail.env` configs |
| [`docs/`](docs/README.md) | Programming Guide, Class Reference, TUI Guide, Standard Library Reference, Examples Index, and Language Spec |
| [`syntax/`](syntax/README.md) | Editor syntax highlighting for Vim/Neovim, VS Code/Cursor, Emacs, Nano, and `bat` |
| [`tests/`](tests/README.md) | End-to-end deterministic test suite (60 tests) + native `ail test` suite ([`core_test.ail`](tests/core_test.ail)) |

---

## Testing

```sh
make check-examples    # Static verification of every example
make test              # 60 deterministic compiler, runtime, multi-file, REPL, TUI, Router, Eval, Trace, MCP, Agent, Flow, RAG, A2A Registry & bundle tests
./ail test             # Native AIL unit test runner (*_test.ail)
make test-ollama       # Live end-to-end Agent, System 1 decide, and SSE streaming tests against local Ollama
```
