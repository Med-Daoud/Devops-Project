#!/usr/bin/env bash
set -euo pipefail

TARGET_URL="${1:-http://host.docker.internal:8080}"
REPORT_DIR="security/reports"
mkdir -p "${REPORT_DIR}"

echo "Running OWASP ZAP baseline scan against ${TARGET_URL}..."
docker run --rm \
  -v "$(pwd)/${REPORT_DIR}:/zap/wrk:rw" \
  -v "$(pwd)/security/zap-rules.tsv:/zap/rules.tsv:ro" \
  ghcr.io/zaproxy/zaproxy:stable \
  zap-baseline.py \
  -t "${TARGET_URL}" \
  -c /zap/rules.tsv \
  -r zap-report.html \
  -J zap-report.json \
  -I

echo "Reports generated in ${REPORT_DIR}/zap-report.html and ${REPORT_DIR}/zap-report.json"
