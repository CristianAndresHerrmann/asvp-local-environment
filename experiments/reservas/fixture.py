"""API descartable de reservas con variantes funcionales controladas."""
import json
import sys
from http.server import BaseHTTPRequestHandler, HTTPServer

class Reservas(BaseHTTPRequestHandler):
    def log_message(self, *args):
        pass

    def reply(self, code, payload):
        body = json.dumps(payload).encode()
        self.send_response(code)
        self.send_header("Content-Type", "application/json")
        self.send_header("Content-Length", str(len(body)))
        self.end_headers()
        self.wfile.write(body)

    def do_GET(self):
        if self.path != "/disponibilidad":
            return self.reply(404, {})
        if self.server.variant == "lectura_parcial" and self.server.processed:
            return self.reply(200, {"plazas": None})
        self.reply(200, {"plazas": self.server.stock})

    def do_POST(self):
        if self.path != "/reservas":
            return self.reply(404, {})
        n = json.loads(self.rfile.read(int(self.headers["Content-Length"])))["plazas"]
        limit = 2 if self.server.variant == "frontera" else 3
        accepted = 1 <= n <= min(limit, self.server.stock)
        if accepted:
            self.server.stock -= n
        elif self.server.variant == "efecto":
            self.server.stock -= 1
        self.server.processed = True
        self.reply(201 if accepted else 409,
                   {"resultado": "aceptada" if accepted else "rechazada"})

if __name__ == "__main__":
    variant = sys.argv[1]
    if variant == "indisponible":
        sys.exit("preparación interrumpida deliberadamente")
    with HTTPServer(("127.0.0.1", 0), Reservas) as server:
        server.variant = variant
        server.stock = 10
        server.processed = False
        print(server.server_port, flush=True)
        server.serve_forever()
