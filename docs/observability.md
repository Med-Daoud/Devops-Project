# Observability Guide

This project implements all three pillars of observability: **Metrics**, **Structured Logs**, and **Distributed Tracing**, visualized with **Prometheus**, **Grafana**, and **Jaeger**.

## 1. Metrics (Prometheus)
- Exposed at `GET /metrics` via Spring Boot Actuator + Micrometer Prometheus Registry (`management.endpoints.web.path-mapping.prometheus: metrics`).
- Histograms enabled (`management.metrics.distribution.percentiles-histogram.http.server.requests: true`).
- Scraped every 10s by Prometheus (`observability/prometheus/prometheus.yml`).

Key metrics recorded automatically:
- `http_server_requests_seconds_count{application="task-api",method,status,uri}` — total HTTP requests & status codes
- `http_server_requests_seconds_sum{...}` — cumulative response duration
- `http_server_requests_seconds_bucket{...,le}` — histogram buckets for p50/p95/p99 latency

## 2. Structured JSON Logging
Configured in `src/main/resources/logback-spring.xml` using `logstash-logback-encoder`:
- Outputs single-line JSON to `stdout` with `timestamp`, `level`, `logger`, `thread`, `message`, `service`, `request_id`, and OpenTelemetry `traceId`/`spanId` (when tracing is active).
- `RequestLoggingFilter` logs incoming requests and completed responses with HTTP status code and `duration_ms`.
- `ApiExceptionHandler` logs unhandled errors without exposing stack traces to clients.

Inspect logs:
```bash
docker compose logs -f task-api
```

## 3. Distributed Tracing (OpenTelemetry + Jaeger)
- Uses `micrometer-tracing-bridge-otel` and `opentelemetry-exporter-otlp`.
- In `docker-compose.yml`, tracing is enabled (`OTEL_TRACING_ENABLED=true`, `OTEL_SAMPLING_PROBABILITY=1.0`) and exported via OTLP HTTP to `http://jaeger:4318/v1/traces`.
- Inspect traces:
  1. Start the stack: `docker compose up --build -d`
  2. Send a few requests to `http://localhost:8080/tasks`
  3. Open Jaeger UI at `http://localhost:16686`
  4. Select service `task-api` → click **Find Traces** → inspect span latency and HTTP tags.

## 4. Grafana Dashboard
Auto-provisioned from `observability/grafana/dashboards/task-api-dashboard.json` (UID: `task-api-observability`).

Panels included:
1. **Total Requests** (stat)
2. **Requests per Second** (stat)
3. **HTTP Error Rate (4xx/5xx %)** (stat with thresholds)
4. **Average Response Time (ms)** (stat)
5. **Request Duration Percentiles (p50 / p95 / p99)** (time series)
6. **Requests per Second by Status Code** (time series)

Open `http://localhost:3000` (default `admin` / `admin`) → **Dashboards → DevOps Project → Task API - Observability Dashboard**.
