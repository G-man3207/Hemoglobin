# client.py HEMO: a client made with the kit for Python of the protocol's own authors (pip install mcp): the four tools, a form that is filled in and sent, a question to the page, a mistake, and how long each took.
import asyncio, sys, time
from mcp import ClientSession, StdioServerParameters
from mcp.client.stdio import stdio_client
PAGE = "data:text/html;charset=utf-8,<title>Käufer</title><form onsubmit=\"event.preventDefault(); document.body.append('Welcome, ' + email.value)\"><label>Email <input id=email></label><button>Join</button></form>"
async def main():
    async with stdio_client(StdioServerParameters(command=sys.argv[1], args=['mcp'])) as (r, w), ClientSession(r, w) as s:
        t = time.time(); about = await s.initialize(); info = getattr(about, 'serverInfo', None) or getattr(about, 'server_info', None); print('  begins after %.0f ms: %s' % ((time.time() - t) * 1000, info))
        print('  tools:', ', '.join(x.name for x in (await s.list_tools()).tools))
        for name, args in [('open', {'url': PAGE}), ('do', {'steps': [['fill', 'Email', 'ada@example.com'], ['click', 'Join']]}), ('look', {'what': 'snapshot'}), ('eval', {'script': 'document.title + " " + location.protocol'}), ('do', {'steps': [['click', 'Nowhere']]})]:
            t = time.time(); a = await s.call_tool(name, args); print('  %s, %.0f ms%s: %s' % (name, (time.time() - t) * 1000, ', an error' if getattr(a, 'isError', getattr(a, 'is_error', False)) else '', ' | '.join(''.join(getattr(c, 'text', '') for c in a.content).split('\n'))[:400]))
asyncio.run(main())
