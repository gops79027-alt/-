from http.server import SimpleHTTPRequestHandler, ThreadingHTTPServer
from pathlib import Path
from functools import partial
from urllib.parse import urlsplit
root = Path(__file__).parent / 'Web'
class Game(SimpleHTTPRequestHandler):
    def send_head(self):
        path = urlsplit(self.path).path
        if path == '/index.wasm' and 'gzip' in self.headers.get('Accept-Encoding',''):
            file = root/'index.wasm.gz'
            if file.exists():
                self.send_response(200)
                self.send_header('Content-Type','application/wasm')
                self.send_header('Content-Encoding','gzip')
                self.send_header('Vary','Accept-Encoding')
                self.send_header('Content-Length',str(file.stat().st_size))
                self.end_headers()
                return file.open('rb')
        return super().send_head()
    def list_directory(self,path):
        return self.send_error(404)
ThreadingHTTPServer(('127.0.0.1',3000),partial(Game,directory=str(root))).serve_forever()
