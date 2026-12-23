"""Band levels of whatever the speakers are playing, served to the widget on 127.0.0.1.

Reads the output monitor (not the microphone). Quits when the widget stops asking.
"""
import array
import cmath
import math
import subprocess
import threading
import time
from http.server import BaseHTTPRequestHandler, HTTPServer

PORT, RATE, SIZE, BANDS = 47831, 22050, 735, 16
N = 1024                                          # transform length (frames are zero-padded)
EDGES = [50 * (10000 / 50) ** (i / BANDS) for i in range(BANDS + 1)]
BINS = []
for lo, hi in zip(EDGES, EDGES[1:]):
    first = max(1, round(lo * N / RATE))
    BINS.append(range(first, max(first + 1, round(hi * N / RATE))))
WINDOW = [0.5 - 0.5 * math.cos(2 * math.pi * i / (SIZE - 1)) for i in range(SIZE)]
ORDER = [int(f"{i:010b}"[::-1], 2) for i in range(N)]
TWIDDLE = [cmath.exp(-2j * math.pi * k / N) for k in range(N // 2)]


def fft(values):
    out = [values[i] for i in ORDER]
    size = 2
    while size <= N:
        half, stride = size // 2, N // size
        for start in range(0, N, size):
            for k in range(half):
                i = start + k
                t = TWIDDLE[k * stride] * out[i + half]
                out[i + half] = out[i] - t
                out[i] += t
        size *= 2
    return out


def analyse(samples):
    """Loudness of each band, 0..1 on a decibel scale (strongest frequency in the band)."""
    data = [s * w / 32768 for s, w in zip(samples, WINDOW)]
    spectrum = fft(data + [0.0] * (N - len(data)))
    out = []
    for i, bins in enumerate(BINS):
        amp = max(abs(spectrum[k]) for k in bins) * 4 / SIZE
        db = 20 * math.log10(amp + 1e-9) + i * 1.2    # lift the quieter high end
        out.append(max(0.0, min(1.0, (db + 52) / 42)))
    return out


def main():
    state = {"levels": [0.0] * BANDS, "asked": time.monotonic()}

    class Handler(BaseHTTPRequestHandler):
        def do_GET(self):
            state["asked"] = time.monotonic()
            body = ",".join(f"{v:.2f}" for v in state["levels"]).encode()
            self.send_response(200)
            self.send_header("Content-Length", str(len(body)))
            self.end_headers()
            self.wfile.write(body)

        def log_message(self, *args):
            pass

    try:
        server = HTTPServer(("127.0.0.1", PORT), Handler)
    except OSError:
        return                                        # already running
    threading.Thread(target=server.serve_forever, daemon=True).start()

    def record():
        return subprocess.Popen(
            ["parec", "-d", "@DEFAULT_MONITOR@", "--format=s16le", f"--rate={RATE}",
             "--channels=1", "--latency-msec=30"], stdout=subprocess.PIPE)

    rec = record()
    try:
        while time.monotonic() - state["asked"] < 5:
            chunk = rec.stdout.read(SIZE * 2)
            if len(chunk) < SIZE * 2:                 # output device changed or vanished
                rec.kill()
                rec.wait()
                time.sleep(1)
                rec = record()
                continue
            state["levels"] = analyse(array.array("h", chunk))
    finally:
        rec.kill()
        rec.wait()


if __name__ == "__main__":
    main()
