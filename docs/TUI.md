# AIL TUI Library Guide (`require "tui"`)

AIL ships with a built-in Terminal UI standard library in [`lib/tui.ail`](../lib/tui.ail). Load it from any AIL program with:

```ruby
require "tui"
```

*(Bare module names like `"tui"` automatically resolve from `$AIL_LIB`, `./lib/`, and `<ail-binary-dir>/lib/`.)*

---

## 1. Quick Start

```ruby
require "tui"

# Composable Lip-Gloss-style styling
banner = TUI.style
  .bold
  .rgb(120, 220, 255)
  .border(:rounded)
  .border_fg(:cyan)
  .title("My App")
  .width(50)
  .align(:center)
  .render("Hello from AIL TUI!")

puts banner
```

---

## 2. ANSI- & Unicode-Aware Text Utilities

Raw `String#size` counts ANSI escape sequences and treats wide East Asian characters or emojis as 1 codepoint instead of 2 terminal columns. `TUI` measures exact visible terminal columns using `String#display_width` after stripping ANSI escapes:

| Method | Description |
|---|---|
| `TUI.strip_ansi(str)` | Removes ANSI CSI/SGR escape sequences |
| `TUI.width(str)` | Exact visible terminal column width (ANSI- & emoji-safe) |
| `TUI.pad_right(str, w, fill = " ")` | Pads right to visible width `w` |
| `TUI.pad_left(str, w, fill = " ")` | Pads left to visible width `w` |
| `TUI.center(str, w, fill = " ")` | Centers within visible width `w` |
| `TUI.truncate(str, max_w, ellipsis = "…")` | Truncates safely at grapheme boundaries without breaking ANSI codes |
| `TUI.wrap(str, max_w)` | Word-wraps to `Array[String]` respecting visible width & newlines |

---

## 3. Styling (`TUI.style` & Color Shorthands)

### Chainable `TuiStyle` Builder (`TUI.style`)

Every builder method returns a new immutable `TuiStyle`:

```ruby
card = TUI.style
  .bold
  .fg(:cyan)            # symbol (:red..:bright_white), 256-color Int (0..255), or [r, g, b]
  .bg(:black)
  .rgb(255, 160, 80)    # 24-bit TrueColor foreground
  .bg_rgb(20, 25, 35)   # 24-bit TrueColor background
  .italic               # also: .bold, .dim, .underline, .blink, .reverse, .strike
  .pad(1, 2)            # vertical, horizontal padding (or .pad_x(n) / .pad_y(n))
  .width(48)
  .align(:center)       # :left, :center, :right
  .wrap(true)
  .border(:rounded)     # :rounded, :single, :double, :heavy, :ascii, :none
  .border_fg(:magenta)
  .title("Card Title")
  .footer("v0.5.0")
  .render("Styled content")
```

### Inline Shorthands

* Attributes: `TUI.bold(s)`, `TUI.dim(s)`, `TUI.italic(s)`, `TUI.underline(s)`, `TUI.invert(s)`, `TUI.strike(s)`
* Colors: `TUI.red(s)`, `TUI.green(s)`, `TUI.yellow(s)`, `TUI.blue(s)`, `TUI.magenta(s)`, `TUI.cyan(s)`, `TUI.white(s)`, `TUI.gray(s)`
* Custom: `TUI.fg(color, s)`, `TUI.bg(color, s)`, `TUI.rgb(r, g, b, s)`
* Pill badge: `TUI.badge("READY", :green)`

---

## 4. Layout Combinators

Build multi-pane dashboards with zero manual space counting:

```ruby
left  = TUI.panel("Left",  "Line 1\nLine 2", border_fg: :cyan,    width: 30)
right = TUI.panel("Right", "Status: OK",     border_fg: :magenta, width: 30)

puts TUI.hstack([left, right], gap: 2, align: :top)
```

| Method | Key Options | Description |
|---|---|---|
| `TUI.box(content, opts)` | `title:`, `footer:`, `border:`, `border_fg:`, `title_fg:`, `width:`, `pad_x:`, `pad_y:`, `align:`, `wrap:` | Bordered container with exact Unicode/ANSI right edges |
| `TUI.panel(title, content, opts)` | Same as `TUI.box` | Shorthand for a titled box |
| `TUI.hstack(blocks, opts)` | `gap:` (2), `align:` (`:top` / `:middle` / `:bottom`) | Side-by-side multi-line composition |
| `TUI.vstack(blocks, opts)` | `gap:` (0), `align:` (`:left` / `:center` / `:right`) | Vertical multi-line composition |
| `TUI.rule(title = "", opts)` | `width:`, `char:` (`"─"`), `fg:`, `title_fg:`, `align:` | Horizontal divider line |
| `TUI.columns(left, right, opts)` | `width:` | Single-line left/right split |
| `TUI.status_bar(left, right, opts)` | `bg:` (`:blue`), `fg:`, `width:` | Full-width colored header/footer bar |

---

## 5. Data & AI Widgets

| Widget | Example |
|---|---|
| **Table** | `TUI.table(["Name", "Score"], [["Alice", "98"], ["Bob", "84"]], border: :rounded, align: [:left, :right])` |
| **Key-Value Grid** | `TUI.kv([["Model", "gemma4"], ["Status", TUI.green("OK")]])` (accepts `Array` of pairs or `Hash`) |
| **Progress Bar** | `TUI.progress(68, 100, width: 24, fg: :cyan, label: "Tokens")` |
| **Bar Chart** | `TUI.bar_chart([["Agent A", 480], ["Agent B", 310]], width: 20, fg: :yellow)` |
| **Sparkline** | `TUI.sparkline([12, 18, 14, 29, 41, 22, 19], fg: :green)` → `▁▃▂▅█▄▃` |
| **Tree** | `TUI.tree("ail/", [{ label: "lib/", children: ["tui.ail"] }, "Makefile"])` |
| **Markdown** | `TUI.markdown("## Heading\n- **Bold** and `code`\n> Quote", width: 72)` |
| **Spinner** | `TUI.spin("Working...", done: "Finished") { \|sp\| sp.tick }` |
| **Agent Chat & Tools** | `TUI.chat_msg("Assistant", md, color: :green, width: 76)`, `TUI.tool_call(name, args)`, `TUI.tool_result(name, out, ok: true)` |

---

## 6. Interactive Prompts & Raw Keyboard Input

All interactive primitives automatically use POSIX raw mode (`stty`) when attached to a live terminal (restoring terminal state in `ensure` even if an exception occurs) and degrade cleanly in piped/scripted runs:

```ruby
name   = TUI.prompt("Project name", default: "my-agent")
ok     = TUI.confirm("Deploy to staging?", default: true)
choice = TUI.select("Choose model", ["gemma4:31b-mlx", "llama3.3", "qwen2.5"])
tools  = TUI.multi_select("Enable tools", ["read_file", "edit_file", "git_status"], selected: ["read_file"])
```

Low-level terminal helpers:
* `TUI.size` → `{"cols" => 80, "rows" => 24}` (live `stty size` with `$COLUMNS`/`$LINES` fallback)
* `TUI.tty?` → `Bool`
* `TUI.alt_screen { ... }` — enters alternate screen & hides cursor, always restores in `ensure`
* `TUI.raw_mode { ... }` — disables line buffering & echo, always restores `stty` state in `ensure`
* `TUI.read_key` → `{"key" => Symbol, "char" => String}` where `key` is `:up`, `:down`, `:left`, `:right`, `:enter`, `:esc`, `:tab`, `:shift_tab`, `:space`, `:backspace`, `:delete`, `:home`, `:end`, `:page_up`, `:page_down`, `:ctrl_c`, `:ctrl_d`, `:ctrl_l`, `:char`, or `:eof`.

---

## 7. Full-Screen Interactive Apps (`TUI.app`)

`TUI.app` provides a declarative, Bubbletea/Elm-inspired event loop with alternate screen, raw mode, flicker-free redraws, and guaranteed terminal cleanup:

```ruby
require "tui"

final_state = TUI.app({ count: 0 }) do |app|
  app.on_key do |state, ev|
    return :quit if ev["char"] == "q" || ev["key"] == :esc
    state["count"] += 1 if ev["key"] == :up   || ev["char"] == "k"
    state["count"] -= 1 if ev["key"] == :down || ev["char"] == "j"
    state
  end

  app.render do |state, size|
    TUI.panel("Counter", "Count: #{TUI.bold(state["count"])}\n\n↑/↓ to change · q to quit", width: 40)
  end
end
```

See the complete runnable examples:
* [`examples/tui_showcase.ail`](../examples/tui_showcase.ail) — All static layouts, styles, tables, charts, Markdown, and agent UI widgets
* [`examples/tui_dashboard.ail`](../examples/tui_dashboard.ail) — Live keyboard-driven multi-pane agent dashboard (`TUI.app`)
