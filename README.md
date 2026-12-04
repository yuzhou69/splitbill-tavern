# SplitBill Tavern

**Split the tab, settle on-chain.** A Gno.land realm for groups who run up a
shared tavern tab together: create a table, join it, record who fronted what,
and let the realm compute the net balances — then settle the whole table with
real GNOT through an escrow pot, in public, with no IOUs left behind.

Built for the **Gnome Tavern Hackathon** (Gno.land, on DoraHacks).

## How it works

1. **CreateParty** — someone opens a table and becomes its host.
2. **JoinParty** — friends join the table.
3. **AddExpense** — anyone at the table records money they fronted: amount,
   a memo, and who shared it (a subset of members, or everyone).
4. The realm continuously nets everything out (pure package
   `gno.land/p/g17tyclpp2dmgf4wgyu6h3e2kwgwhukugp5jdr0s/splitbillcalc`): who is up, who is down, and the minimal
   set of transfers that squares the table.
5. **PayShare** — each debtor pays exactly their share into the realm's pot
   (the transaction's send amount is verified on-chain).
6. **Distribute** — once the pot is full, anyone triggers it and every
   creditor is paid their net balance straight from the pot.
7. **CloseParty** — the host closes the table once it is square.

The realm's `Render` is a public **split board**: members, the tab, net
balances and the settlement plan, readable by anyone on gnoweb.

## Components

| Path | What |
|---|---|
| `gno.land/p/g17tyclpp2dmgf4wgyu6h3e2kwgwhukugp5jdr0s/splitbillcalc` | Pure package: netting math (`NetBalances`, `SettleTransfers`, `TotalDebt`) with unit tests |
| `gno.land/r/g17tyclpp2dmgf4wgyu6h3e2kwgwhukugp5jdr0s/splitbill` | The realm: parties, expenses, escrow settlement, split-board `Render`, with unit tests incl. a full coin-flow settlement test |

Design notes:

- Shares split equally; indivisible ugnot remainders are assigned
  deterministically (sorted address order) so every node agrees.
- Settlement transfers are minimal (greedy largest-debtor → largest-creditor,
  at most N−1 transfers).
- `PayShare` only accepts direct user calls and requires the attached amount
  to equal the caller's remaining debt exactly — no over/under-payment.
- User text (party names, memos) is sanitized before it reaches the board.

## Deployment (Onyx testnet)

- Chain: `onyx-1` — RPC `https://rpc.onyx.testnets.gno.land:443`
- Packages:
  - `gno.land/p/g17tyclpp2dmgf4wgyu6h3e2kwgwhukugp5jdr0s/splitbillcalc`
  - `gno.land/r/g17tyclpp2dmgf4wgyu6h3e2kwgwhukugp5jdr0s/splitbill`
- Deployer: `g17tyclpp2dmgf4wgyu6h3e2kwgwhukugp5jdr0s`
- Live board: https://onyx.testnets.gno.land/r/g17tyclpp2dmgf4wgyu6h3e2kwgwhukugp5jdr0s/splitbill

## Run it locally

Requires the Gno toolchain built from source
(https://github.com/gnolang/gno). Then, from this repo root:

```bash
# unit tests (includes the full create → expense → pay → distribute flow)
gno test ./...

# interactive local chain with the realm preloaded
gnodev local -paths gno.land/p/g17tyclpp2dmgf4wgyu6h3e2kwgwhukugp5jdr0s/splitbillcalc,gno.land/r/g17tyclpp2dmgf4wgyu6h3e2kwgwhukugp5jdr0s/splitbill

# drive the whole flow from the CLI against any node
REMOTE=http://127.0.0.1:26657 bash demo/run_flow.sh
```

A captured local run (real transaction hashes and bank-transfer events for
the pay-in and distribution legs) is in `demo/local-flow.log`.

## Demo

A short walkthrough video (create → join → expenses → netting → escrow
pay-in → distribution → closed table) is linked on the DoraHacks BUIDL page.

## License

MIT
