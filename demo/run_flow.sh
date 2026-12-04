#!/bin/bash
# Drive the full SplitBill flow against a local gnodev node (or any RPC via $REMOTE).
set -u
export PATH=$HOME/go/bin:$PATH
KB=${KB:-$HOME/workspace/makefun/gnome-tavern/keybase-local}
REMOTE=${REMOTE:-http://127.0.0.1:26657}
PKG=gno.land/r/g17tyclpp2dmgf4wgyu6h3e2kwgwhukugp5jdr0s/splitbill
ALICE=g1plc3x3tnqj20pfaxpjwpe5nc9q4amdqhlwpxjh
BOB=g188lc4fenyv9pjpa4uqsukfrej49mtcnk5u5q7g
CAROL=g1pq09dkq8qeyhzlzlmdwjvaug5egshp32d9s0j5

call() { # $1=keyname $2=func $3=send, rest=args
  local key=$1 func=$2 send=$3; shift 3
  printf '%s\n' "${GNOKEY_PASS:-}" | gnokey maketx call -pkgpath $PKG -func "$func" \
    "$@" ${send:+-send "$send"} -gas-fee 1000000ugnot -gas-wanted 5000000 \
    -broadcast -remote "$REMOTE" -home "$KB" --insecure-password-stdin "$key" 2>&1 | tail -4
  echo
}

echo "== 1. alice creates the table =="
call alice CreateParty "" -args "Tavern Night"
echo "== 2. bob joins =="
call bob JoinParty "" -args 0
echo "== 3. carol joins =="
call carol JoinParty "" -args 0
echo "== 4. alice fronts 90 GNOT for everyone =="
call alice AddExpense "" -args 0 -args 90000000 -args "ale round" -args ""
echo "== 5. bob fronts 60 GNOT shared by alice+bob =="
call bob AddExpense "" -args 0 -args 60000000 -args "stew pot" -args "$BOB,$ALICE"
echo "== balances =="
gnokey query vm/qeval -remote "$REMOTE" -data "$PKG.GetBalances(0)" 2>&1 | tail -3
echo "== settlement plan =="
gnokey query vm/qeval -remote "$REMOTE" -data "$PKG.GetSettlement(0)" 2>&1 | tail -3
echo "== 6. carol pays her share (30 GNOT) into the pot =="
call carol PayShare "30000000ugnot" -args 0
echo "== 7. alice distributes the pot =="
call alice Distribute "" -args 0
echo "== 8. alice closes the table =="
call alice CloseParty "" -args 0
echo "== final balances =="
gnokey query vm/qeval -remote "$REMOTE" -data "$PKG.GetBalances(0)" 2>&1 | tail -3
gnokey query vm/qeval -remote "$REMOTE" -data "$PKG.GetParty(0)" 2>&1 | tail -3
