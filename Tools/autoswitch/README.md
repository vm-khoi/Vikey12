# Auto switch by typing: word lists and tests

The shared engine decides when a word typed in one language belongs to the other. Its generated dictionaries are committed in `Engine/`.

## Rebuild the word lists

```sh
cd Tools/autoswitch
swiftc -O -o /tmp/spellfilter spellfilter.swift
cut -d' ' -f1 en_50k.txt | grep -E '^[a-z]{2,}$' | /tmp/spellfilter > en_spell_ok.txt
python3 build_dict.py
```

- `vi_50k.txt`, `en_50k.txt`: word frequencies from FrequencyWords by Hermit Dave (OpenSubtitles 2018), CC BY-SA 4.0.
- `en_spell_ok.txt`: English words accepted by the macOS spell checker.
- `en_extra.txt`: chat shorthand and developer terms treated as English.

## Tests

```sh
Tools/autoswitch/check.sh
```

The suite compiles the shared engine, runs rule-tagged regression cases, checks the golden typing snapshots and exercises realistic typing with edits and cursor movement. The `test/` and `sim/` directories contain the macOS-independent engine harnesses and corpora.

See `DECISIONS.md` for the rules and `rules/decisions.tsv` for their test coverage.
