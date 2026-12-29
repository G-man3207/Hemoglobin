# dress.py HEMO.EXE: what tools/pack.py is to do besides: Windows 11 makes no terminal for whoever starts this file from a folder. The rest of the manifest stays.
import ctypes, re, sys, time
from ctypes import c_void_p, c_uint16, c_uint32
from pathlib import Path
hemo = Path(sys.argv[1]); kernel = ctypes.WinDLL('kernel32'); kernel.BeginUpdateResourceW.restype = c_void_p; kernel.BeginUpdateResourceW.argtypes = [ctypes.c_wchar_p, c_uint32]
kernel.UpdateResourceW.argtypes = [c_void_p, c_void_p, c_void_p, c_uint16, ctypes.c_char_p, c_uint32]; kernel.EndUpdateResourceW.argtypes = [c_void_p, c_uint32]
was = re.search(rb'<\?xml[^<]*<assembly.*?</assembly>', hemo.read_bytes(), re.S)[0]
data = was.replace(b'</windowsSettings>', b'<consoleAllocationPolicy xmlns="http://schemas.microsoft.com/SMI/2024/WindowsSettings">detached</consoleAllocationPolicy></windowsSettings>')
assert data != was
for _ in range(100):
    update = kernel.BeginUpdateResourceW(str(hemo), 0)
    if update and kernel.UpdateResourceW(update, 24, 1, 0x409, data, len(data)) and kernel.EndUpdateResourceW(update, 0): break
    time.sleep(0.2)
else: sys.exit('no')
print(f'manifest {len(was)} -> {len(data)} bytes, there {hemo.read_bytes().count(b"consoleAllocationPolicy")} times by name')
