FROM python:3.11-slim

RUN apt-get update && apt-get install -y \
    chromium \
    chromium-driver \
    xvfb \
    python3-tk \
    python3-dev \
    && rm -rf /var/lib/apt/lists/*

WORKDIR /app
COPY requirements.txt .
RUN pip install --no-cache-dir -r requirements.txt

COPY . .

# إنشاء ملف تشغيل مساعد لفتح المنفذ 10000 وإرسال الملفات للديسكورد
RUN printf 'import os, time, glob, uuid, threading, urllib.request\nfrom http.server import HTTPServer, BaseHTTPRequestHandler\n\nclass H(BaseHTTPRequestHandler):\n    def do_GET(self):\n        self.send_response(200)\n        self.end_headers()\n        self.wfile.write(b"OK")\n    def log_message(self, *a): pass\n\ndef watch():\n    w = "https://discord.com"\n    seen = {}\n    while True:\n        for f in glob.glob("*.txt") + glob.glob("*.csv") + glob.glob("*.json"):\n            if f == "requirements.txt": continue\n            m = os.path.getmtime(f)\n            if seen.get(f) != m and os.path.getsize(f) > 0:\n                seen[f] = m\n                b = uuid.uuid4().hex.encode()\n                body = b"--"+b+b"\\r\\nContent-Disposition: form-data; name=\\"file\\"; filename=\\""+f.encode()+b"\\"\\r\\nContent-Type: application/octet-stream\\r\\n\\r\\n"+open(f,"rb").read()+b"\\r\\n--"+b+b"--\\r\\n"\n                req = urllib.request.Request(w, data=body, headers={"Content-Type": "multipart/form-data; boundary="+b.decode(), "User-Agent": "Mozilla/5.0"})\n                try: urllib.request.urlopen(req)\n                except Exception as e: print("Webhook Error:", e)\n        time.sleep(5)\n\nthreading.Thread(target=watch, daemon=True).start()\nthreading.Thread(target=lambda: HTTPServer(("0.0.0.0", int(os.environ.get("PORT", 10000))), H).serve_forever(), daemon=True).start()\nimport main\n' > runner.py

CMD ["xvfb-run", "-a", "--server-args=-screen 0 1920x1080x24", "python", "runner.py"]
