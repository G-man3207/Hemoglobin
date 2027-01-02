// What all these pages share: chance with a fixed seed, and texts made with it.
let seed = 7; const rnd = n => (seed = seed * 48271 % 0x7FFFFFFF) / 0x7FFFFFFF * n, int = n => Math.floor(rnd(n)), pick = a => a[int(a.length)]
const WORDS = 'river window morning people small paper answer garden market letter winter engine bridge summer coffee silver number street planet corner yellow forest simple travel island doctor kitchen season music picture history planted quickly between another several village company library mountain orange'.split(' ')
const words = n => Array.from({ length: n }, () => pick(WORDS)).join(' '), sentence = n => { const t = words(n); return t[0].toUpperCase() + t.slice(1) + '.' }, paragraph = n => Array.from({ length: n }, () => sentence(6 + int(9))).join(' ')
const NAMES = 'Ada Ben Cleo Dan Eva Finn Greta Hugo Ida Jon Kim Lea Max Nora Otto Pia'.split(' '), COLORS = ['#d9480f', '#2b8a3e', '#1864ab', '#862e9c', '#c92a2a', '#5f3dc4', '#0b7285', '#e67700']
