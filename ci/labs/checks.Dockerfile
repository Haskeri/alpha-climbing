FROM ghcr.io/astral-sh/ruff:0.11.13 AS ruff
FROM zricethezav/gitleaks:v8.24.3 AS leaks
FROM python:3.12-slim
COPY --from=ruff /ruff /usr/local/bin/ruff
COPY --from=leaks /usr/bin/gitleaks /usr/local/bin/gitleaks
WORKDIR /src
COPY server/requirements.txt /tmp/requirements.txt
RUN pip install --no-cache-dir -r /tmp/requirements.txt pglast==7.25
COPY . .
ENV PYTHONPATH=/src/server
