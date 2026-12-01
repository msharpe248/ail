# AIL — Language Specification

**AIL** (*AI Language*) is a general-purpose, Ruby-inspired programming language targeting [**MLWSVM**](https://github.com/msharpe248/mlws-vm) (`0.30.1`), built from the ground up for AI agents, routers, MCP servers & clients, A2A services & registries, Agent Skills, tools, durable workflows, evals, and multi-agent harnesses.

For a hands-on tutorial and complete method reference, see the [Programming Guide](GUIDE.md), [Class & Type Reference](CLASSES.md), and [Standard Library Reference](STDLIB.md).

---

## 1. Unified Resource & Configuration Model

All external inference, storage, MCP, A2A, and skill resources are referenced by **kind + symbol** in source code and bound at runtime via MLWSVM `.mlws.env` / `.ail.env` files (`--env app.ail.env`):

| Kind | Role | Example Drivers |
|---|---|---|
| `llm` | Generative System 2 model (or model router) | `openai` (also Ollama/vLLM/llama.cpp), `anthropic`, `router` (with `has_images`/`has_tools`/`chars_gt`/`turns_gt`/`match` + failover), `mock` |
| `s1` | Discriminative System 1 model (Jev-style) | `jev`, `openai` (JSON-constrained fallback), `mock` |
| `embedder` | Text → embedding vector | `openai`, `mock` |
| `db` | Context / session / memory / flow store | `memory`, `jsonl` |
| `vector_db` | Vector index + metric + filter | `memory` (flat `N×dim` `f32` matrix with `vec.top_k` / `vec.normalize_into`) |
| `mcp` | External MCP server connection | `stdio`, `http` (Streamable HTTP) |
| `skills` | Agent Skills catalog (`SKILL.md` folders) | `dir` |
| `a2a` | Remote A2A agent or A2A registry endpoint | `http` (URL) |

Typed global resource registries (`$llm`, `$s1`, `$embedder`, `$db`, `$vector_db`, `$mcp`, `$skills`, `$a2a`) map 1-to-1 to `.ail.env` keys (`$llm[:fast]` ↔ `llm.fast`). Use `expect config do ... errors |errs| ... end` for startup validation and graceful fallbacks:

```ruby
expect config do
  $llm[:reasoning], capabilities: [:tools, :structured]
  $s1[:router]
  $db[:sessions]
  $vector_db[:kb]
  $mcp[:github]
  $skills[:workspace]
errors |errs|
  errs.each do |e|
    if e.kind == :db
      $db[:sessions] = { driver: "memory" }   # runtime fallback via env.set
    else
      eputs "Config error for #{e.key}: #{e.reason}"
      OS.exit(1)
    end
  end
end
```

---

## 2. Core Language & Modularity

- **Primitives:** `nil`, `true`, `false`, `Int` (`42`, `1_000`), `Float` (`3.14`), `Decimal` (`0.25d`), `Duration` (`500.ms`, `30.s`, `2.m`), `String` (`"hi #{name}"`, `'raw'`, `<<~HEREDOC`), `Symbol` (`:ok`), `Regex` (`/\d+/i`).
- **Collections:** `Array` (`[1, 2]`), `Hash` (`{ a: 1, "b" => 2 }`), `Range` (`1..5`, `1...5`).
- **Multi-file modules & stdlib:** `require "./path"` / `require_relative "./path"` with diamond deduplication, compile-time circular-import rejection, and per-file `.loc` debug info; bare `require "tui"`, `require "eval"`, `require "test"` resolve against AIL's `lib/` directory.
- **OOP, Mixins & Closures:** `def`/`end`, `class Foo < Bar`, `module M ... end` with `include M` (into classes or enclosing scope) and direct `M.method(...)` dispatch, `@ivar`, blocks (`do |x| ... end`, `{ |x| ... }`), lambdas (`->(x) { ... }`), internal iterators (`each`, `map`, `flat_map`, `select`, `reject`, `reduce`, `any?`, `all?`, `find`, `take`, `drop`, `count`, `each_with_index`, `group_by`).
- **Control flow:** `if`/`elsif`/`else`/`end`, `unless`, `case`/`when`, `while`, `until`, `break`, `next`, `return`, statement modifiers (`x if cond`, `x unless cond`), `begin`/`rescue`/`ensure`/`raise`.
- **Standard library & concurrency:** `File`, `Files`, `Path`, `OS`, `JSON`, `Env`, `Time`, `Math`, `Random`, `HTTP` (client & embedded server), `Parallel` (`map`/`all`), `Channel`, `Trace`, `TUI`, `Eval`, `Test`, plus rich `String`, `Array`, and `Hash` methods and `.inspect` / `.debug_format`.

---

## 3. First-Class AI Constructs

- **`schema Name`** — typed record + compile-time JSON Schema + runtime validation.
- **`tool :name, "desc"`** — typed `param` / `returns`, optional `capabilities` (`cap.restrict` in isolated MLWSVM process) and `limits`.
- **`guard Name`** — programmable `check_input`, `check_output`, `check_tool` hooks (`allow`, `reject`, `redact`, `escalate`).
- **`skill :name, "desc"`** — inline skill declarations (`tools`, `capabilities`, `instructions`) interoperable with standard `SKILL.md` directories via progressive disclosure (`load_skill`).
- **`decide using: :s1, on: expr`** — System 1 discriminative decision (`choice`, `score`, `prob`) returning typed values with calibrated `.confidence`.
- **`router Name do ... end`** — tiered intent & agent dispatcher (`when:` rules → `semantic` embeddings → System 1 `using` → `fallback`), statically checked for duplicate routes & confidence bounds; supports `Agent`, `Flow`, `Tool`, `Closure`, nested `Router`, and `$a2a` targets.
- **`Context` & `Memory`** — append-only event log with non-destructive named `view` projections (including `:audit`), `checkpoint`/`fork`/`rewind`, and long-term episodic `Memory` (`vec.cosine` semantic recall + JSONL persistence, attachable to any `agent` via `memory`).
- **`within budget(...)` & `retry_up_to`** — lexically scoped budgets (compiled as an isolated `spawnm` scope process with MLWSVM `quota 6` inherited wall-clock deadlines + `proc.deadline_ms` + `spawnl` cancellation) and retry blocks with backoff.
- **`agent Name`** — autonomous tool/MCP/skill loop with `model`, `context_view`, `memory`, `tools`, `mcp`, `skills`, `guards`, `capabilities`, `limits`, `returns`, `system`, multimodal `images:`, synchronous `.run`, and live SSE `.stream`.
- **`flow Name`, `suspend`/`Flow.resume` & `-->` / `&` / `|`** — composable pipelines and stateful graphs statically verified for node existence, reachability, and bounded cycles (`max:`), with durable human-in-the-loop pause/resume checkpoints.
- **`mcp_server "name", version: "..."`** — instant runnable MCP JSON-RPC 2.0 server (`--stdio` and Streamable HTTP `--http host:port`) with `os.trap` graceful shutdown.
- **`a2a_agent "name", version: "..."` & `A2A` Registry** — instant runnable A2A Agent Card (`/.well-known/agent-card.json` & `/.well-known/agent.json`) + JSON-RPC 2.0 HTTP server with SSE `message/stream`, `A2A.start`/`connect`, and lightweight local/remote `A2A` Registries (`A2A.start_registry`, `A2A.serve_registry`, `A2A.registry`).
- **Observability, Evals & Testing** — `Trace.span`, CLI `--record`/`--replay` offline cassettes & `ail trace` TUI waterfall viewer, `require "eval"` (`ail eval` concurrent graders, LLM judges, A/B diffs), and `require "test"` (`ail test` runner).

---

## 4. Release History

- **v0.1.0:** Full C11 lexer/parser/AST + `ail check` verifier + core Ruby runtime + `schema` + sandboxed `tool` (`cap.restrict`) + coded `guard` + `within budget`/`retry_up_to` + live `mcp_server` (`--stdio` & Streamable HTTP).
- **v0.2.0:** `agent` runtime, `llm` drivers (`mock`, `openai`/Ollama/vLLM/`llama.cpp`, `anthropic`), MCP client (`stdio` & Streamable HTTP), `SKILL.md` & inline `skill` runtime, multi-view `Context` + `jsonl` `db`.
- **v0.3.0:** System 1 `decide` (`jev`, `openai`, `mock`), stateful `flow` runtime + `-->`/`&`/`|`, flat `f32` `Knowledge` RAG, and live `a2a_agent` HTTP server.
- **v0.4.0:** MLWSVM `0.30.0` integration — live SSE streaming (`std.http.open`/`read_chunk`/`close`), inherited `quota 6` wall-clock deadlines (`proc.deadline_ms`), batch vector ops (`vec.top_k`, `vec.normalize_into`), and `os.trap` signal handling (`SIGINT`/`SIGTERM`/`SIGHUP`).
- **v0.5.0+:** Multi-file `require`/`require_relative` + bare stdlib `lib/` search, interactive `ail repl`, `ail debug` + `.debug_format`, typed `$kind[:name]` resource registries & `expect config`, composable `TUI` library (`require "tui"`), tiered `router` & LLM Model Router (`"driver": "router"`), local/remote A2A Agent Registries & A2A SSE streaming, `module`/`include` mixins, `HTTP` client/server, `Parallel`/`Channel` concurrency, multimodal `images:`, long-term episodic `Memory`, durable `Flow` `suspend`/`Flow.resume`, structured `Trace` + `--record`/`--replay` + `ail trace` TUI viewer, first-class `Eval` suites (`ail eval`), and native `ail test` runner.
