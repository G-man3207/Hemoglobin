"""middle.py FILE...: tables of bench/browsers.mjs from several runs, as one with the middle of each number."""
import re, sys
def table(path): return [[c.strip() for c in l.strip().strip('|').split('|')] for l in open(path) if l.startswith('|') and not l.startswith('|---')]
def number(text): return float(re.match(r'[\d.]+', text)[0])
def middle(tables):
    assert len({tuple(r[0] for r in t) for t in tables}) == 1, 'not the same table'
    return [[rows[0][0], *(sorted((r[c] for r in rows), key=number)[len(rows) // 2] for c in range(1, len(rows[0])))] for rows in zip(*(t[1:] for t in tables))]
if __name__ == '__main__':
    tables = [table(p) for p in sys.argv[1:]]
    print('### the middle of', len(tables), 'runs:', ' | '.join(tables[0][0][1:]))
    for r in middle(tables): print('### | ' + ' | '.join(r) + ' |')
