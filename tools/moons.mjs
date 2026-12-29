// Makes the tables of years that go by the moon in engine/js/calendar.blood: `node tools/moons.mjs`, with Node 26. It asks day by day when each month begins,
// and writes a number of 24 bits for each year, in base64. Temporal has the days that China, Korea and Saudi Arabia go by: Intl is a day off in some years there,
// such as at New Year in 2027. But only Intl knows `islamic`, which goes by the new moon alone.
import { readFileSync, writeFileSync } from 'node:fs'

const DAY = 86400000

/** What a day is called in a calendar: its year, month and day, and whether it is in a leap month. */
const asked = calendar => {
  if (calendar !== 'islamic') return day => { const d = new Temporal.PlainDate(1970, 1, 1).add({ days: day }).withCalendar(calendar); return [d.year, d.month, d.day, d.monthCode.endsWith('L')] }
  const f = new Intl.DateTimeFormat('en-u-ca-islamic', { day: 'numeric', month: 'numeric', year: 'numeric', timeZone: 'UTC' })
  return day => { const of = Object.fromEntries(f.formatToParts(day * DAY).map(p => [p.type, p.value])); return [+of.year, +of.month, +of.day, false] }
}

/** The years from `first` to `last`, and when the next one begins. `near`: a day a little before the year. */
const table = (calendar, first, last, near) => {
  const [ask, years] = [asked(calendar), []]
  for (let day = near(first); years.length < last - first + 2; day++) {
    const [year, month, of, leap] = ask(day)
    if (of !== 1) continue
    if (month === 1) years.push({ year, day, months: [], leap: 0 })
    if (!years.length) continue
    years.at(-1).months.push(day)
    if (leap) years.at(-1).leap = month
  }
  return years.map(({ year, day, months, leap }, i) => {
    const next = years[i + 1]?.day
    const bits = next ? months.reduce((x, m, k) => (months[k + 1] ?? next) - m === 30 ? x | 1 << k : x, leap << 13) : 0
    const n = day - near(year) << 17 | bits
    return Buffer.from([n >> 16, n >> 8 & 255, n & 255]).toString('base64')
  }).join('')
}

const january = y => Date.UTC(y, 0, 20) / DAY
const civil = y => -492152 + 354 * (y - 1) + Math.floor((3 + 11 * y) / 30)
const tables = {
  CHINESE_YEARS: table('chinese', 1900, 2100, january), KOREAN_YEARS: table('dangi', 1900, 2100, january),
  UMALQURA_YEARS: table('islamic-umalqura', 1317, 1500, civil), MOON_YEARS: table('islamic', 1317, 1500, civil),
}
const path = new URL('../engine/js/calendar.blood', import.meta.url)
let text = readFileSync(path, 'utf8')
for (const name in tables) {
  const old = text.match(new RegExp(`const ${name}: str = "([^"]*)"`))[1]
  console.log(name, tables[name].length / 4, 'years,', old === tables[name] ? 'as before' : 'changed')
  text = text.replace(old, tables[name])
}
writeFileSync(path, text)
