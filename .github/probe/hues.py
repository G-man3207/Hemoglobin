import subprocess
yuv = [(16,128,128),(235,128,128),(126,128,128),(63,102,240),(173,42,26),(32,240,118),(180,90,140),(80,140,150)]
def raw(w, h, deep=False):
    n = 4 if deep else 1; b = lambda v: (v * n).to_bytes(2, 'little') if deep else bytes([v])
    y = b''.join(b(yuv[x * 8 // w][0]) for x in range(w)) * h; c = [b''.join(b(yuv[x * 16 // w][k]) for x in range(w // 2)) * (h // 2) for k in (1, 2)]; return y + c[0] + c[1]
def film(name, w, h, codec, marks, deep=False):
    p = 'yuv420p10le' if deep else 'yuv420p'; f = raw(w, h, deep)
    q = subprocess.Popen(['ffmpeg', '-v', 'error', '-y', '-f', 'rawvideo', '-pix_fmt', p, '-s', f'{w}x{h}', '-r', '30', '-i', '-'] + marks + codec + ['-pix_fmt', p, 'site/hues/' + name], stdin=subprocess.PIPE, stderr=subprocess.PIPE)
    try: _, e = q.communicate(f * 60)
    except Exception as x: e = str(x).encode()
    print(name, q.returncode, e.decode()[-300:].strip())
def marks(m, p, t, r): return ['-vf', f'setparams=range={r}:color_primaries={p}:color_trc={t}:colorspace={m}', '-colorspace', m, '-color_primaries', p, '-color_trc', t, '-color_range', r]
x264 = ['-c:v', 'libx264', '-crf', '4', '-preset', 'fast', '-bf', '0', '-movflags', '+faststart']; vp9 = ['-c:v', 'libvpx-vp9', '-crf', '8', '-b:v', '0', '-deadline', 'realtime', '-cpu-used', '6']
film('709tv.mp4', 1280, 720, x264, marks('bt709', 'bt709', 'bt709', 'tv')); film('709pc.mp4', 1280, 720, x264, marks('bt709', 'bt709', 'bt709', 'pc')); film('601tv.mp4', 1280, 720, x264, marks('smpte170m', 'smpte170m', 'smpte170m', 'tv')); film('2020tv.mp4', 1280, 720, x264, marks('bt2020nc', 'bt2020', 'bt709', 'tv'))
film('none.mp4', 1280, 720, x264, []); film('small.mp4', 640, 360, x264, []); film('odd.mp4', 1278, 718, x264, marks('bt709', 'bt709', 'bt709', 'tv')); film('709.webm', 1280, 720, vp9, marks('bt709', 'bt709', 'bt709', 'tv')); film('pq.webm', 1280, 720, vp9 + ['-profile:v', '2'], marks('bt2020nc', 'bt2020', 'smpte2084', 'tv'), True); film('hlg.webm', 1280, 720, vp9 + ['-profile:v', '2'], marks('bt2020nc', 'bt2020', 'arib-std-b67', 'tv'), True)
av1 = ['-c:v', 'libsvtav1', '-crf', '20', '-preset', '8']; film('av1.mp4', 1280, 720, av1, marks('bt709', 'bt709', 'bt709', 'tv')); film('hdr.mp4', 1280, 720, av1, marks('bt2020nc', 'bt2020', 'smpte2084', 'tv'), True)
