# where.py PC...: in which library of Windows an address of a crash lies, and behind which name: they lie at the same place in all processes until the next start.
import ctypes, os, sys
import pefile
k = ctypes.WinDLL('kernel32'); k.LoadLibraryExW.restype = ctypes.c_void_p; k.LoadLibraryExW.argtypes = [ctypes.c_wchar_p, ctypes.c_void_p, ctypes.c_uint32]
names = ['ntdll', 'kernel32', 'kernelbase', 'winhttp', 'webio', 'ucrtbase', 'msvcrt', 'rpcrt4', 'combase', 'user32', 'gdi32', 'advapi32', 'sechost', 'ws2_32', 'crypt32', 'vcruntime140', 'jscript9', 'wininet', 'urlmon', 'mswsock']
for pc in (int(x, 16) for x in sys.argv[1:]):
    for n in names:
        path = os.path.join(os.environ['SystemRoot'], 'System32', n + '.dll'); base = os.path.exists(path) and k.LoadLibraryExW(path, None, 0)
        if not base: continue
        pe = pefile.PE(path, fast_load=True)
        if not base <= pc < base + pe.OPTIONAL_HEADER.SizeOfImage: continue
        pe.parse_data_directories([pefile.DIRECTORY_ENTRY['IMAGE_DIRECTORY_ENTRY_EXPORT']]); rva = pc - base
        near = max((s for s in pe.DIRECTORY_ENTRY_EXPORT.symbols if s.address <= rva), key=lambda s: s.address, default=None)
        print(f'{pc:x}: {n}.dll + {rva:x}, {near and near.name} + {near and rva - near.address:x}'); break
    else: print(f'{pc:x}: in none of them')
