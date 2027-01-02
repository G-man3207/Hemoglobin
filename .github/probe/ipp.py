# ipp.py PORT LOG: a printer in the network that only pretends (IPP, as nearly all printers of today speak it). It says that it can print on both sides and up to 99 copies, takes every job, and writes
# into LOG what Windows wants of each.
import http.server, struct, sys, time
PORT, LOG = int(sys.argv[1]), open(sys.argv[2], 'a', encoding='utf-8', buffering=1)
INT, BOOL, ENUM, TEXT, KEY, URI, CHARSET, LANG, MIME, RANGE, RES, NAME, BEGIN, END, MEMBER = 0x21, 0x22, 0x23, 0x41, 0x44, 0x45, 0x47, 0x48, 0x49, 0x33, 0x32, 0x42, 0x34, 0x37, 0x4A
def one(tag, name, v):
    if tag in (INT, ENUM): b = struct.pack('>i', v)
    elif tag == BOOL: b = bytes([1 if v else 0])
    elif tag == RANGE: b = struct.pack('>ii', *v)
    elif tag == RES: b = struct.pack('>iib', v, v, 3)
    else: b = v.encode()
    n = name.encode(); return struct.pack('>bH', tag, len(n)) + n + struct.pack('>H', len(b)) + b
def attr(tag, name, *vs): return b''.join(one(tag, name if i == 0 else '', v) for i, v in enumerate(vs))
def col(name, inner): return struct.pack('>bH', BEGIN, len(name)) + name.encode() + b'\0\0' + inner + struct.pack('>bHH', END, 0, 0)
def member(name, tag, v): return one(MEMBER, '', name) + one(tag, '', v)
def media(x, y): return member('media-size', TEXT, '')[:0] + one(MEMBER, '', 'media-size') + struct.pack('>bHH', BEGIN, 0, 0) + member('x-dimension', INT, x) + member('y-dimension', INT, y) + struct.pack('>bHH', END, 0, 0) + b''.join(member(f'media-{s}-margin', INT, 423) for s in ('top', 'bottom', 'left', 'right')) + member('media-type', KEY, 'stationery') + member('media-source', KEY, 'main')
URL = f'http://127.0.0.1:{PORT}/ipp/print'; IPP = f'ipp://127.0.0.1:{PORT}/ipp/print'; T0 = time.time() - 100
SIDES = ('one-sided', 'two-sided-long-edge', 'two-sided-short-edge'); FORMATS = ('application/pdf', 'image/pwg-raster', 'image/urf', 'application/octet-stream')
def printer():
    return b''.join([
        attr(URI, 'printer-uri-supported', IPP), attr(KEY, 'uri-security-supported', 'none'), attr(KEY, 'uri-authentication-supported', 'none'), attr(NAME, 'printer-name', 'Pretended'), attr(TEXT, 'printer-info', 'Pretended'), attr(TEXT, 'printer-location', ''),
        attr(TEXT, 'printer-make-and-model', 'Pretended Printer 1'), attr(TEXT, 'printer-device-id', 'MFG:Pretended;MDL:Printer 1;CMD:PDF,PWGRaster,URF;'), attr(URI, 'printer-uuid', 'urn:uuid:4509a320-00a0-008f-00b6-002507510eca'), attr(URI, 'printer-more-info', URL),
        attr(ENUM, 'printer-state', 3), attr(KEY, 'printer-state-reasons', 'none'), attr(KEY, 'ipp-versions-supported', '1.1', '2.0'), attr(KEY, 'ipp-features-supported', 'ipp-everywhere'), attr(ENUM, 'operations-supported', 2, 4, 5, 6, 8, 9, 10, 11, 0x3B, 0x3C),
        attr(CHARSET, 'charset-configured', 'utf-8'), attr(CHARSET, 'charset-supported', 'utf-8'), attr(LANG, 'natural-language-configured', 'en'), attr(LANG, 'generated-natural-language-supported', 'en'),
        attr(MIME, 'document-format-default', 'application/pdf'), attr(MIME, 'document-format-supported', *FORMATS), attr(BOOL, 'printer-is-accepting-jobs', True), attr(INT, 'queued-job-count', 0), attr(KEY, 'pdl-override-supported', 'attempted'), attr(INT, 'printer-up-time', int(time.time() - T0)), attr(KEY, 'compression-supported', 'none'),
        attr(BOOL, 'color-supported', True), attr(KEY, 'print-color-mode-supported', 'auto', 'color', 'monochrome'), attr(KEY, 'print-color-mode-default', 'auto'), attr(KEY, 'sides-supported', *SIDES), attr(KEY, 'sides-default', 'one-sided'), attr(RANGE, 'copies-supported', (1, 99)), attr(INT, 'copies-default', 1),
        attr(KEY, 'media-supported', 'iso_a4_210x297mm', 'na_letter_8.5x11in'), attr(KEY, 'media-default', 'na_letter_8.5x11in'), attr(KEY, 'media-ready', 'na_letter_8.5x11in', 'iso_a4_210x297mm'), attr(KEY, 'media-type-supported', 'stationery'), attr(KEY, 'media-source-supported', 'main'),
        attr(KEY, 'media-col-supported', 'media-size', 'media-type', 'media-source', 'media-top-margin', 'media-bottom-margin', 'media-left-margin', 'media-right-margin'), col('media-col-default', media(21590, 27940)), col('media-col-ready', media(21590, 27940)), col('media-col-database', media(21590, 27940)), col('', media(21000, 29700)),
        *[attr(INT, f'media-{s}-margin-supported', 423) for s in ('top', 'bottom', 'left', 'right')], attr(RES, 'printer-resolution-supported', 300, 600), attr(RES, 'printer-resolution-default', 300), attr(ENUM, 'print-quality-supported', 3, 4, 5), attr(ENUM, 'print-quality-default', 4),
        attr(ENUM, 'orientation-requested-supported', 3, 4, 5, 6), attr(ENUM, 'orientation-requested-default', 3), attr(KEY, 'output-bin-supported', 'face-down'), attr(KEY, 'output-bin-default', 'face-down'), attr(ENUM, 'finishings-supported', 3), attr(ENUM, 'finishings-default', 3),
        attr(KEY, 'multiple-document-handling-supported', 'separate-documents-uncollated-copies', 'separate-documents-collated-copies'), attr(KEY, 'multiple-document-handling-default', 'separate-documents-collated-copies'), attr(KEY, 'job-creation-attributes-supported', 'copies', 'sides', 'media', 'media-col', 'print-color-mode', 'print-quality', 'orientation-requested', 'multiple-document-handling', 'printer-resolution', 'output-bin'),
        attr(RES, 'pwg-raster-document-resolution-supported', 300, 600), attr(KEY, 'pwg-raster-document-type-supported', 'sgray_8', 'srgb_8'), attr(KEY, 'pwg-raster-document-sheet-back', 'normal'), attr(KEY, 'urf-supported', 'V1.4', 'CP99', 'W8', 'SRGB24', 'RS300-600', 'DM1', 'PQ4'), attr(KEY, 'which-jobs-supported', 'completed', 'not-completed'),
    ])
jobs = 0
def job(n): return attr(URI, 'job-uri', f'{IPP}/{n}') + attr(INT, 'job-id', n) + attr(ENUM, 'job-state', 9) + attr(KEY, 'job-state-reasons', 'job-completed-successfully') + attr(NAME, 'job-name', 'job') + attr(NAME, 'job-originating-user-name', 'me') + attr(INT, 'job-printer-up-time', int(time.time() - T0)) + attr(INT, 'time-at-creation', 1) + attr(INT, 'time-at-processing', 1) + attr(INT, 'time-at-completed', 1)
def read(b):
    # The attributes of a request, as `name=value`, and where its document begins.
    out, i, last = [], 8, ''
    while i < len(b):
        t = b[i]; i += 1
        if t == 3: break
        if t < 0x10: continue
        n = struct.unpack('>H', b[i:i + 2])[0]; name = b[i + 2:i + 2 + n].decode('utf-8', 'replace'); i += 2 + n; m = struct.unpack('>H', b[i:i + 2])[0]; v = b[i + 2:i + 2 + m]; i += 2 + m
        last = name or last; out.append(f'{last}={struct.unpack(">i", v)[0] if t in (INT, ENUM) and m == 4 else v.decode("utf-8", "replace")}')
    return out, b[i:]
class H(http.server.BaseHTTPRequestHandler):
    protocol_version = 'HTTP/1.1'
    def body(s):
        if 'chunked' in (s.headers.get('transfer-encoding') or ''):
            out = b''
            while True:
                n = int(s.rfile.readline().split(b';')[0], 16); out += s.rfile.read(n); s.rfile.readline()
                if n == 0: return out
        return s.rfile.read(int(s.headers.get('content-length') or 0))
    def do_GET(s): s.send_response(200); s.send_header('content-length', '0'); s.end_headers()
    def do_POST(s):
        global jobs
        if (s.headers.get('expect') or '').lower() == '100-continue': s.send_response_only(100); s.end_headers()
        b = s.body(); op = struct.unpack('>H', b[2:4])[0]; said, data = read(b)
        if op in (2, 5): jobs += 1
        if op in (2, 4, 5, 6): LOG.write(f'{ {2: "Print-Job", 4: "Validate-Job", 5: "Create-Job", 6: "Send-Document"}[op] }: ' + ', '.join(x for x in said if x.split('=')[0] in ('copies', 'sides', 'document-format', 'orientation-requested', 'multiple-document-handling', 'media', 'job-name', 'last-document')) + (f', {len(data)} bytes that begin with {data[:4]!r}' if data else '') + '\n')
        if data: open(sys.argv[2] + f'.job{jobs}', 'wb').write(data)
        out = b[:2] + b'\0\0' + b[4:8] + b'\1' + attr(CHARSET, 'attributes-charset', 'utf-8') + attr(LANG, 'attributes-natural-language', 'en')
        if op == 11: out += b'\4' + printer()
        elif op in (2, 5, 6, 9): out += b'\2' + job(max(jobs, 1))
        out += b'\3'; s.send_response(200); s.send_header('content-type', 'application/ipp'); s.send_header('content-length', str(len(out))); s.end_headers(); s.wfile.write(out)
    def log_message(s, *a): pass
http.server.ThreadingHTTPServer(('127.0.0.1', PORT), H).serve_forever()
