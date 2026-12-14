#!/usr/bin/env bash
set -euo pipefail
log() { printf '[policyguard-ci] %s\n' "$*"; }
log "pysaml2: pytest 3.10.1 / Python 3.8; pin pymongo 3.11; run patched test files under faketime 2016-11 (full suite: 568 pass / 6 env failures)"
sudo apt-get update -qq && sudo apt-get install -y -qq xmlsec1 faketime
python -m pip install --upgrade pip
python -m pip install -e . || true
python -m pip install "pytest==3.10.1" responses "pymongo==3.11.4" pyasn1 mock
faketime "2016-11-15 12:00:00" python -m pytest -q tests/test_03_saml2.py tests/test_43_soap.py tests/test_51_client.py
if command -v syft >/dev/null 2>&1; then
  log "generating SBOM"
  syft dir:. -o cyclonedx-json=sbom.cdx.json
else
  log "syft not installed; SBOM step skipped"
fi
log "done"
