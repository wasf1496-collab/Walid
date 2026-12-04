FROM selenium/standalone-chrome:latest

USER root

RUN apt-get update && apt-get install -y \
    python3-pip \
    python3-tk \
    python3-dev \
    && rm -rf /var/lib/apt/lists/*

WORKDIR /app
COPY requirements.txt .
RUN pip3 install --no-cache-dir --break-system-packages -r requirements.txt

COPY . .

CMD ["python3", "runner.py"]
