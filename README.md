# Airdrop Checklist

Your airdrop tasks, saved on-chain on Gno.land.

Airdrop farming means juggling dozens of small tasks across many projects — claim the faucet, join the testnet, do the quest, check back in a week. **Airdrop Checklist** keeps that list on-chain, one list per wallet address, so it survives a wiped browser and a lost notebook. No account, no email, no database — just your address.

Built for the **Gnome Tavern Hackathon** (Gno.land × DoraHacks, Nov–Dec 2026).

## What it does

- **Add a task** — one line, plain words (e.g. "Claim the testnet faucet").
- **Tick it off** — mark a task done when it is done. Undo if you tapped too early.
- **Delete it** — remove tasks you no longer need.
- **Read your list** — free, no wallet needed, straight from the chain.
- Every user has their own list. Your tasks never leak into anyone else's.

## Live deployment

- **Realm (Onyx testnet):** `gno.land/r/REPLACE_WITH_DEPLOYER_G1_ADDRESS/airdrop-checklist`
- **Open it in your browser:** https://onyx.testnets.gno.land/r/REPLACE_WITH_DEPLOYER_G1_ADDRESS/airdrop-checklist (Content / Source / Actions tabs)
- **Frontend:** [`frontend/index.html`](frontend/index.html) — open it from any static host; it reads the chain directly, no backend.

> Status: realm code is written and tested locally. Testnet deployment is in progress — the links above go live once the realm is deployed (before 18 Dec 2026).

## How to use it

**In the browser (no install):**
1. Open the frontend or the realm page on Gnoweb.
2. Type your Gno address (`g1…`) and press "Load my list".
3. To change your list, sign with your wallet (Adena) on the Gnoweb Actions tab — the page never asks for a seed phrase.

**From the command line** (needs the [Gno toolchain](https://docs.gno.land/builders/install/)):
```bash
# Read your list (free, no key needed)
gnokey query vm/qeval \
  -data 'gno.land/r/<your-g1-address>/airdrop-checklist.GetTasks("g1…")' \
  -remote https://rpc.onyx.testnets.gno.land:443

# Add a task (replace <key-name> with your gnokey key)
gnokey maketx call -pkgpath "gno.land/r/<your-g1-address>/airdrop-checklist" \
  -func "AddTask" -args "Claim the testnet faucet" \
  -gas-fee 2000ugnot -gas-wanted 2000000 \
  -chainid onyx-1 -remote https://rpc.onyx.testnets.gno.land:443 <key-name>

# Tick a task off / delete it
gnokey maketx call -pkgpath "gno.land/r/<your-g1-address>/airdrop-checklist" \
  -func "ToggleTask" -args 1 -gas-fee 2000ugnot -gas-wanted 2000000 \
  -chainid onyx-1 -remote https://rpc.onyx.testnets.gno.land:443 <key-name>
```

## How it works

The realm (`realm/airdropchecklist.gno`, written in Gno) stores one task list per address:

| Function | What it does |
|---|---|
| `AddTask(title)` | Adds a task to your list, returns its ID (−1 if the title is empty) |
| `ToggleTask(id)` | Flips a task between done / not done, returns the new state |
| `DeleteTask(id)` | Removes a task, returns true if one was removed |
| `GetTasks(address)` | Returns your list as `id\|title\|done` lines (read-only, free) |
| `TaskCount(address)` | How many tasks an address has |
| `Stats()` | Totals across all lists as `users\|tasks\|done` |
| `Render(path)` | Markdown summary shown by Gnoweb |

State lives in two maps, keyed by address string: `tasks` (the lists) and `nextID` (per-user ID counter, so IDs are never reused after a delete). Titles are cleaned on write (`|` and newlines become spaces) so the line format never breaks.

The frontend (`frontend/index.html`, plain HTML/JS, no build step) reads the chain with `abci_query` (`vm/qeval`) against the public Onyx RPC and opens writes through GnoConnect transaction links, which your wallet (Adena) signs. No private key ever touches the page.

## Run it yourself

```bash
# needs the Gno toolchain: https://docs.gno.land/builders/install/
cd realm
gno test ./...   # run the realm tests
gnodev .         # local devnet + hot reload, gnoweb at http://localhost:8888
```

To deploy your own copy on the Onyx testnet:
```bash
gnokey add <key-name>              # fresh key, then fund it at https://faucet.gno.land
gno mod init gno.land/r/<your-g1-address>/airdrop-checklist
gnokey maketx addpkg -pkgpath "gno.land/r/<your-g1-address>/airdrop-checklist" \
  -pkgdir . -gas-fee 5000ugnot -gas-wanted 5000000 \
  -chainid onyx-1 -remote https://rpc.onyx.testnets.gno.land:443 <key-name>
```

## Project layout

```
realm/
  airdropchecklist.gno        # the realm
  airdropchecklist_test.gno   # realm tests (gno test)
  gnomod.toml                 # module = gno.land/r/<address>/airdrop-checklist
frontend/
  index.html                  # plain HTML/JS frontend, no build step
```

## Notes

- Testnet only. Nothing here touches real funds or mainnet.
- The Gno language is an interpreted Go — if you can read Go, you can read this realm.
- License: MIT.
