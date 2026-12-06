#!/usr/bin/env python3
"""Public-data quality scorecard for the macOS typing engine.

Measures language-switching accuracy, realistic edit safety, slip recovery and
locked regression cases. No platform-specific keyboard driver or touch model.
"""
import json, os, re, subprocess, sys, tempfile

ROOT = os.path.abspath(os.path.join(os.path.dirname(__file__), '..', '..'))
AS = os.path.join(ROOT, 'Tools', 'autoswitch')
CORPORA = {'chat': 'chat_messages.txt', 'synthetic': 'synthetic_val.txt'}

def sh(args, **kw):
    return subprocess.run(args, capture_output=True, text=True, **kw).stdout

def build(engine, out):
    os.makedirs(out, exist_ok=True)
    src = [os.path.join(engine, f) for f in ('Engine.cpp', 'Vietnamese.cpp', 'SmartSwitchKey.cpp')]
    inc = ['-I' + engine, '-I' + os.path.join(engine, 'platforms')]
    cc = ['clang++', '-std=c++17', '-O2', '-w'] + inc
    for name, path, flags in [('sim', 'sim/sim.cpp', ['-DAS_TESTING']),
                              ('rtsim', 'sim/rtsim.cpp', ['-DAS_TESTING']),
                              ('harness', 'test/harness.cpp', [])]:
        subprocess.run(cc + flags + ['-o', os.path.join(out, name), os.path.join(AS, path)] + src, check=True)

def units(corpus, tmp):
    p = os.path.join(tmp, corpus + '.units')
    if not os.path.exists(p):
        with open(p, 'w') as f:
            subprocess.run(['python3', os.path.join(AS, 'sim', 'prep.py'),
                            os.path.join(AS, 'sim', 'corpus', CORPORA[corpus])], stdout=f, check=True)
    return p

def measure(bin_dir, tmp):
    r = {}
    for corpus in ('chat', 'synthetic'):
        u = units(corpus, tmp)
        lazy = sh([os.path.join(bin_dir, 'sim'), u, '--lazy'])
        words, wrong = map(int, re.search(r'words (\d+)\s+wrong words (\d+)', lazy).groups())
        ideal = sh([os.path.join(bin_dir, 'sim'), u])
        manual = int(re.search(r'manual switches (\d+)', ideal).group(1))
        r['accuracy ' + corpus] = 100 - 100 * wrong / words
        r['manual switches ' + corpus] = 1000 * manual / words
    safety, stuck, kinds, ops, fixed = 0, 0, {}, 0, 0
    for corpus, seeds in (('chat', range(1, 6)), ('synthetic', range(1, 3))):
        u = units(corpus, tmp)
        for seed in seeds:
            out = sh([os.path.join(bin_dir, 'rtsim'), u, '--seed', str(seed), '--show', '0'])
            guard, elsewhere, st = map(int, re.search(r'guard (\d+)\s+elsewhere (\d+)\s+stuck (\d+)', out).groups())
            safety += guard + elsewhere
            stuck += st
            for k, a, b in re.findall(r'  ([a-z-]+) (\d+)/(\d+)', out):
                v = kinds.setdefault(k, [0, 0]); v[0] += int(a); v[1] += int(b)
    for k, (a, b) in kinds.items():
        r['slip recovery ' + k] = 100 - 100 * a / b if b else 100.0
        ops += b; fixed += a
    r['slip recovery all'] = 100 - 100 * fixed / ops if ops else 100.0
    r['text safety bad edits'] = safety
    r['words unrecoverable by retyping'] = stuck
    return r

def main():
    args = sys.argv[1:]
    jpath = args[args.index('--json') + 1] if '--json' in args else None
    tmp = tempfile.mkdtemp(prefix='vikey12_score_')
    build(os.path.join(ROOT, 'Engine'), os.path.join(tmp, 'now'))
    now = measure(os.path.join(tmp, 'now'), tmp)
    rows = ['| Metric | Current |', '|---|---:|']
    for k, v in now.items():
        rows.append(f'| {k} | {v:.2f} |' if isinstance(v, float) else f'| {k} | {v} |')
    print('### Vikey12 engine quality scorecard\n\n' + '\n'.join(rows))
    if jpath:
        json.dump({'now': now}, open(jpath, 'w'), indent=1)

if __name__ == '__main__':
    main()
