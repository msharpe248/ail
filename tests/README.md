# AIL Test Suite (`tests/`)

## Running Tests

From the repository root:

```sh
# 60 deterministic end-to-end tests (no external APIs or network required)
make test

# Live end-to-end tests against a local Ollama server (http://127.0.0.1:11434)
make test-ollama
```

## What [`run_tests.sh`](run_tests.sh) Verifies

1. **Compiler & static checks (`ail check` / `ail build`):**
   - Checks all single-file and multi-file examples in `examples/`.
   - Rejects unbounded flow cycles at compile time ([`bad_unbounded_cycle.ail`](bad_unbounded_cycle.ail)).
   - Rejects circular `require` graphs at compile time ([`bad_cycle_a.ail`](bad_cycle_a.ail), [`bad_cycle_b.ail`](bad_cycle_b.ail)).
   - Verifies `ail version`, `.debug_format core.debug_format`, and cross-file `.loc` debug directives.
2. **Core Ruby-like runtime:** `examples/hello.ail`.
3. **AI constructs:** Config bindings, `schema`, `cap.restrict` sandbox allow & deny, `guard`, multi-view `Context`, `within budget` (`quota 6`), `retry_up_to`, `-->`/`|`/`&`.
4. **Live MCP Server:** Both `--stdio` and Streamable HTTP (`--http`) transports (`initialize`, `tools/list`, `tools/call`, `resources/list`, `resources/read`, `/health`).
5. **Agents, MCP Client, Skills & Context DB:** Multi-turn tool calling, live stdio MCP client, `SKILL.md` progressive disclosure, input/output guards, `Agent.stream`, and JSONL persistence.
6. **System 1, Stateful Flows & RAG:** `decide`, confidence escalation, bounded `max:` cycles, and flat `f32` `Knowledge` (`vec.top_k` + metadata filters).
7. **Live A2A Server & Signal Handling:** `/.well-known/agent.json`, `message/send`, `tasks/get`, and clean exit `0` on `SIGTERM` via `os.trap`.
8. **Standalone Bundle (`ail bundle`):** Builds and executes a self-contained binary.
9. **Multi-file App & Expanded Stdlib:** Full execution of [`examples/support_desk/main.ail`](../examples/support_desk/main.ail).
10. **Interactive REPL (`ail repl`):** Scripted session verifying expression evaluation, state persistence, and `.inspect` formatting.
11. **Interactive Chatbot ([`examples/chatbot/`](../examples/chatbot/README.md)):** Multi-turn streaming conversation, `:audit` history inspection, `/checkpoint`, and `/rewind`.
12. **Coding Agent TUI Harness ([`examples/coding_harness/`](../examples/coding_harness/README.md)):** Interactive `[y/N]` write-approval guard (both denial and approval), sandboxed `read_file`/`write_file`/`edit_file`, and live `on_tool_call`/`on_tool_result` hooks.
13. **3-Agent A2A Poker Table ([`examples/a2a_poker/`](../examples/a2a_poker/README.md)):** 3 live A2A HTTP servers (`A2A.start` + `A2A.connect`), Agent Card discovery, and Texas Hold'em showdown.
14. **4-Agent A2A Poker Casino ([`examples/a2a_poker_casino/`](../examples/a2a_poker_casino/README.md)):** Silent Dealer A2A agent with hidden sentiment & professionalism-gated card control, dealer shift rotation, and 3 dynamic personality players with table talk, tilt/ego, and tantrums.
15. **TUI Standard Library ([`lib/tui.ail`](../lib/tui.ail), [`examples/tui_showcase.ail`](../examples/tui_showcase.ail), [`examples/tui_dashboard.ail`](../examples/tui_dashboard.ail)):** Bare `require "tui"` resolution, ANSI/Unicode width alignment, styles/tables/charts/Markdown, interactive `select`/`multi_select`/`confirm`, piped keyboard navigation, and live real-PTY alt-screen/raw-mode verification.
16. **First-Class Intent Router & LLM Model Router ([`examples/router_demo.ail`](../examples/router_demo.ail)):** Compile-time rejection of duplicate routes & invalid confidence ([`bad_router_dup.ail`](bad_router_dup.ail), [`bad_router_conf.ail`](bad_router_conf.ail)), tiered rule/semantic/System-1/fallback routing, live A2A target dispatch, `match_all`, `-->` composition, `.stream`, and `driver: "router"` model routing + automatic failover.
17. **A2A Agent Registry ([`examples/a2a_registry_demo.ail`](../examples/a2a_registry_demo.ail), [`examples/a2a_registry_server.ail`](../examples/a2a_registry_server.ail)):** Local `A2A.start_registry` & `A2A.serve_registry`, `/.well-known/agent-card.json` auto-fetch, skill/tag filtering, semantic `search`, one-line `discover(query).send(...)`, auto-unregister on stop, and standalone daemon `SIGTERM` exit.
18. **Evals, Native `ail test`, Tracing/Replay & Platform Features ([`examples/eval_demo.ail`](../examples/eval_demo.ail), [`examples/v06_features_demo.ail`](../examples/v06_features_demo.ail), [`core_test.ail`](core_test.ail)):** Concurrent eval suites & A/B model comparison (`ail eval`), native `ail test` runner, `Trace.span` + `--record`/`--replay` + `ail trace` viewer, `module`/`include` mixins, `HTTP` client/server, `Parallel`/`Channel`, episodic `Memory`, multimodal `images:`, durable `Flow` `suspend`/`resume`, and A2A SSE streaming (`message/stream`).
