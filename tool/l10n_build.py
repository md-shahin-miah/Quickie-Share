"""Builds lib/l10n/app_<lang>.arb from lib/l10n/source/<lang>.txt.

Each source line is `key = "text"` (a JSON string). The English template is
lib/l10n/app_en.arb. Every translation must have exactly the English keys and
the same placeholders, or the build stops with the problems listed.

    python tool/l10n_build.py && flutter gen-l10n

A new English string goes straight into app_en.arb; add its translation to
every source file, or this script reports it missing.
"""
import glob, json, os, re, sys

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
EN = json.load(open(os.path.join(ROOT, 'lib/l10n/app_en.arb'), encoding='utf-8'))
KEYS = [k for k in EN if not k.startswith('@')]

def names(v):
    return set(re.findall(r'\{([A-Za-z]\w*)(?:\s*,\s*(?:plural|select)|\})', v))

problems = []
for src in sorted(glob.glob(os.path.join(ROOT, 'lib/l10n/source/*.txt'))):
    lang = os.path.splitext(os.path.basename(src))[0]
    t = {}
    for n, line in enumerate(open(src, encoding='utf-8'), 1):
        line = line.rstrip('\n')
        if not line.strip() or line.startswith('#'):
            continue
        k, _, v = line.partition(' = ')
        try:
            t[k] = json.loads(v)
        except json.JSONDecodeError as e:
            problems.append(f'{lang}:{n}: bad JSON string ({e})')
    for k in KEYS:
        if k not in t:
            problems.append(f'{lang}: missing {k}')
        elif names(t[k]) != names(EN[k]):
            problems.append(f'{lang}: {k} placeholders {sorted(names(t[k]))} != {sorted(names(EN[k]))}')
        elif t[k].count('{') != t[k].count('}'):
            problems.append(f'{lang}: {k} unbalanced braces')
    for k in t:
        if k not in EN:
            problems.append(f'{lang}: unknown key {k}')
    out = {'@@locale': lang, **{k: t[k] for k in KEYS if k in t}}
    json.dump(out, open(os.path.join(ROOT, f'lib/l10n/app_{lang}.arb'), 'w', encoding='utf-8'), ensure_ascii=False, indent=2)
    print(lang, len(t), 'strings')
if problems:
    print('\n'.join(problems))
    sys.exit(1)
