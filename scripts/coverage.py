"""Check root reachability and the exact axiom set in a Lean declaration trace."""
import collections
import gzip
import hashlib
import json
import sys
from pathlib import Path
from array import array

ROOTS = ('Langlands.cuspidalCompactInduction', 'CuspidalInduction.NamedOrbits.section12')
ALLOWED = {'propext', 'Classical.choice', 'Quot.sound'}
CI = 'Langlands.Representation.CuspidalInduction'

def analyze(path):
    raw = gzip.open if str(path).endswith('.gz') else open
    labels, modules, kinds, edges = [], [], [], []
    digest = hashlib.sha256()
    with raw(path, 'rb') as handle:
        for b in handle:
            digest.update(b)
            i, m, k, n, ds = b.decode('utf-8').rstrip('\n').split('\t')
            if int(i) != len(labels):
                raise ValueError("Nonconsecutive declaration identifiers")
            labels.append(n)
            modules.append(m)
            kinds.append(k)
            edges.append(array('I', map(int, ds.split())))
    if len(set(labels)) != len(labels) or tuple(labels[:2]) != ROOTS:
        raise ValueError("Incorrect roots or duplicate names")
    def reach(index):
        found = set()
        todo = [index]
        while todo:
            current = todo.pop()
            if current in found:
                continue
            if not 0 <= current < len(labels):
                raise ValueError("Missing dependency")
            found.add(current)
            todo.extend(edges[current])
        return found
    def count(ids):
        used = set(modules[i] for i in ids)
        ax = {labels[i] for i in ids if kinds[i] == 'axiom'}
        if ax != ALLOWED:
            raise ValueError(f"Unexpected axiom set {ax}")
        return {
            'declarations': len(ids),
            'by_kind': dict(sorted(collections.Counter(kinds[i] for i in ids).items())),
            'axioms': sorted(ax),
            'source_modules': len(used),
            'induction_modules': len([m for m in used if m == CI or m.startswith(CI + '.')]),
            'induction_declarations': sum(modules[i] == CI or modules[i].startswith(CI + '.') for i in ids),
            'names_sha256': hashlib.sha256(''.join(n + '\n' for n in sorted(labels[i] for i in ids)).encode()).hexdigest(),
        }
    main, transport = [reach(i) for i in (0,1)]
    union = main | transport
    if len(union) != len(labels):
        raise ValueError("Recorded declarations outside the roots")
    return {'rows_sha256': digest.hexdigest(), 'roots': {ROOTS[0]: count(main), ROOTS[1]: count(transport)},
            'both': count(union), 'shared': len(main & transport)}
if __name__ == '__main__':
    result = analyze(Path(sys.argv[1]))
    if len(sys.argv) > 2:
        expected = json.loads(Path(sys.argv[2]).read_text())
        if expected != result:
            raise SystemExit("Coverage differs from the recorded proof")
    print(json.dumps(result,indent=2,sort_keys=True))
