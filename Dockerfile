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

# اختبار الشاشة الوهمية ومكتبة pyautogui قبل تشغيل main.py
CMD ["xvfb-run", "-a", "--server-args=-screen 0 1920x1080x24", "sh", "-c", "python -c 'import os, pyautogui; print(\"=== TEST SUCCESS: DISPLAY =\", os.environ.get(\"DISPLAY\"), \"| SCREEN SIZE =\", pyautogui.size(), \"===\")' && python main.py"]
