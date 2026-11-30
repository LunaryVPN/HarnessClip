"""Start HarnessClip: local server on 127.0.0.1 and open it in the browser."""
import threading
import webbrowser

from bottle import run

from harness.server import app

HOST, PORT = "127.0.0.1", 8765

if __name__ == "__main__":
    threading.Timer(1.0, lambda: webbrowser.open(f"http://{HOST}:{PORT}/")).start()
    run(app, host=HOST, port=PORT, quiet=True)
