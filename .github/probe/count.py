import subprocess, sys
W, H, N = 1280, 720, 1200
def frames():
    c = bytes([128]) * (W * H // 2)
    for n in range(N): yield b''.join(bytes([235 if n >> (15 - b) & 1 else 16]) * (W // 16) for b in range(16)) * H + c
hd = ['-vf', 'setparams=range=tv:color_primaries=bt709:color_trc=bt709:colorspace=bt709', '-colorspace', 'bt709', '-color_primaries', 'bt709', '-color_trc', 'bt709', '-color_range', 'tv']
for name, how in [('count-h264.mp4', ['-c:v', 'libx264', '-preset', 'veryfast', '-bf', '3', '-g', '60', '-crf', '20', '-movflags', '+faststart']), ('count-vp9.webm', ['-c:v', 'libvpx-vp9', '-deadline', 'realtime', '-cpu-used', '8', '-g', '60', '-b:v', '2M']),
  ('count-hevc.mp4', ['-c:v', 'libx265', '-preset', 'veryfast', '-tag:v', 'hvc1', '-x265-params', 'log-level=error:keyint=60:min-keyint=60:scenecut=0:bframes=3:open-gop=1', '-crf', '20', '-movflags', '+faststart']),
  ('count-hevc10.mp4', ['-c:v', 'libx265', '-preset', 'ultrafast', '-tag:v', 'hvc1', '-x265-params', 'log-level=error:keyint=60:bframes=3', '-crf', '20', '-movflags', '+faststart'])]:
    if len(sys.argv) > 1 and not any(x in name for x in sys.argv[1:]): continue
    q = subprocess.Popen(['ffmpeg', '-v', 'error', '-y', '-f', 'rawvideo', '-pix_fmt', 'yuv420p', '-s', f'{W}x{H}', '-r', '60', '-i', '-'] + hd + how + ['-pix_fmt', 'yuv420p10le' if '10' in name else 'yuv420p', 'site/films/' + name], stdin=subprocess.PIPE)
    for f in frames(): q.stdin.write(f)
    q.stdin.close(); print(name, q.wait())
