"""Verify the byte inventory of this source extraction using only Python."""
import hashlib
import json
import sys
from pathlib import Path

root = Path(__file__).resolve().parents[1]
snapshot = json.loads((root / 'audit/snapshot.json').read_text(encoding='utf-8'))
def digest(rel):
    path = root / rel
    if path.is_symlink() or not path.resolve().is_relative_to(root):
        sys.exit(f'Invalid path {rel}')
    return hashlib.sha256(path.read_bytes()).hexdigest()
if digest('audit/sources.sha256') != snapshot['sources_sha256']:
    sys.exit('Inventory checksum differs')
if digest('audit/module-graph.tsv') != snapshot['module_graph_sha256']:
    sys.exit('Import graph checksum differs')
# Version 101 adds a paired module and replaces one overview.
# Verify both the archived overview and the current overlay.
supplement = json.loads((root / 'audit/v101/manifest.json').read_text(encoding='utf-8'))
overview = 'Langlands/Representation/CuspidalInduction.md'
comparison = 'Langlands/Representation/CuspidalInduction/ProjectorComparison'
extra = {comparison + '.lean', comparison + '.md'}
if set(supplement['files']) != extra | {overview}:
    sys.exit('Unexpected comparison files')
for rel, sha in supplement['files'].items():
    if digest(rel) != sha:
        sys.exit('Comparison file changed: ' + rel)
pinned = {}
for line in (root / 'audit/sources.sha256').read_text(encoding='utf-8').splitlines():
    sha, rel = line.split('  ', 1)
    archived = 'audit/v101/original-overview.txt' if rel == overview else rel
    if digest(archived) != sha or rel in pinned:
        sys.exit(f'Mismatch or duplicate {rel}')
    pinned[rel] = sha
sources = {p for p in pinned if p.endswith('.lean')}
notes = {p for p in pinned if p.endswith('.md')}
actual = {p.relative_to(root).as_posix() for folder in snapshot['source_roots']
          for p in (root / folder).rglob('*') if p.suffix in {'.lean', '.md'}}
if overview not in notes or extra & pinned.keys():
    sys.exit('Wrong comparison base')
if actual != sources | notes | extra or {p[:-5] + '.md' for p in sources} != notes:
    sys.exit('Source and note pairs do not match the inventory')
if len(sources) != snapshot['module_count']:
    sys.exit('Unexpected module count')
for path, sha in snapshot['build_files'].items():
    if digest(path) != sha:
        sys.exit(f'Build input changed: {path}')
print(f'Verified {len(sources)} original modules, graph and build inputs at {snapshot["source_commit"]}')
print(f'Verified the updated overview and comparison pair at {supplement["source_commit"]}')
