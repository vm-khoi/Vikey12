# Mixed-text typing simulator

Types a mixed Vietnamese/English corpus into the real engine, key by key, and measures how
often the user still has to switch language by hand.

## Corpora

- `corpus/chat_messages.txt`: 1,869 chat-style messages (21k words), generated with `corpus/gen_chat.py`.
- Viblo tech articles (269k words): not committed (third-party content). Recreate with
  `corpus/fetch_viblo.py` then `corpus/clean_viblo.py`.

## Run

```sh
python3 prep.py corpus/chat_messages.txt > chat.units
E=../../../Engine
clang++ -std=c++17 -O2 -w -DAS_TESTING -I$E -I$E/platforms -o sim sim.cpp $E/Engine.cpp $E/Vietnamese.cpp $E/SmartSwitchKey.cpp
./sim chat.units
./sim chat.units --lazy
./sim chat.units --off
```

The realistic simulator (`rtsim.cpp`) also models typos, Backspace, cursor movement, clicks,
edits elsewhere in the text and switch round-trips. The macOS CI suite runs the shared engine
regressions and safety checks.
