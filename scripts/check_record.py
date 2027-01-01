"""Check archived evidence and source manifests without running Lean."""
from pathlib import Path
import gzip
import hashlib
import json
import os
import subprocess
import sys
from coverage import analyze

os.chdir(Path(__file__).resolve().parents[1])
subprocess.run([sys.executable, 'scripts/verify.py'], check=True)
audit = Path('audit')
for line in (audit / 'evidence.sha256').read_text(encoding='utf-8').splitlines():
    digest, path = line.split('  ', 1)
    if hashlib.sha256(Path(path).read_bytes()).hexdigest() != digest:
        raise SystemExit('Evidence mismatch in ' + path)
observed = analyze(audit / 'declarations.tsv.gz')
if observed != json.loads((audit / 'coverage.json').read_text()):
    raise SystemExit('Declaration coverage mismatch')
if f"PASS: {observed['both']['declarations']} declarations" not in (audit / 'kernel.log').read_text():
    raise SystemExit('Missing kernel record')
partials = {r.split('\t')[2] for r in (audit / 'declaration-scan.log').read_text().splitlines()
            if r.startswith('PARTIAL\t')}
with gzip.open(audit / 'declarations.tsv.gz','rt',encoding='utf-8') as rows:
    reached = {r.split('\t')[3] for r in rows}
if partials & reached:
    raise SystemExit('Partial declarations reachable from a proof')
names = set((audit / 'proof.txt').read_text().splitlines())
added = set((audit / 'induction.txt').read_text().splitlines())
if {n for n in names if n.startswith('Langlands.Representation.CuspidalInduction')} != added:
    raise SystemExit('Incorrect induction module list')
with gzip.open(audit / 'objects.tsv.gz','rt',encoding='utf-8') as items:
    records = {r.split('\t')[0]: r.rstrip('\n').split('\t')[1:] for r in items}
if set(records) != names or len(added) != 431:
    raise SystemExit('Object inventory differs')
sources = {file.removeprefix('external/'): digest for digest,file in (l.split('  ',1) for l in
           (audit / 'sources.sha256').read_text().splitlines())}
for key, (file_hash, release, separate, mode) in records.items():
    if file_hash != sources[key.replace('.','/')+'.lean']:
        raise SystemExit('Wrong source hash ' + key)
    if (mode == 'compiled') != (key in added) or len(release) != 64 or len(separate) != 64:
        raise SystemExit('Wrong build record ' + key)
print('Verified evidence hashes, declaration reachability, partial exclusion and build inventories')

extraMods = (audit / 'v101/module.txt').read_text().splitlines()
addition = 'Langlands.Representation.CuspidalInduction.ProjectorComparison'
if extraMods != [addition] or addition in names:
    raise SystemExit('Comparison module inventory differs')
lines = Path(addition.replace('.', '/') + '.lean').read_text(encoding='utf-8').splitlines()
imports = {l[7:] for l in lines if l.startswith('import ')}
if imports != set(json.loads((audit / 'v101/manifest.json').read_text())['imports']) or not imports <= names:
    raise SystemExit('The comparison has different imports')
expected = [l.split()[-1] for l in Path('Comparison.lean').read_text().splitlines()
            if l.startswith('#print axioms ')]
checks = (audit / 'v101/axioms.log').read_text(encoding='utf-8').splitlines()
actual = [l.split("'")[1] for l in checks
          if l.endswith('depends on axioms: [propext, Classical.choice, Quot.sound]')]
if actual != expected or len(set(expected)) != 10:
    raise SystemExit('Comparison axiom sets differ')
if 'PASS 1 modules, 11 declarations, no new axioms' not in (audit / 'v101/replay.log').read_text().splitlines():
    raise SystemExit('Missing comparison replay record')
print('Verified the additional comparison module, ten axiom lists and replay record')
