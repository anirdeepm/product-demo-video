// Review without rendering the whole film: chosen film times → JPEGs, a labelled contact sheet,
// and the cadence/lint report.
//   node stills.mjs <outDir> [t1 t2 ...]     (no times → 16 evenly spaced)
import fs from 'fs'
import path from 'path'
import { fileURLToPath, pathToFileURL } from 'url'
import { launch } from './pw.mjs'

const ROOT = path.dirname(fileURLToPath(import.meta.url))
const [outArg, ...tArgs] = process.argv.slice(2)
const out = path.resolve(outArg || path.join(ROOT, 'stills'))
fs.mkdirSync(out, { recursive: true })
const b = await launch({ args: ['--allow-file-access-from-files'] })
const p = await b.newPage({ viewport: { width: 1920, height: 1080 } })
p.on('pageerror', (e) => console.log('ERR', String(e)))
p.on('console', (m) => m.type() === 'warning' && console.log('WARN', m.text()))
await p.goto(pathToFileURL(path.join(ROOT, 'demo.html')).href)
await p.evaluate(() => window.ready)
const END = await p.evaluate(() => window.END)
const ts = tArgs.length ? tArgs.map(Number) : Array.from({ length: 16 }, (_, i) => +((END * (i + 0.5)) / 16).toFixed(2))
const files = []
for (const t of ts) {
  await p.evaluate((t) => window.render(t), t)
  const file = path.join(out, `t${t.toFixed(2)}.jpg`)
  await p.screenshot({ path: file, type: 'jpeg', quality: 82 })
  files.push([t, file])
}
// Contact sheet: 4 across, each frame labelled with its film time.
const cells = files.map(([t, f]) => `<figure><img src="data:image/jpeg;base64,${fs.readFileSync(f).toString('base64')}"><figcaption>${t.toFixed(2)}s</figcaption></figure>`).join('')
const sheet = await b.newPage({ viewport: { width: 1960, height: 400 } })
await sheet.setContent(`<style>body{margin:0;background:#111;display:grid;grid-template-columns:repeat(4,480px);gap:8px;padding:8px;font:600 20px system-ui;color:#fff}
  figure{margin:0;position:relative}img{width:480px;height:270px;display:block}figcaption{position:absolute;left:6px;top:4px;background:#000a;padding:1px 6px;border-radius:4px}</style>${cells}`)
await sheet.waitForLoadState('load')
await sheet.screenshot({ path: path.join(out, 'sheet.jpg'), type: 'jpeg', quality: 80, fullPage: true })
console.log('stills', files.length, '→', out, '(sheet.jpg)')
console.log('cadence', JSON.stringify(await p.evaluate(() => window.cadence()), null, 0))
const lint = await p.evaluate(() => window.lint())
console.log(lint.length ? lint.map((w) => '  lint: ' + w).join('\n') : '  lint: clean')
await b.close()
