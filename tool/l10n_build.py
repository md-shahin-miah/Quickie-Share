"""Builds lib/l10n/app_<lang>.arb from lib/l10n/source/<lang>.txt.

Each source line is `key = "text"` (a JSON string). The English template is
lib/l10n/app_en.arb. Every translation must have exactly the English keys and
the same placeholders, or the build stops with the problems listed.

    python tool/l10n_build.py && flutter gen-l10n

A new English string goes straight into app_en.arb. Until a source file has
its translation, that language shows the English text (the script lists it).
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
    missing = [k for k in KEYS if k not in t]
    if missing:
        # Not translated yet: ship English for these rather than block the build.
        print(f'{lang}: {len(missing)} not translated, using English: {", ".join(missing)}')
        for k in missing:
            t[k] = EN[k]
    for k in KEYS:
        if names(t[k]) != names(EN[k]):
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
