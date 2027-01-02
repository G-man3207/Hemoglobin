# uia.py NAME PROGRAM ARGS...: starts a browser with typed.html, goes from field to field by the keyboard, and writes down what UI Automation says of the one with the focus, and which events came since the step before. For
# access: the three differences in fields that NVDA hears between ours and Chrome (30 December). comtypes comes by pip.
import sys; sys.coinit_flags = 0
import ctypes, http.server, os, subprocess as sp, tempfile, threading, time
sys.stdout.reconfigure(encoding='utf-8'); HERE = os.path.dirname(os.path.abspath(__file__)); sys.path.insert(0, HERE); import hands as g
import comtypes, comtypes.client; comtypes.client.GetModule('UIAutomationCore.dll'); from comtypes.gen import UIAutomationClient as U
name, program, more = sys.argv[1], sys.argv[2], sys.argv[3:]; t0 = time.time(); came = []; lock = threading.Lock()
class Site(http.server.SimpleHTTPRequestHandler):
    def __init__(self, *a): super().__init__(*a, directory=HERE)
    def log_message(self, *a): pass
s = http.server.ThreadingHTTPServer(('127.0.0.1', 0), Site); threading.Thread(target=s.serve_forever, daemon=True).start()
A = comtypes.CoCreateInstance(U.CUIAutomation8._reg_clsid_, interface=U.IUIAutomation2, clsctx=comtypes.CLSCTX_INPROC_SERVER)
IDS = {v: k[4:-10] for k, v in vars(U).items() if k.startswith('UIA_') and k.endswith('PropertyId')}; EVENTS = {v: k[4:-7] for k, v in vars(U).items() if k.startswith('UIA_') and k.endswith('EventId')}
KINDS = {v: k[4:-13] for k, v in vars(U).items() if k.startswith('UIA_') and k.endswith('ControlTypeId')}; HAS = {k[4:-10]: v for k, v in vars(U).items() if k.startswith('UIA_Is') and k.endswith('AvailablePropertyId')}
def get(e, p):
    try: return e.GetCurrentPropertyValue(getattr(U, f'UIA_{p}PropertyId'))
    except Exception as x: return f'({type(x).__name__})'
def short(e):
    try: return f'{KINDS.get(e.CurrentControlType, e.CurrentControlType)} "{(e.CurrentName or "")[:40]}"'
    except Exception: return 'gone'
def note(x):
    with lock: came.append(f'{x}')
class Hears(comtypes.COMObject):
    _com_interfaces_ = [U.IUIAutomationFocusChangedEventHandler, U.IUIAutomationPropertyChangedEventHandler, U.IUIAutomationEventHandler]
    def IUIAutomationFocusChangedEventHandler_HandleFocusChangedEvent(self, e): note('focus ' + short(e)); return 0
    def IUIAutomationPropertyChangedEventHandler_HandlePropertyChangedEvent(self, e, p, v): note(f'{IDS.get(p, p)} = {v!r} of {short(e)}'); return 0
    def IUIAutomationEventHandler_HandleAutomationEvent(self, e, n): note(f'{EVENTS.get(n, n)} of {short(e)}'); return 0
def key(*ks): [g.press(k, 1) for k in ks]; time.sleep(.02); [g.press(k, 0) for k in reversed(ks)]; time.sleep(.05)
def write(text): [key(ord(c.upper())) if c.isalnum() else key(32) for c in text]
def look(what):
    time.sleep(1.2); e = A.GetFocusedElement(); print(f'--- {name}, {what}: {short(e)}', flush=True)
    print('   ', ', '.join(f'{p} {get(e, p)!r}' for p in ('LocalizedControlType', 'AriaRole', 'AriaProperties', 'AutomationId', 'ClassName', 'FrameworkId', 'ProviderDescription', 'HelpText', 'FullDescription', 'ItemStatus', 'IsRequiredForForm', 'IsDataValidForForm', 'IsEnabled', 'Orientation') if get(e, p) not in ('', None)))
    print('    has', ' '.join(sorted(k[2:].replace('PatternAvailable', '').replace('Available', '') for k, v in HAS.items() if e.GetCurrentPropertyValue(v))))
    print('   ', ', '.join(f'{p} {get(e, p)!r}' for p in ('ValueValue', 'ValueIsReadOnly', 'RangeValueValue', 'RangeValueIsReadOnly', 'RangeValueMinimum', 'RangeValueMaximum', 'RangeValueSmallChange', 'RangeValueLargeChange', 'LegacyIAccessibleRole', 'LegacyIAccessibleState', 'LegacyIAccessibleValue', 'LegacyIAccessibleDescription')))
    try:
        t = e.GetCurrentPattern(U.UIA_TextPatternId).QueryInterface(U.IUIAutomationTextPattern); r = t.GetSelection(); print(f'    text {t.DocumentRange.GetText(200)!r}, chosen {[r.GetElement(i).GetText(50) for i in range(r.Length)]}')
    except Exception as x: print('    text:', type(x).__name__)
    with lock: all = came[:]; came.clear()
    seen = []; [seen.append(x) for x in all if not seen or seen[-1] != x]; print('    since then:', ' | '.join(seen[:24]) or 'nothing', flush=True)
env = {**os.environ, 'LOCALAPPDATA': tempfile.mkdtemp()} if name == 'ours' else None
b = sp.Popen([program, *more, f'http://127.0.0.1:{s.server_address[1]}/typed.html'], env=env); h = Hears(); A.AddFocusChangedEventHandler(None, h); time.sleep(6)
w = g.u.GetForegroundWindow(); top = A.ElementFromHandle(ctypes.c_void_p(w)); print(f'=== {name}: {g.who()}', flush=True); r = g.frame(w)
A.AddPropertyChangedEventHandler(top, U.TreeScope_Subtree, None, h, [U.UIA_ValueValuePropertyId, U.UIA_RangeValueValuePropertyId, U.UIA_NamePropertyId, U.UIA_AriaPropertiesPropertyId, U.UIA_LegacyIAccessibleValuePropertyId])
for n in (U.UIA_Text_TextChangedEventId, U.UIA_Text_TextSelectionChangedEventId, U.UIA_TextEdit_TextChangedEventId): A.AddAutomationEventHandler(n, top, U.TreeScope_Subtree, None, h)
g.u.SetCursorPos(r[0] + 700, r[1] + 600); g.u.mouse_event(2, 0, 0, 0, 0); g.u.mouse_event(4, 0, 0, 0, 0); time.sleep(.5)
TAB, SHIFT, CTRL = 9, 0x10, 0x11
look('the page'); key(TAB); look('Tab to the name'); key(TAB); look('Tab to the number, empty'); write('42'); look('42 is typed'); key(TAB); look('Tab to the text area, empty'); key(SHIFT, TAB); look('back to the number, with 42'); key(0x26); look('arrow up there')
key(TAB); look('Tab to the text area again'); write('one two'); key(13); write('three'); look('two lines in it'); key(TAB); look('Tab to the editor, empty'); write('alpha beta'); look('two words in it'); key(TAB); look('Tab to the button')
sp.run(['taskkill', '/T', '/F', '/PID', str(b.pid)], capture_output=True)
