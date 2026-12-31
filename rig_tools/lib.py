import os as _os
PORT=int(_os.environ.get('RPORT','8123'))
import http.server,threading,functools,base64,io,os
from playwright.sync_api import sync_playwright
from PIL import Image
class H(http.server.SimpleHTTPRequestHandler):
    def log_message(self,*a): pass
def serve(root='/home/claude'):
    os.makedirs('/home/claude/srv',exist_ok=True)
    s=http.server.ThreadingHTTPServer(('127.0.0.1',PORT),functools.partial(H,directory='/home/claude/render')); threading.Thread(target=s.serve_forever,daemon=True).start(); return s
def page(p):
    b=p.chromium.launch(executable_path='/usr/bin/google-chrome',args=['--use-gl=angle','--use-angle=swiftshader','--enable-unsafe-swiftshader','--ignore-gpu-blocklist'])
    pg=b.new_page(); pg.on('console',lambda m:print('JS',m.text[:300]) if m.type=='error' else None); pg.goto(f'http://127.0.0.1:{PORT}/page.html'); pg.wait_for_function('window.ready===1'); return b,pg
def img(d): return Image.open(io.BytesIO(base64.b64decode(d.split(',')[1])))
