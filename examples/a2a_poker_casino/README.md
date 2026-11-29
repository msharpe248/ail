# The Velvet Room — 4-Agent A2A Poker Casino (`examples/a2a_poker_casino/`)

An upgraded, personality-driven **4-Agent A2A No-Limit Texas Hold'em** game featuring a **silent Dealer agent** with subtle deck control, dynamically drafted player personalities, optional table talk, psychological `tilt` / `ego` meters, and automatic dealer shift rotation!

*(The simpler 3-agent educational version remains untouched in [`../a2a_poker/`](../a2a_poker/README.md).)*

## What's New in the Velvet Room

| Feature | How It Works |
|---|---|
| **4th Live A2A Agent: Silent Dealer** | Runs her own A2A HTTP server (`/.well-known/agent.json` + JSON-RPC `message/send`). **She never speaks**, expressing reactions only through silent physical tells. |
| **Subtle Deck Control** | On key cards (2nd hole card when sentiment is non-zero, Flop, Turn, River), the Dealer peeks at the top 4 cards of the real 52-card deck (`slot 0` = fair top card; `slots 1..3` = sleight-of-hand swaps) and chooses based on her persona's `professionalism` and hidden sentiment toward each player (no duplicate cards ever!). |
| **Randomly Drafted Personalities** | Every game randomly drafts **3 of 6 players** (*The Surgeon*, *Sparkplug*, *The Baron*, *Hothead*, *The Stoic*, *The Fox*) and a rotating queue of **4 silent dealers** (*By-The-Book*, *The Velvet Glance*, *The Grudge*, *Chaos Muse*). |
| **Table Talk & Psychology (`tilt` & `ego`)** | Players may stay completely silent or talk (`polite`, `compliment`, `flirt`, `needle`, `insult`, or an occasional brief `tantrum`). Table talk shifts opponent `tilt`/`ego` meters (raising bet ceilings & aggressiveness) and updates the Dealer's hidden sentiment ledger. |
| **Dealer Shift Rotation** | Every **20 hands** by default (or `AIL_DEALER_SHIFT=N`), the current dealer's A2A server shuts down cleanly and a brand-new Dealer A2A agent takes the box. |
| **Dealer's Secret Ledger** | At the end of the session, reveals each dealer's hidden sentiment toward every player and how many subtle card slips occurred. |

## Running

From the repository root:

```sh
# Play 3 hands live against local Ollama (gemma4:31b-mlx)
./ail run examples/a2a_poker_casino/casino.ail --env examples/a2a_poker_casino/ollama.ail.env

# Play 25 hands (includes a live Dealer shift rotation at Hand #21!)
./ail run examples/a2a_poker_casino/casino.ail --env examples/a2a_poker_casino/ollama.ail.env -- 25

# Quick dealer-rotation demo (rotates dealer every 2 hands across 3 hands)
AIL_DEALER_SHIFT=2 ./ail run examples/a2a_poker_casino/casino.ail --env examples/a2a_poker_casino/ollama.ail.env -- 3

# Deterministic offline test (exercises flirting, tantrum, silent dealer slips & shift rotation)
AIL_CASINO_SEED=7 AIL_DEALER_SHIFT=2 ./ail run examples/a2a_poker_casino/casino.ail --env examples/a2a_poker_casino/mock.ail.env -- 3
```
