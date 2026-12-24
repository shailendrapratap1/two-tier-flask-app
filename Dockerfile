# Use a slim Python image instead of the full Debian image (saves hundreds of MB)
FROM python:3.11-slim

# Prevent Python from buffering logs or writing .pyc files (saves memory/disk)
ENV PYTHONDONTWRITEBYTECODE=1 \
    PYTHONUNBUFFERED=1

WORKDIR /app

# Copy ONLY requirements.txt first so Docker caches this layer across code changes
COPY requirements.txt .

# Install only binary wheels when available (avoids memory-heavy C compilation)
# Use --no-cache-dir to keep the image small, or remove it if using BuildKit cache
RUN pip install --prefer-binary --no-cache-dir --default-timeout=100 -r requirements.txt

# Copy the rest of your app code after dependencies are installed
COPY . .

EXPOSE 5000

CMD ["python", "app.py"]
