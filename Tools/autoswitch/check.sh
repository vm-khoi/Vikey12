#!/bin/zsh
# Shared engine regression suite: rule cases, golden snapshots and realistic typing.
# Usage: Tools/autoswitch/check.sh [update]
set -e
cd "$(dirname "$0")"
E=../../Engine
SRC=($E/Engine.cpp $E/Vietnamese.cpp $E/SmartSwitchKey.cpp)
clang++ -std=c++17 -O2 -w ${=EXTRA} -I$E -I$E/platforms -o test/harness test/harness.cpp $SRC
clang++ -std=c++17 -O2 -w ${=EXTRA} -DAS_TESTING -I$E -I$E/platforms -o sim/sim sim/sim.cpp $SRC
clang++ -std=c++17 -O2 -w ${=EXTRA} -DAS_TESTING -I$E -I$E/platforms -o sim/rtsim sim/rtsim.cpp $SRC
rc=0
env -u VIKEY_TELEX_STYLE python3 rules/run_rules.py || rc=1
VIKEY_TELEX_STYLE=1 python3 rules/run_rules.py telex_simple1.tsv || rc=1
VIKEY_TELEX_STYLE=2 python3 rules/run_rules.py telex_simple2.tsv || rc=1
python3 rules/run_reported.py || rc=1
python3 rules/decisions.py || rc=1
python3 rules/golden.py ${1:-check} || rc=1

U=${TMPDIR:-/tmp}/vikey12_check_chat.units
python3 sim/prep.py sim/corpus/chat_messages.txt > "$U"
U2=${TMPDIR:-/tmp}/vikey12_check_synthetic.units
python3 sim/prep.py sim/corpus/synthetic_val.txt > "$U2"
rt=$({ for s in 1 2 3; do sim/rtsim "$U" --seed $s --show 3 2>&1 || true; done; sim/rtsim "$U2" --seed 1 --show 3 2>&1 || true; })
python3 - "$rt" "${1:-check}" <<'PY' || rc=1
import re, sys, json, os
out, mode = sys.argv[1], sys.argv[2]
bad = sum(int(x) for x in re.findall(r'(?:guard|elsewhere) (\d+)', out))
fixed = {'stuck': [sum(int(x) for x in re.findall(r'stuck (\d+)', out)), 0]}
for k, a, b in re.findall(r'  ([a-z-]+) (\d+)/(\d+)', out):
    f = fixed.setdefault(k, [0, 0]); f[0] += int(a); f[1] += int(b)
path = os.path.join('rules', 'golden', 'rtsim.json')
gold = json.load(open(path)) if os.path.exists(path) else {}
if mode == 'update':
    json.dump({k: v[0] for k, v in fixed.items()}, open(path, 'w'), indent=1)
worse = [k + ' ' + str(v[0]) + ' (was ' + str(gold[k]) + ')' for k, v in fixed.items() if k in gold and v[0] > gold[k] * 1.05 + 3]
for line in out.splitlines():
    if line.startswith(('GUARD', 'STUCK', 'ELSEWHERE', '   actions')): print('  ' + line)
summary = ', '.join(k + ' ' + str(v[0]) + ('/' + str(v[1]) if v[1] else '') for k, v in fixed.items())
ok = bad == 0 and (mode == 'update' or not worse)
print(('realistic typing: ok' if ok else 'FAIL realistic typing') + ' (' + str(bad) + ' unsafe edits; ' + summary + ')' + ('; worse: ' + ', '.join(worse) if worse else ''))
sys.exit(0 if ok else 1)
PY
exit $rc
