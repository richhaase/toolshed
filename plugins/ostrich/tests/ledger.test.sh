#!/usr/bin/env bash
set -eu

here=$(cd "$(dirname "$0")" && pwd)
script="$here/../skills/head-in-sand/scripts/ledger"
shell=${LEDGER_TEST_SHELL:-bash}
work=$(mktemp -d)
trap 'rm -rf "$work"' EXIT
store="$work/store/context.md"
pass=0
fail=0

ok() { pass=$(( pass + 1 )); echo "  PASS  $1"; }
bad() { fail=$(( fail + 1 )); echo "  FAIL  $1"; }
check() { if eval "$2"; then ok "$1"; else bad "$1"; fi; }
ledger() { OSTRICH_TODAY=${today:-2030-01-02} "$shell" "$script" --store "$store" "$@"; }
section() {
  awk -v want="## $1" '/^## / { active = ($0 == want); next } active && /^- / { print }' "$store"
}

check "show prints nothing before the store exists" '[ -z "$(ledger show)" ]'
check "react fails with 4 before the store exists" 'ledger react positive >/dev/null 2>&1; [ $? -eq 4 ]'

ledger add --domain "invented geography" --form "found document" --label "Parish council | annexes a cloud" >/dev/null
check "add creates the store" '[ -f "$store" ]'
check "add writes frontmatter date and version" 'grep -qx "date: 2030-01-02" "$store" && grep -qx "version: 2" "$store"'
check "add records an unknown reaction and strips pipes from fields" \
  '[ "$(section Ledger)" = "- 2030-01-02 | invented geography | found document | Parish council / annexes a cloud | unknown" ]'
check "all four sections are present" '[ "$(grep -c "^## " "$store")" -eq 4 ]'

today=2030-01-03 ledger add --domain "imaginary sport" --form "field guide" --label "Competitive queueing league" >/dev/null
check "newest tangent is listed first" 'section Ledger | head -1 | grep -q "Competitive queueing league"'
check "frontmatter date follows the latest write" 'grep -qx "date: 2030-01-03" "$store"'

ledger react strong >/dev/null
check "react defaults to the newest tangent" 'section Ledger | head -1 | grep -q "| strong$"'
ledger react negative --label "parish council / annexes a cloud" >/dev/null
check "react --label matches case-insensitively" 'section Ledger | sed -n 2p | grep -q "| negative$"'
check "react leaves other lines alone" 'section Ledger | head -1 | grep -q "| strong$"'
check "react rejects an unknown reaction" '! ledger react delighted >/dev/null 2>&1'
check "react fails with 4 on an unknown hook label" 'ledger react positive --label "no such hook" >/dev/null 2>&1; [ $? -eq 4 ]'

ledger prefer likes "deadpan paperwork" >/dev/null
check "an inferred preference starts at medium confidence" \
  'section "Stable preferences" | grep -qx -- "- likes: deadpan paperwork | confidence: medium | evidence: 1 | since: 2030-01-02"'
ledger prefer likes "Deadpan Paperwork" >/dev/null
ledger prefer likes "deadpan paperwork" >/dev/null
check "three agreeing signals promote to high confidence" \
  'section "Stable preferences" | grep -qx -- "- likes: deadpan paperwork | confidence: high | evidence: 3 | since: 2030-01-02"'

ledger prefer dislikes "verse" --explicit >/dev/null
check "an explicit statement is high confidence at once" \
  'section "Stable preferences" | grep -qx -- "- dislikes: verse | confidence: high | evidence: 1 | since: 2030-01-02"'
ledger prefer likes "verse" >/dev/null
check "inference does not override a contradicting entry" \
  '[ "$(section "Stable preferences" | grep -c "verse")" -eq 1 ] && section "Stable preferences" | grep -q "^- dislikes: verse"'
ledger prefer likes "verse" --explicit >/dev/null
check "an explicit statement replaces a contradicting entry" \
  '[ "$(section "Stable preferences" | grep -c "verse")" -eq 1 ] && section "Stable preferences" | grep -q "^- likes: verse"'

for n in 1 2 3 4 5 6 7 8 9 10 11 12 13; do ledger prefer dislikes "inferred thing $n" >/dev/null; done
check "inferred preferences stay within the bound" '[ "$(section "Stable preferences" | grep -c "^- dislikes: ")" -eq 12 ]'
ledger prefer dislikes "puns" --explicit >/dev/null
check "an explicit dislike displaces an inferred one, never the reverse" \
  '[ "$(section "Stable preferences" | grep -c "^- dislikes: ")" -eq 12 ] && section "Stable preferences" | grep -q "^- dislikes: puns | confidence: high"'

ledger exclude "anything about teeth" >/dev/null
ledger exclude "Anything about teeth" >/dev/null
check "exclude records an exclusion once" '[ "$(section Exclusions)" = "- anything about teeth" ]'
ledger lift "anything about teeth" >/dev/null
check "lift removes an exclusion" '[ -z "$(section Exclusions)" ]'
ledger lift "puns" >/dev/null
check "lift removes a preference" '! section "Stable preferences" | grep -q "puns"'
check "lift fails with 4 when nothing matches" 'ledger lift "never recorded" >/dev/null 2>&1; [ $? -eq 4 ]'

rm -f "$store"
for n in $(seq 1 121); do
  ledger add --domain "domain $(( n % 4 ))" --form "story" --label "hook number $n" >/dev/null
done
check "the ledger trims to 81 lines after passing 120" '[ "$(section Ledger | grep -c .)" -eq 81 ]'
check "trimming keeps the newest tangents" 'section Ledger | head -1 | grep -q "hook number 121" && ! section Ledger | grep -q "| hook number 40 |"'
check "trimmed domains fold into coverage counts" \
  '[ "$(section Coverage | awk -F" [|] " "{ total += \$2 } END { print total }")" -eq 40 ] && [ "$(section Coverage | grep -c .)" -eq 4 ]'
check "the store stays under 200 lines" '[ "$(wc -l < "$store")" -lt 200 ]'

legacy="$work/legacy.md"
printf -- '---\ndate: 2029-09-21\nversion: 2\n---\n\n# Ostrich\n\n## Stable preferences\n\n- likes: dry municipal fiction | confidence: high | evidence: 1 | since: 2029-09-21\n\n## Exclusions\n\n## Ledger\n\n- 2029-09-21 | speculative maps | story | hill holds a vote | strong\n\n## Coverage\n' > "$legacy"
OSTRICH_TODAY=2030-02-01 OSTRICH_STORE="$legacy" "$shell" "$script" add --domain "bells" --form "true story" --label "the bell that sued" >/dev/null
check "OSTRICH_STORE selects the store and existing entries survive a write" \
  'grep -q "hill holds a vote | strong" "$legacy" && grep -q "dry municipal fiction" "$legacy" && grep -q "the bell that sued" "$legacy"'

home="$work/home"
mkdir -p "$home" "$work/ws/sources"
check "the home directory is the default store" \
  '[ "$(cd "$work/ws" && env -u OSTRICH_STORE HOME="$home" "$shell" "$script" path)" = "$home/.ostrich/context.md" ]'
: > "$work/ws/sources/ostrich-context.md"
check "an existing workspace sources file wins over the home directory" \
  '[ "$(cd "$work/ws" && env -u OSTRICH_STORE HOME="$home" "$shell" "$script" path)" = "$(cd "$work/ws" && pwd)/sources/ostrich-context.md" ]'

check "an unwritable location exits 3" '"$shell" "$script" --store /dev/null/nope/context.md exclude "x" >/dev/null 2>&1; [ $? -eq 3 ]'
check "add requires every field" '! ledger add --domain "only this" >/dev/null 2>&1'
check "unknown commands are rejected" '! ledger frobnicate >/dev/null 2>&1'
check "--help exits 0" '"$shell" "$script" --help >/dev/null'

echo "ledger.test: $pass passed, $fail failed ($shell $("$shell" -c 'echo $BASH_VERSION'))"
[ "$fail" -eq 0 ]
