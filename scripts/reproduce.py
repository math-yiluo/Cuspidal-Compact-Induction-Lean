"""Reproduce the scans and the two kernel checks using only the standalone project."""
import argparse
import hashlib
import json
import os
import re
import subprocess
import sys
from pathlib import Path

from coverage import analyze

ROOT = Path(__file__).resolve().parents[1]
os.chdir(ROOT)
parser = argparse.ArgumentParser()
parser.add_argument('--out', type=Path, default=Path('build/replay'))
parser.add_argument('--skip-lake-build', action='store_true', help='use existing builds of Proof and ProjectorComparison')
args = parser.parse_args()
out = args.out.resolve()
out.mkdir(exist_ok=True, parents=True)
if out in [ROOT, ROOT / 'audit', ROOT / 'scripts']:
    raise SystemExit('Choose a separate output directory')
os.environ.setdefault('LEAN_NUM_THREADS', '2')
subprocess.run([sys.executable, 'scripts/verify.py'], check=True)
if not args.skip_lake_build:
    subprocess.run(['lake', 'build', 'Proof'], check=True)

def lean(label, *cmd):
    path = out / (label + '.log')
    print('Running', label, flush=True)
    with path.open('wb') as f:
        proc = subprocess.run(['lake', 'env', 'lean', '-j1', *cmd], stdout=f)
    if proc.returncode:
        raise SystemExit(f'Lean failed during {label}. See {path}')
    return path

def axiom_sets(result, script):
    rows = re.findall(r"'([^'\n]+)' depends on axioms:\s*\[([^\]]*)\]", result.read_text())
    expected = [l.split()[-1] for l in Path(script).read_text().splitlines() if l.startswith('#print axioms ')]
    if [n for n,x in rows] != expected or any(set(t.strip() for t in x.split(',')) !=
        {'Classical.choice','propext','Quot.sound'} for n,x in rows):
        raise SystemExit(f'Unexpected axiom sets in {result}')
    print(len(rows), 'axiom sets checked')

info = json.loads(Path('audit/snapshot.json').read_text())
scan = lean('scan', '--run', 'scripts/Scan.lean', info['entry_module'])
if hashlib.sha256(scan.read_bytes()).hexdigest() != info['module_graph_sha256']:
    raise SystemExit('The import graph differs')
axiom_sets(lean('proof', 'Proof.lean'), 'Proof.lean')
axiom_sets(lean('statements', 'scripts/Statements.lean'), 'scripts/Statements.lean')
lean('examples', 'Examples.lean')
extra_module = 'Langlands.Representation.CuspidalInduction.ProjectorComparison'
if not args.skip_lake_build:
    subprocess.run(['lake', 'build', extra_module], check=True)
axiom_sets(lean('comparison', 'Comparison.lean'), 'Comparison.lean')
passed = lean('comparison-replay', '--run', 'scripts/ReplayComparison.lean', 'audit/v101/module.txt')
if 'PASS 1 modules, 11 declarations, no new axioms' not in passed.read_text().splitlines():
    raise SystemExit('Comparison module did not replay')
print('Verified the comparison module over its imported dependencies')

lean('declaration-scan', '--run', 'scripts/ScanDeclarations.lean', 'audit/proof.txt')
lean('modules', '--run', 'scripts/CheckModules.lean', 'audit/induction.txt')
replay = lean('kernel', '--run', 'scripts/Reachable.lean', str(out))
observed = analyze(out / 'declarations.tsv')
expected = json.loads(Path('audit/coverage.json').read_text())
if not any(s.startswith('PASS: ') for s in replay.read_text().splitlines()):
    raise SystemExit('Kernel completion record missing')
for key in ('roots','both','shared'):
    if observed[key] != expected[key]:
        raise SystemExit(f'Different coverage for {key}')
print('Verified the recorded declarations and axioms of both roots')
