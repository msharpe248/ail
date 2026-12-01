# AIL Examples

This directory contains runnable examples covering every layer of AIL — from core Ruby-inspired syntax to multi-file agentic applications, MCP servers, A2A agents, and live local Ollama demos.

All examples are statically checked via `make check-examples`, and all deterministic examples are executed end-to-end by `make test`.

## Deterministic Offline Examples (No API Keys Required)

| Example | Config | What It Shows |
|---|---|---|
| [`hello.ail`](hello.ail) | *(none)* | Classes, blocks, iterators, exact decimals (`0.25d`), regex, `begin`/`rescue`/`ensure` |
| [`ai_features.ail`](ai_features.ail) | [`app.ail.env`](app.ail.env) | `.ail.env` bindings, `schema` validation, `cap.restrict` sandbox allow & deny, coded `guard`, multi-view `Context`, `within budget` (`quota 6`), `retry_up_to`, `-->`/`|`/`&` |
| [`mcp_repo_tools.ail`](mcp_repo_tools.ail) | *(none)* | Instant VM-sandboxed MCP server (`--stdio` & Streamable HTTP `--http`) with tools, resources, prompts, and `os.trap` shutdown |
| [`agent_mock_demo.ail`](agent_mock_demo.ail) | [`agent_mock.ail.env`](agent_mock.ail.env) | `agent` + live stdio MCP client + `SKILL.md` progressive disclosure ([`skills/`](skills/)) + inline `skill` + input/output guards + `Context` JSONL persistence + `Agent.stream` |
| [`flow_rag_demo.ail`](flow_rag_demo.ail) | [`flow_rag.ail.env`](flow_rag.ail.env) | System 1 `decide`, stateful `flow` with confidence escalation & bounded `max:` cycle, `Knowledge` flat `f32` RAG with `vec.top_k` & metadata filters |
| [`a2a_support.ail`](a2a_support.ail) | [`flow_rag.ail.env`](flow_rag.ail.env) | Live A2A HTTP server (`/.well-known/agent.json`, `message/send`, `tasks/get`, `os.trap` `SIGTERM`) backed by a System 1 `flow` |
| [`support_desk/`](support_desk/README.md) | [`support_desk/mock.ail.env`](support_desk/mock.ail.env) | **Worked multi-file application** using `require`, shared schemas, sandboxed tools, guards, RAG `Knowledge`, System 1 `decide`, stateful `flow`, and `agent` |
| [`chatbot/`](chatbot/README.md) | [`chatbot/mock.ail.env`](chatbot/mock.ail.env) | **Interactive streaming chatbot** loop with `gets`, `Context` windowing, `/history`, `/checkpoint`, `/rewind`, and PII redaction |
| [`coding_harness/`](coding_harness/README.md) | [`coding_harness/mock.ail.env`](coding_harness/mock.ail.env) | **Coding agent TUI harness** (Claude Code / Antigravity / Codex-style) with VM-sandboxed workspace tools, live tool-call UI hooks, and interactive `[y/N]` approval guard |
| [`a2a_poker/`](a2a_poker/README.md) | [`a2a_poker/mock.ail.env`](a2a_poker/mock.ail.env) | **3-Agent A2A Texas Hold'em Poker** — 3 live A2A HTTP servers (`A2A.start` + `A2A.connect`), Agent Card discovery, 7-card hand evaluation, and multi-agent betting |
| [`a2a_poker_casino/`](a2a_poker_casino/README.md) | [`a2a_poker_casino/mock.ail.env`](a2a_poker_casino/mock.ail.env) | **4-Agent A2A Poker Casino ("The Velvet Room")** — silent Dealer A2A agent with subtle card control & shift rotation + 3 dynamic personality players with table talk, tilt/ego, and tantrums |
| [`tui_showcase.ail`](tui_showcase.ail) | *(none)* | **TUI Standard Library Showcase (`require "tui"`)** — chainable `TUI.style`, `hstack`/`vstack`, Unicode-safe boxes, tables, bar charts, sparklines, trees, Markdown, and agent UI cards |
| [`tui_dashboard.ail`](tui_dashboard.ail) | *(none)* | **Interactive Full-Screen TUI App (`TUI.app`)** — keyboard-driven multi-pane agent monitor (`↑`/`↓`, `Tab`, `Space`, `r`, `q`) with alternate screen, raw mode, and clean terminal restore |
| [`router_demo.ail`](router_demo.ail) | [`router_demo.ail.env`](router_demo.ail.env) | **First-Class Intent Router & LLM Model Router** — tiered `router` (rules → semantic embeddings → System 1 → fallback, live `$a2a` dispatch, `match_all`, `.stream`) + `driver: "router"` model routing & failover |
| [`a2a_registry_demo.ail`](a2a_registry_demo.ail) | *(none)* | **Local A2A Registry & Dynamic Discovery** — `A2A.start_registry`, auto-registering agents via `/.well-known/agent-card.json`, skill/tag filtering, semantic `search`, and `discover(query).send(...)` |
| [`a2a_registry_server.ail`](a2a_registry_server.ail) | *(none)* | **Standalone Local A2A Registry Daemon** — runnable local HTTP registry (`A2A.serve_registry`) with graceful `SIGTERM` shutdown |
| [`eval_demo.ail`](eval_demo.ail) | [`eval_demo.ail.env`](eval_demo.ail.env) | **First-Class Eval Suite (`ail eval`)** — concurrent grading, LLM judge, TUI scorecard, and side-by-side `Eval.compare` |
| [`v06_features_demo.ail`](v06_features_demo.ail) | *(none)* | **Platform Features Showcase** — `module`/`include` mixins, `HTTP`, `Parallel`/`Channel`, episodic `Memory`, multimodal `images:`, durable `Flow` `suspend`/`resume`, `Trace`, and A2A SSE streaming |
| [`full_spec_check.ail`](full_spec_check.ail) | *(none)* | Static verification (`./ail check examples/full_spec_check.ail`) exercising every language construct |

## Live Local Ollama Examples

These bind logical resource names to a local [Ollama](https://ollama.com) server (`http://127.0.0.1:11434/v1`, configured for `gemma4:31b-mlx` — edit the `.ail.env` files to use any model you have pulled):

| Example | Config | Run Command |
|---|---|---|
| [`agent_ollama.ail`](agent_ollama.ail) | [`ollama.ail.env`](ollama.ail.env) | `./ail run examples/agent_ollama.ail --env examples/ollama.ail.env` |
| [`flow_ollama.ail`](flow_ollama.ail) | [`ollama_v03.ail.env`](ollama_v03.ail.env) | `./ail run examples/flow_ollama.ail --env examples/ollama_v03.ail.env` |
| [`stream_ollama.ail`](stream_ollama.ail) | [`ollama_v03.ail.env`](ollama_v03.ail.env) | `./ail run examples/stream_ollama.ail --env examples/ollama_v03.ail.env` |
| [`support_desk/main.ail`](support_desk/main.ail) | [`support_desk/ollama.ail.env`](support_desk/ollama.ail.env) | `./ail run examples/support_desk/main.ail --env examples/support_desk/ollama.ail.env` |
| [`chatbot/main.ail`](chatbot/main.ail) | [`chatbot/ollama.ail.env`](chatbot/ollama.ail.env) | `./ail run examples/chatbot/main.ail --env examples/chatbot/ollama.ail.env` |
| [`coding_harness/main.ail`](coding_harness/main.ail) | [`coding_harness/ollama.ail.env`](coding_harness/ollama.ail.env) | `./ail run examples/coding_harness/main.ail --env examples/coding_harness/ollama.ail.env` |
| [`a2a_poker/table.ail`](a2a_poker/table.ail) | [`a2a_poker/ollama.ail.env`](a2a_poker/ollama.ail.env) | `./ail run examples/a2a_poker/table.ail --env examples/a2a_poker/ollama.ail.env` |
| [`a2a_poker_casino/casino.ail`](a2a_poker_casino/casino.ail) | [`a2a_poker_casino/ollama.ail.env`](a2a_poker_casino/ollama.ail.env) | `./ail run examples/a2a_poker_casino/casino.ail --env examples/a2a_poker_casino/ollama.ail.env` |

Run the Ollama verification target with:
```sh
make test-ollama
```
