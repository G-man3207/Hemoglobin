// What the page asks about films, and what it hears.
window.__asked = []
const note = (what, answer) => { const s = `${what} -> ${answer}`; if (window.__asked.length < 400 && !window.__asked.includes(s)) window.__asked.push(s) }
if (window.MediaSource) { const f = MediaSource.isTypeSupported; MediaSource.isTypeSupported = t => { const x = f.call(MediaSource, t); note(`MSE ${t}`, x); return x } }
if (navigator.mediaCapabilities) { const m = navigator.mediaCapabilities, f = m.decodingInfo; m.decodingInfo = async c => { const x = await f.call(m, c), v = c.video; if (window.__films !== undefined && v) x.powerEfficient = new RegExp(window.__films).test(v.contentType); note(`info ${v ? `${v.contentType} ${v.width}x${v.height} ${v.framerate} ${v.bitrate}` : c.audio?.contentType}`, `${x.supported} smooth ${x.smooth} efficient ${x.powerEfficient}`); return x } }
const p = HTMLMediaElement.prototype.canPlayType; HTMLMediaElement.prototype.canPlayType = function (t) { const x = p.call(this, t); note(`can ${t}`, x); return x }
