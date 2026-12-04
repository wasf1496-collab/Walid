FROM python:3.11-slim

# تثبيت متصفح Chromium و ChromeDriver
RUN apt-get update && apt-get install -y \
    chromium \
    chromium-driver \
    && rm -rf /var/lib/apt/lists/*

WORKDIR /app
COPY requirements.txt .
RUN pip install --no-cache-dir -r requirements.txt

COPY . .

# غيّر كلمة main.py أدناه إلى اسم ملف البايثون الأساسي لديك
CMD ["python", "main.py"]
