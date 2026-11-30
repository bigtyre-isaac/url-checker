# Use a Python base image
FROM python:3.15.2-slim-trixie

LABEL org.opencontainers.image.source="https://github.com/bigtyre-isaac/url-checker"
LABEL org.opencontainers.image.title="URL Checker"
LABEL org.opencontainers.image.description="Monitors URL availability with a web dashboard, JSON status API, and Prometheus metrics."
LABEL org.opencontainers.image.vendor="Big Tyre Pty Ltd"

# Set working directory
WORKDIR /app

# Install dependencies
COPY requirements.txt /app/requirements.txt
RUN pip install --no-cache-dir --upgrade pip==26.3 \
    && pip install --no-cache-dir -r requirements.txt

# Copy application files
COPY app /app

# Expose the default port
EXPOSE 5000
EXPOSE 8001

# Start Gunicorn server with 4 worker processes and bind to port 5000
#CMD ["gunicorn", "-w", "4", "-b", "0.0.0.0:5000", "main:app"]
CMD ["sh", "-c", "python url_checker.py & gunicorn -w 4 -b 0.0.0.0:5000 main:app"]
