#!/bin/sh
# Everything: the types, the seeded tests, and the example run twice, as the README says.
set -eu
cd "$(dirname "$0")"
want=$(cat .blood-version); have=$(blood --version 2>/dev/null | awk 'NR == 1 { print $2 }')
[ "$have" = "$want" ] || { echo "test.sh: this needs Blood $want (https://github.com/anomalyco/blood/releases), and blood here is ${have:-missing}" >&2; exit 2; }
blood check
blood lint
blood test --engine native --release
blood build garden.main -o garden

work=build/test; rm -rf "$work"; mkdir -p "$work"; failed=0
says() { if ! grep -qF -- "$2" "$work/$1"; then failed=1; echo "FAILED: the $1 run doesn't say: $2"; fi; }
(cd "$work" && ../../garden) >"$work/first" 2>&1 || failed=1
echo "--- the first run"; cat "$work/first"
says first "frame 0: …"
says first "Bearded iris"
says first "note: Water the ferns."
(cd "$work" && ../../garden) >"$work/second" 2>&1 || failed=1
echo "--- the second"; cat "$work/second"
says second "Bearded iris | Likes shade, or sun, or neither. | note: "
# the page a finger opened is whole in its first frame, both times: the line after the list has all of it
for run in first second; do
    if ! grep -A1 'Sea holly' "$work/$run" | tail -1 | grep -qF "Bearded iris | Likes shade, or sun, or neither."; then failed=1; echo "FAILED: the $run run's page isn't whole in its first frame"; fi
done
echo "--- what the README's table comes from"
blood test proof/opening_tests.blood --engine native --release --show-output || failed=1
[ $failed = 0 ] && echo "all is well" || exit 1
