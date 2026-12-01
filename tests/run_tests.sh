#!/bin/sh
set -eu

AIL=./ail
PASS=0
FAIL=0

pass() {
    echo "PASS: $1"
    PASS=$((PASS + 1))
}

fail() {
    echo "FAIL: $1"
    FAIL=$((FAIL + 1))
    exit 1
}

echo "=== 1. Compiler checks (ail check) ==="
$AIL check examples/hello.ail >/dev/null || fail "check hello.ail"
pass "check examples/hello.ail"

$AIL check examples/ai_features.ail >/dev/null || fail "check ai_features.ail"
pass "check examples/ai_features.ail"

$AIL check examples/mcp_repo_tools.ail >/dev/null || fail "check mcp_repo_tools.ail"
pass "check examples/mcp_repo_tools.ail"

$AIL check examples/full_spec_check.ail >/dev/null || fail "check full_spec_check.ail"
pass "check examples/full_spec_check.ail"

$AIL check examples/agent_mock_demo.ail >/dev/null || fail "check agent_mock_demo.ail"
pass "check examples/agent_mock_demo.ail"

$AIL check examples/agent_ollama.ail >/dev/null || fail "check agent_ollama.ail"
pass "check examples/agent_ollama.ail"

$AIL check examples/flow_rag_demo.ail >/dev/null || fail "check flow_rag_demo.ail"
pass "check examples/flow_rag_demo.ail"

$AIL check examples/a2a_support.ail >/dev/null || fail "check a2a_support.ail"
pass "check examples/a2a_support.ail"

$AIL check examples/flow_ollama.ail >/dev/null || fail "check flow_ollama.ail"
pass "check examples/flow_ollama.ail"

$AIL check examples/stream_ollama.ail >/dev/null || fail "check stream_ollama.ail"
pass "check examples/stream_ollama.ail"

$AIL check examples/support_desk/main.ail >/dev/null || fail "check support_desk/main.ail"
pass "check examples/support_desk/main.ail"

$AIL check examples/chatbot/main.ail >/dev/null || fail "check chatbot/main.ail"
pass "check examples/chatbot/main.ail"

$AIL check examples/coding_harness/main.ail >/dev/null || fail "check coding_harness/main.ail"
pass "check examples/coding_harness/main.ail"

$AIL check examples/a2a_poker/table.ail >/dev/null || fail "check a2a_poker/table.ail"
pass "check examples/a2a_poker/table.ail"

$AIL check examples/a2a_poker_casino/casino.ail >/dev/null || fail "check a2a_poker_casino/casino.ail"
pass "check examples/a2a_poker_casino/casino.ail"

$AIL check lib/tui.ail >/dev/null || fail "check lib/tui.ail"
pass "check lib/tui.ail"

$AIL check examples/tui_showcase.ail >/dev/null || fail "check tui_showcase.ail"
pass "check examples/tui_showcase.ail"

$AIL check examples/tui_dashboard.ail >/dev/null || fail "check tui_dashboard.ail"
pass "check examples/tui_dashboard.ail"

$AIL check examples/router_demo.ail >/dev/null || fail "check router_demo.ail"
pass "check examples/router_demo.ail"

$AIL check examples/a2a_registry_demo.ail >/dev/null || fail "check a2a_registry_demo.ail"
pass "check examples/a2a_registry_demo.ail"

$AIL check examples/a2a_registry_server.ail >/dev/null || fail "check a2a_registry_server.ail"
pass "check examples/a2a_registry_server.ail"

$AIL check lib/test.ail >/dev/null || fail "check lib/test.ail"
pass "check lib/test.ail"

$AIL check lib/eval.ail >/dev/null || fail "check lib/eval.ail"
pass "check lib/eval.ail"

$AIL check lib/trace_viewer.ail >/dev/null || fail "check lib/trace_viewer.ail"
pass "check lib/trace_viewer.ail"

$AIL check examples/eval_demo.ail >/dev/null || fail "check eval_demo.ail"
pass "check examples/eval_demo.ail"

$AIL check examples/v06_features_demo.ail >/dev/null || fail "check v06_features_demo.ail"
pass "check examples/v06_features_demo.ail"

if $AIL check tests/bad_unbounded_cycle.ail >/dev/null 2>&1; then
    fail "bad_unbounded_cycle.ail should have been rejected"
else
    pass "reject unbounded flow cycle at compile time"
fi

if $AIL check tests/bad_cycle_a.ail >/dev/null 2>&1; then
    fail "bad_cycle_a.ail should have been rejected"
else
    pass "reject circular require at compile time"
fi

if $AIL check tests/bad_router_dup.ail >/dev/null 2>&1; then
    fail "bad_router_dup.ail should have been rejected"
else
    pass "reject duplicate router route at compile time"
fi

if $AIL check tests/bad_router_conf.ail >/dev/null 2>&1; then
    fail "bad_router_conf.ail should have been rejected"
else
    pass "reject out-of-range router confidence at compile time"
fi

VER=$($AIL version)
[ "$VER" = "ail 0.5.0" ] || fail "expected 'ail 0.5.0', got '$VER'"
pass "ail version reports 0.5.0"

$AIL build examples/support_desk/main.ail -o /tmp/ail_test_desk.masm >/dev/null || fail "ail build support_desk"
grep -q '\.debug_format core\.debug_format' /tmp/ail_test_desk.masm || fail "missing .debug_format directive"
grep -q 'schemas\.ail' /tmp/ail_test_desk.masm || fail "missing .loc filename for required file"
rm -f /tmp/ail_test_desk.masm
pass "ail build emits .debug_format and multi-file .loc metadata"

echo "=== 2. Core Ruby runtime (examples/hello.ail) ==="
OUT=$($AIL run examples/hello.ail)
EXPECTED=$(cat <<'EOF'
Hello, AIL!
sum=24
cost=0.30
match=true
caught:boom:cleaned=true
EOF
)
if [ "$OUT" = "$EXPECTED" ]; then
    pass "examples/hello.ail output matches"
else
    echo "Expected:"
    echo "$EXPECTED"
    echo "Got:"
    echo "$OUT"
    fail "examples/hello.ail output mismatch"
fi

echo "=== 3. AI constructs runtime (examples/ai_features.ail) ==="
OUT=$($AIL run examples/ai_features.ail --env examples/app.ail.env)
EXPECTED=$(cat <<'EOF'
cfg_model=qwen3:8b
expect_fallback=true:memory
ticket=42:Fix parser:p3
schema_has_title=true
validation=schema_err
sandbox_allow=true
sandbox_block=sandbox_denied
guard=true:true:Contains SSN
ctx_audit=3:compact=2
ctx_rewound=1
within_ok=42
within_timeout=budget_exceeded
retry=ok_on_3
pipe=11
fallback=107
parallel=20,11
EOF
)
if [ "$OUT" = "$EXPECTED" ]; then
    pass "examples/ai_features.ail output matches"
else
    echo "Expected:"
    echo "$EXPECTED"
    echo "Got:"
    echo "$OUT"
    fail "examples/ai_features.ail output mismatch"
fi

# Verify `expect config ... errors |errs|` handles missing .ail.env gracefully with exit 1
if $AIL run examples/chatbot/main.ail >/dev/null 2>&1; then
    fail "chatbot without --env should have exited non-zero via expect config"
else
    pass "expect config errors handler exits cleanly on missing binding"
fi

echo "=== 4. Live MCP server (--stdio) ==="
MCP_OUT=$(printf '%s\n%s\n%s\n%s\n%s\n%s\n%s\n' \
  '{"jsonrpc":"2.0","id":1,"method":"initialize","params":{}}' \
  '{"jsonrpc":"2.0","method":"notifications/initialized"}' \
  '{"jsonrpc":"2.0","id":2,"method":"tools/list"}' \
  '{"jsonrpc":"2.0","id":3,"method":"tools/call","params":{"name":"word_count","arguments":{"text":"hello world from ail"}}}' \
  '{"jsonrpc":"2.0","id":4,"method":"tools/call","params":{"name":"search_code","arguments":{"pattern":"Greeter","limit":5}}}' \
  '{"jsonrpc":"2.0","id":5,"method":"resources/list"}' \
  '{"jsonrpc":"2.0","id":6,"method":"resources/read","params":{"uri":"repo://readme"}}' \
  | $AIL run examples/mcp_repo_tools.ail -- --stdio)

echo "$MCP_OUT" | grep -q '"protocolVersion":"2025-03-26"' || fail "mcp initialize"
echo "$MCP_OUT" | grep -q '"name":"search_code"' || fail "mcp tools/list search_code"
echo "$MCP_OUT" | grep -q '"name":"word_count"' || fail "mcp tools/list word_count"
echo "$MCP_OUT" | grep -q '"text":"4"' || fail "mcp tools/call word_count"
echo "$MCP_OUT" | grep -q 'hello.ail' || fail "mcp tools/call search_code"
echo "$MCP_OUT" | grep -q 'repo://readme' || fail "mcp resources/list"
echo "$MCP_OUT" | grep -q 'AI Language' || fail "mcp resources/read"
pass "MCP --stdio end-to-end (initialize, tools/list, tools/call, resources)"

echo "=== 5. Live MCP server (Streamable HTTP --http) ==="
$AIL run examples/mcp_repo_tools.ail -- --http 127.0.0.1:18765 >/dev/null 2>&1 &
MCP_PID=$!
sleep 0.5
HEALTH=$(curl -s http://127.0.0.1:18765/health || true)
HTTP_INIT=$(curl -s -X POST http://127.0.0.1:18765/mcp \
  -H 'Content-Type: application/json' \
  -d '{"jsonrpc":"2.0","id":1,"method":"initialize","params":{}}' || true)
HTTP_CALL=$(curl -s -X POST http://127.0.0.1:18765/mcp \
  -H 'Content-Type: application/json' \
  -d '{"jsonrpc":"2.0","id":2,"method":"tools/call","params":{"name":"word_count","arguments":{"text":"one two three"}}}' || true)
kill $MCP_PID 2>/dev/null || true
wait $MCP_PID 2>/dev/null || true
echo "$HEALTH" | grep -q '"status":"ok"' || fail "mcp http /health ($HEALTH)"
echo "$HTTP_INIT" | grep -q '"protocolVersion":"2025-03-26"' || fail "mcp http initialize ($HTTP_INIT)"
echo "$HTTP_CALL" | grep -q '"text":"3"' || fail "mcp http tools/call ($HTTP_CALL)"
pass "MCP Streamable HTTP end-to-end (/health, initialize, tools/call)"

echo "=== 6. v0.2.0 Agent + MCP Client + Skills + Guards + Context DB ==="
rm -f /tmp/ail_v02_demo_session.jsonl
AGENT_OUT=$($AIL run examples/agent_mock_demo.ail --env examples/agent_mock.ail.env)
AGENT_EXPECTED=$(cat <<'EOF'
input_guard=blocked:Blocked input
agent_answer=Counted 4 words; contact [REDACTED]
views=audit:8:compact:6
summarized_n=3
fork=orig:8:branch:9
stream_tokens=5:match=true
mcp_direct=5:readme=true
EOF
)
if [ "$AGENT_OUT" = "$AGENT_EXPECTED" ]; then
    pass "v0.2.0 agent + MCP stdio client + SKILL.md + guards + context views"
else
    echo "Expected:"
    echo "$AGENT_EXPECTED"
    echo "Got:"
    echo "$AGENT_OUT"
    fail "examples/agent_mock_demo.ail output mismatch"
fi
test -s /tmp/ail_v02_demo_session.jsonl || fail "JSONL db persistence file empty/missing"
rm -f /tmp/ail_v02_demo_session.jsonl
pass "Context JSONL db persistence written"

echo "=== 7. v0.3.0 System 1 decide + Stateful Flow + Flat f32 RAG ==="
FLOW_OUT=$($AIL run examples/flow_rag_demo.ail --env examples/flow_rag.ail.env)
FLOW_EXPECTED=$(cat <<'EOF'
s1_direct=billing:conf=0.94:urg=4:match=true
flow_billing=billing:rev=1
flow_escalate_bounded=escalated_s2:rev=3
rag_top=doc_ail:kb_size=4
rag_filtered=doc_c2:count=2
ctx_rag_events=1
EOF
)
if [ "$FLOW_OUT" = "$FLOW_EXPECTED" ]; then
    pass "v0.3.0 decide + stateful flow (escalation + bounded cycle) + flat f32 RAG"
else
    echo "Expected:"
    echo "$FLOW_EXPECTED"
    echo "Got:"
    echo "$FLOW_OUT"
    fail "examples/flow_rag_demo.ail output mismatch"
fi

echo "=== 8. v0.3.0/v0.4.0 Live A2A Agent Server + Graceful SIGTERM (os.trap) ==="
$AIL run examples/a2a_support.ail --env examples/flow_rag.ail.env -- --http 127.0.0.1:18766 2>/tmp/ail_a2a_stderr.log &
A2A_PID=$!
sleep 0.5
A2A_CARD=$(curl -s http://127.0.0.1:18766/.well-known/agent.json || true)
A2A_SEND=$(curl -s -X POST http://127.0.0.1:18766/ \
  -H 'Content-Type: application/json' \
  -d '{"jsonrpc":"2.0","id":1,"method":"message/send","params":{"id":"t-100","message":{"role":"user","parts":[{"type":"text","text":"Duplicate invoice charge"}]}}}' || true)
A2A_GET=$(curl -s -X POST http://127.0.0.1:18766/ \
  -H 'Content-Type: application/json' \
  -d '{"jsonrpc":"2.0","id":2,"method":"tasks/get","params":{"id":"t-100"}}' || true)
kill -TERM $A2A_PID 2>/dev/null || true
A2A_RC=0
wait $A2A_PID || A2A_RC=$?
A2A_LOG=$(cat /tmp/ail_a2a_stderr.log || true)
rm -f /tmp/ail_a2a_stderr.log
echo "$A2A_CARD" | grep -q '"name": "support-router"' || fail "a2a agent card ($A2A_CARD)"
echo "$A2A_SEND" | grep -q 'Routed to BILLING queue' || fail "a2a message/send ($A2A_SEND)"
echo "$A2A_GET" | grep -q '"id":"t-100"' || fail "a2a tasks/get ($A2A_GET)"
echo "$A2A_LOG" | grep -q 'shutting down cleanly (SIGTERM)' || fail "a2a os.trap SIGTERM ($A2A_LOG)"
[ "$A2A_RC" -eq 0 ] || fail "a2a SIGTERM clean exit expected 0, got $A2A_RC"
pass "A2A server end-to-end (Agent Card, message/send, tasks/get, os.trap SIGTERM exit 0)"

echo "=== 9. Standalone executable bundle (ail bundle) ==="
$AIL bundle examples/hello.ail -o build/hello_bin || fail "ail bundle"
BUNDLE_OUT=$(./build/hello_bin)
EXPECTED_HELLO=$(cat <<'EOF'
Hello, AIL!
sum=24
cost=0.30
match=true
caught:boom:cleaned=true
EOF
)
if [ "$BUNDLE_OUT" = "$EXPECTED_HELLO" ]; then
    pass "ail bundle standalone binary executes cleanly"
else
    fail "ail bundle output mismatch"
fi

echo "=== 10. v0.5.0 Multi-file Support Desk app & expanded stdlib ==="
DESK_OUT=$($AIL run examples/support_desk/main.ail --env examples/support_desk/mock.ail.env)
DESK_EXPECTED=$(cat <<'EOF'
ticket=T-2026-01:tags=billing,urgent
resolution=T-2026-01:billing:esc=false
reply=Refund initiated (3 business days). Ref [REDACTED-SSN].
stdlib=g2:m20:99:hello AIL world:sqrttrue:max9:ttrue
EOF
)
if [ "$DESK_OUT" = "$DESK_EXPECTED" ]; then
    pass "v0.5.0 multi-file require + support_desk app + expanded stdlib"
else
    echo "Expected:"
    echo "$DESK_EXPECTED"
    echo "Got:"
    echo "$DESK_OUT"
    fail "examples/support_desk/main.ail output mismatch"
fi

echo "=== 11. v0.5.0 Interactive REPL (ail repl) ==="
REPL_OUT=$(printf 'x = 21\nx * 2\n[3, 1, 2, 1].uniq.sort\n:quit\n' | $AIL repl)
echo "$REPL_OUT" | grep -q '=> 42' || fail "repl arithmetic ($REPL_OUT)"
echo "$REPL_OUT" | grep -q '=> \[1, 2, 3\]' || fail "repl stdlib inspect ($REPL_OUT)"
pass "ail repl evaluates expressions, persists state, and formats via .inspect"

echo "=== 12. Interactive Streaming Chatbot (examples/chatbot/) ==="
CHAT_OUT=$(printf 'Hi there!\n/checkpoint\nDo you remember me?\n/history\n/rewind\n/history\n/quit\n' \
  | $AIL run examples/chatbot/main.ail --env examples/chatbot/mock.ail.env)
echo "$CHAT_OUT" | grep -q 'Hello! I am an AIL chatbot running on MLWSVM.' || fail "chatbot turn 1 ($CHAT_OUT)"
echo "$CHAT_OUT" | grep -q 'Yes, I remember our conversation' || fail "chatbot turn 2 ($CHAT_OUT)"
echo "$CHAT_OUT" | grep -q 'History (4 events)' || fail "chatbot history before rewind ($CHAT_OUT)"
echo "$CHAT_OUT" | grep -q 'History (2 events)' || fail "chatbot history after rewind ($CHAT_OUT)"
pass "examples/chatbot/ multi-turn streaming, history, checkpoint & rewind"

echo "=== 13. Coding Agent TUI Harness (examples/coding_harness/) ==="
rm -f build/harness_demo.txt
DENY_OUT=$(printf 'Update the demo file\nn\nn\n/quit\n' \
  | $AIL run examples/coding_harness/main.ail --env examples/coding_harness/mock.ail.env)
echo "$DENY_OUT" | grep -q 'Denied by user' || fail "harness deny guard ($DENY_OUT)"
test ! -e build/harness_demo.txt || fail "harness wrote file despite denial"
pass "examples/coding_harness/ interactive approval guard blocks denied writes"

HARN_OUT=$(printf '/tools\nUpdate the demo file\ny\ny\n/quit\n' \
  | $AIL run examples/coding_harness/main.ail --env examples/coding_harness/mock.ail.env)
echo "$HARN_OUT" | grep -q 'read_file' || fail "harness /tools & read_file ($HARN_OUT)"
echo "$HARN_OUT" | grep -q 'Wrote build/harness_demo.txt' || fail "harness write_file ($HARN_OUT)"
echo "$HARN_OUT" | grep -q 'Edited build/harness_demo.txt' || fail "harness edit_file ($HARN_OUT)"
echo "$HARN_OUT" | grep -q 'updated build/harness_demo.txt to v0.5' || fail "harness streamed reply ($HARN_OUT)"
grep -q 'AIL harness demo v0.5' build/harness_demo.txt || fail "harness_demo.txt content mismatch"
rm -f build/harness_demo.txt
pass "examples/coding_harness/ end-to-end sandboxed read/write/edit + live tool hooks"

echo "=== 14. 3-Agent A2A Poker Table (examples/a2a_poker/) ==="
POKER_OUT=$(AIL_POKER_SEED=42 $AIL run examples/a2a_poker/table.ail --env examples/a2a_poker/mock.ail.env -- 2)
echo "$POKER_OUT" | grep -q 'vega-the-shark @ http://127.0.0.1:' || fail "poker A2A card Vega ($POKER_OUT)"
echo "$POKER_OUT" | grep -q 'lucky-lou @ http://127.0.0.1:' || fail "poker A2A card Lou ($POKER_OUT)"
echo "$POKER_OUT" | grep -q 'prof-bayes @ http://127.0.0.1:' || fail "poker A2A card Bayes ($POKER_OUT)"
echo "$POKER_OUT" | grep -q 'Lucky Lou wins 540 chips with Pair of Aces!' || fail "poker hand 1 showdown ($POKER_OUT)"
echo "$POKER_OUT" | grep -q 'Vega wins 540 chips with Two Pair (Jacks & Threes)!' || fail "poker hand 2 showdown ($POKER_OUT)"
echo "$POKER_OUT" | grep -q '680 chips' || fail "poker standings ($POKER_OUT)"
pass "examples/a2a_poker/ 3 live A2A HTTP servers, Agent Card discovery & Texas Hold'em showdown"

echo "=== 15. 4-Agent A2A Poker Casino (examples/a2a_poker_casino/) ==="
CASINO_OUT=$(AIL_CASINO_SEED=7 AIL_DEALER_SHIFT=2 $AIL run examples/a2a_poker_casino/casino.ail --env examples/a2a_poker_casino/mock.ail.env -- 3)
echo "$CASINO_OUT" | grep -q 'Silent Dealer:' || fail "casino silent dealer header ($CASINO_OUT)"
echo "$CASINO_OUT" | grep -q 'Sloane' || fail "casino silent dealer Sloane ($CASINO_OUT)"
echo "$CASINO_OUT" | grep -q 'flirt→dealer' || fail "casino table talk flirt ($CASINO_OUT)"
echo "$CASINO_OUT" | grep -q 'tantrum→dealer' || fail "casino table talk tantrum ($CASINO_OUT)"
echo "$CASINO_OUT" | grep -q 'SHIFT CHANGE:' || fail "casino dealer shift rotation ($CASINO_OUT)"
echo "$CASINO_OUT" | grep -q 'Evelyn' || fail "casino rotated dealer Evelyn ($CASINO_OUT)"
echo "$CASINO_OUT" | grep -q "DEALER'S SECRET LEDGER:" || fail "casino dealer secret ledger ($CASINO_OUT)"
echo "$CASINO_OUT" | grep -q 'subtle card slips' || fail "casino dealer sleight-of-hand ($CASINO_OUT)"
pass "examples/a2a_poker_casino/ 4 live A2A HTTP servers, silent dealer card control, psychology & shift rotation"

echo "=== 16. TUI Standard Library (lib/tui.ail) ==="
TUI_SHOW=$($AIL run examples/tui_showcase.ail)
echo "$TUI_SHOW" | grep -q 'AIL TUI Standard Library' || fail "tui_showcase banner ($TUI_SHOW)"
echo "$TUI_SHOW" | grep -q 'VelvetDealer' || fail "tui_showcase table & chart ($TUI_SHOW)"
echo "$TUI_SHOW" | grep -q 'All widgets rendered with exact column alignment' || fail "tui_showcase spinner ($TUI_SHOW)"
echo "$TUI_SHOW" | grep -q 'Release Notes' || fail "tui_showcase markdown chat_msg ($TUI_SHOW)"
pass "examples/tui_showcase.ail styles, hstack, tables, charts, tree, markdown & spinner"

TUI_DASH=$(printf '\033[B\t r q' | $AIL run examples/tui_dashboard.ail)
echo "$TUI_DASH" | grep -q 'Event Log: VelvetDealer' || fail "tui_dashboard arrow+tab navigation ($TUI_DASH)"
echo "$TUI_DASH" | grep -q 'tick #1  status -> paused' || fail "tui_dashboard space toggle ($TUI_DASH)"
echo "$TUI_DASH" | grep -q 'ticks=2, selected=VelvetDealer' || fail "tui_dashboard tick & clean exit ($TUI_DASH)"
pass "examples/tui_dashboard.ail full-screen TUI.app keyboard navigation & state loop"

cat > /tmp/ail_tui_unit.ail <<'EOF'
require "tui"
raise "chr" unless 65.chr == "A"
raise "ord" unless "A".ord == 65
raise "bytes" unless "AB".bytes.join(",") == "65,66"
raise "width-ansi" unless TUI.width(TUI.bold(TUI.cyan("hello"))) == 5
raise "width-emoji" unless TUI.width("⚡ ok") == 5
choice = TUI.select("Pick", ["Alpha", "Beta", "Gamma"])
picks  = TUI.multi_select("Tags", ["fast", "safe", "fun"])
puts "select=#{choice}|multi=#{picks.join(",")}"
EOF
TUI_UNIT=$(printf '\033[B\r \033[B\033[B \r' | $AIL run /tmp/ail_tui_unit.ail)
rm -f /tmp/ail_tui_unit.ail
echo "$TUI_UNIT" | grep -q 'select=Beta|multi=fast,fun' || fail "tui interactive select/multi_select ($TUI_UNIT)"
pass "lib/tui.ail ANSI/Unicode width, Int#chr, String#bytes & interactive select/multi_select"

if command -v python3 >/dev/null 2>&1; then
  PTY_OUT=$(python3 -c '
import os, pty, select, time, struct, fcntl, termios
pid, fd = pty.fork()
if pid == 0:
    os.execvp("./ail", ["./ail", "run", "examples/tui_dashboard.ail"])
fcntl.ioctl(fd, termios.TIOCSWINSZ, struct.pack("HHHH", 30, 90, 0, 0))
def read_for(secs):
    buf = b""
    end = time.time() + secs
    while time.time() < end:
        r, _, _ = select.select([fd], [], [], max(0.05, end - time.time()))
        if fd in r:
            try:
                chunk = os.read(fd, 4096)
                if not chunk: break
                buf += chunk
            except OSError:
                break
    return buf
f1 = read_for(1.0)
os.write(fd, b"\x1b[B")
f2 = read_for(0.4)
os.write(fd, b"q")
f3 = read_for(0.6)
_, st = os.waitpid(pid, 0)
os.close(fd)
ok = (os.waitstatus_to_exitcode(st) == 0
      and b"\x1b[?1049h" in f1 and b"Overview: CodingAgent" in f1
      and b"Overview: VelvetDealer" in f2
      and b"\x1b[?1049l" in f3 and b"Dashboard exited cleanly" in f3)
print("PTY_OK" if ok else "PTY_FAIL")
')
  [ "$PTY_OUT" = "PTY_OK" ] || fail "tui_dashboard real PTY live render & quit ($PTY_OUT)"
  pass "examples/tui_dashboard.ail live PTY alt-screen, raw keystrokes & terminal restore"
fi

echo "=== 17. First-Class Intent Router & LLM Model Router (examples/router_demo.ail) ==="
RT_OUT=$($AIL run examples/router_demo.ail --env examples/router_demo.ail.env)
echo "$RT_OUT" | grep -q 'match1: route=vip via=rule' || fail "router lambda rule ($RT_OUT)"
echo "$RT_OUT" | grep -q '\[VIP-ESCALATION\]' || fail "router lambda target ($RT_OUT)"
echo "$RT_OUT" | grep -q 'match2: route=billing via=rule' || fail "router regex rule ($RT_OUT)"
echo "$RT_OUT" | grep -q 'match3: route=tech via=semantic' || fail "router semantic tier ($RT_OUT)"
echo "$RT_OUT" | grep -q 'match4: route=partner via=s1' || fail "router s1 tier ($RT_OUT)"
echo "$RT_OUT" | grep -q '\[A2A-Partner\] Tracked parcel' || fail "router live A2A dispatch ($RT_OUT)"
echo "$RT_OUT" | grep -q 'match5: route=fallback via=fallback' || fail "router fallback tier ($RT_OUT)"
echo "$RT_OUT" | grep -q 'top2:   billing(rule), tech(semantic)' || fail "router match_all top_k ($RT_OUT)"
echo "$RT_OUT" | grep -q 'pipe:   \[FAST-MODEL\] QUICK RESPONSE' || fail "router pipeline composition ($RT_OUT)"
echo "$RT_OUT" | grep -q 'stream: \[fast-model\] Quick response' || fail "router streaming ($RT_OUT)"
echo "$RT_OUT" | grep -q 'smart(simple):  routed_to=fast' || fail "LLM model router default ($RT_OUT)"
echo "$RT_OUT" | grep -q 'smart(complex): routed_to=reasoning' || fail "LLM model router match rule ($RT_OUT)"
echo "$RT_OUT" | grep -q 'failover:       routed_to=backup' || fail "LLM model router failover ($RT_OUT)"
pass "examples/router_demo.ail tiered intent router (rule/semantic/s1/fallback/A2A/stream) & LLM model router + failover"

echo "=== 18. A2A Agent Registry & Dynamic Discovery (examples/a2a_registry_demo.ail) ==="
REG_OUT=$($AIL run examples/a2a_registry_demo.ail)
echo "$REG_OUT" | grep -q 'Registry health: status=ok agents=4' || fail "registry health ($REG_OUT)"
echo "$REG_OUT" | grep -q "Tag 'ops':       devops-agent, security-agent" || fail "registry tag filter ($REG_OUT)"
echo "$REG_OUT" | grep -q "Skill 'refunds': billing-agent" || fail "registry skill filter ($REG_OUT)"
echo "$REG_OUT" | grep -q 'Search top hit:  billing-agent' || fail "registry semantic search ($REG_OUT)"
echo "$REG_OUT" | grep -q 'Discovered peer: devops-agent @ http://127.0.0.1:' || fail "registry discover ($REG_OUT)"
echo "$REG_OUT" | grep -q '\[DevOpsAgent\] Triaged infrastructure alert:' || fail "registry discovered live RPC ($REG_OUT)"
echo "$REG_OUT" | grep -q '\[ShippingAgent\] Located parcel status:' || fail "registry connect by name ($REG_OUT)"
echo "$REG_OUT" | grep -q 'After billing stop: agents=3 billing_present=false' || fail "registry auto-unregister ($REG_OUT)"
pass "examples/a2a_registry_demo.ail local A2A registry, agent-card.json auto-fetch, search, discover & auto-unregister"

$AIL run examples/a2a_registry_server.ail -- 19105 >/tmp/ail_reg_srv.log 2>&1 &
REG_PID=$!
sleep 0.6
REG_HEALTH=$(curl -s http://127.0.0.1:19105/health || true)
kill -TERM "$REG_PID" 2>/dev/null || true
wait "$REG_PID" || fail "a2a_registry_server did not exit cleanly on SIGTERM"
rm -f /tmp/ail_reg_srv.log
echo "$REG_HEALTH" | grep -q '"status":"ok"' || fail "standalone registry /health ($REG_HEALTH)"
pass "examples/a2a_registry_server.ail standalone daemon /health & graceful SIGTERM shutdown"

echo "=== 19. Evals, Built-in Test Runner, Tracing/Replay & Concurrency/Memory/Workflows ==="
EVAL_OUT=$($AIL eval examples/eval_demo.ail --env examples/eval_demo.ail.env)
echo "$EVAL_OUT" | grep -q 'Eval summary: passed=3/3 ok=true' || fail "ail eval summary ($EVAL_OUT)"
echo "$EVAL_OUT" | grep -q 'SupportModelA' || fail "ail eval compare A ($EVAL_OUT)"
echo "$EVAL_OUT" | grep -q 'SupportModelB' || fail "ail eval compare B ($EVAL_OUT)"
echo "$EVAL_OUT" | grep -q '0/3' || fail "ail eval Model B should fail ($EVAL_OUT)"
pass "ail eval examples/eval_demo.ail concurrent graders, LLM judge, TUI scorecard & A/B comparison"

TEST_OUT=$($AIL test)
echo "$TEST_OUT" | grep -q '4/4 tests passed' || fail "ail test cases ($TEST_OUT)"
echo "$TEST_OUT" | grep -q '1/1 test files passed' || fail "ail test runner summary ($TEST_OUT)"
pass "ail test native unit test runner (tests/core_test.ail)"

V06_OUT=$($AIL run examples/v06_features_demo.ail)
echo "$V06_OUT" | grep -q '1. mixin:     \[OK\] module & include work' || fail "v06 module/include ($V06_OUT)"
echo "$V06_OUT" | grep -q '2. http:      get=200:hello:/ping post=201:echo:{"ok":true}' || fail "v06 HTTP ($V06_OUT)"
echo "$V06_OUT" | grep -q '3. parallel:  cubes=1,8,27,64 all=alpha+beta ch=msg-1,msg-2' || fail "v06 Parallel & Channel ($V06_OUT)"
echo "$V06_OUT" | grep -q 'last_route=vision' || fail "v06 multimodal images + has_images router ($V06_OUT)"
echo "$V06_OUT" | grep -q '5. workflow:  suspended=true reason=CFO approval needed -> resumed=completed:900' || fail "v06 durable Flow suspend/resume ($V06_OUT)"
echo "$V06_OUT" | grep -q '6. a2a_sse:   streaming_cap=1 chunks=6 text=Streaming tokens live over A2A SSE' || fail "v06 A2A SSE streaming ($V06_OUT)"
pass "examples/v06_features_demo.ail mixins, HTTP, Parallel/Channel, Memory/Vision, Flow suspend/resume & A2A SSE"

cat > /tmp/ail_tr_test.ail <<'EOF'
mode = OS.args.size > 0 ? OS.args[0] : "live"
$llm[:tr] = mode == "live" ? { driver: "mock", reply: "Recorded replay payload" } : { driver: "mock", fail: "must not hit provider in replay" }
agent TrAgent do model $llm[:tr] end
ans = Trace.span("root_op", { env: "test" }) { TrAgent.run("ping") }
puts "TR=#{mode}:#{ans}:#{Trace.spans.size}"
EOF
TR_LIVE=$($AIL run /tmp/ail_tr_test.ail --record /tmp/ail_tr_test.jsonl -- live)
TR_REP=$($AIL run /tmp/ail_tr_test.ail --replay /tmp/ail_tr_test.jsonl -- replay)
TR_VIEW=$(AIL_TTY=0 $AIL trace /tmp/ail_tr_test.jsonl)
rm -f /tmp/ail_tr_test.ail /tmp/ail_tr_test.jsonl
echo "$TR_LIVE" | grep -q 'TR=live:Recorded replay payload:2' || fail "trace record ($TR_LIVE)"
echo "$TR_REP"  | grep -q 'TR=replay:Recorded replay payload:2' || fail "trace replay ($TR_REP)"
echo "$TR_VIEW" | grep -q 'root_op' || fail "ail trace viewer ($TR_VIEW)"
pass "Trace.span, --record / --replay offline determinism & ail trace TUI viewer"

echo ""
echo "All $PASS tests passed!"
