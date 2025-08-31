# Dockerfile
FROM python:3.12-slim

LABEL org.opencontainers.image.source="https://example.com/your-repo"

ENV PYTHONDONTWRITEBYTECODE=1 \
    PYTHONUNBUFFERED=1

WORKDIR /app

# TODO - check for directly passing requirements.txt file in docker instead of depending on uv.lock
# copy uv.lock (pip-compatible)
COPY uv.lock pyproject.toml ./

# Install deps directly from lockfile
RUN pip install --no-cache-dir -r <(uv export --format=requirements)

# copy source code
COPY src/ ./src/

EXPOSE 80

# Production server with multiple workers
CMD ["gunicorn", "-k", "uvicorn.workers.UvicornWorker", "-w", "4", "-b", "0.0.0.0:80", "app.main:app"]
