FROM python:3.12.16-slim AS builder
WORKDIR /avi_server
RUN python -m venv /opt/venv
ENV PATH="/opt/venv/bin:$PATH"
COPY requirements.txt .
RUN pip install --no-cache-dir -r requirements.txt

FROM python:3.12.16-slim AS final
WORKDIR /avi_server
COPY --from=builder /opt/venv /opt/venv
ENV PATH="/opt/venv/bin:$PATH"
COPY fake_server.py vs_status.json healthcheck.py ./
RUN useradd --system --no-create-home --shell /usr/sbin/nologin appuser
USER appuser
HEALTHCHECK --interval=30s --timeout=5s CMD ["python", "healthcheck.py"]
CMD ["python", "fake_server.py"]

FROM python:3.12.16-slim AS client
WORKDIR /avi_server
COPY --from=builder /opt/venv /opt/venv
ENV PATH="/opt/venv/bin:$PATH"
COPY classifier.py client.py config.py csv_report.py exceptions.py labels.py loader.py main.py models.py summary.py config_for_docker.json ./

FROM client AS test
COPY test_*.py ./