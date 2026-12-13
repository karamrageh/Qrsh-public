#!/usr/bin/env bash
# Publish the QRSH Sprint 1 Hotfix 02 pre-release to GitHub.
#
# Required environment:
#   GITHUB_TOKEN   a token with permission to create releases / upload assets
#   GITHUB_REPO    owner/repo of the EXISTING repository, e.g. owner/Qrsh
# Optional:
#   GITHUB_DRAFT=1      create the release as a pre-release (default: pre-release)
#
# Usage (from the repository root):
#   GITHUB_TOKEN=... GITHUB_REPO=owner/repo ./scripts/publish_github_release_hotfix02.sh
#
# The token is never written to a file or committed.

set -euo pipefail

REPO="${GITHUB_REPO:?Set GITHUB_REPO to the existing owner/repo GitHub repository}"
TAG="QRSH-Sprint1-Hotfix02"
TITLE="QRSH Sprint 1 Hotfix 02 (pre-release)"
TARGET_COMMITISH="${QRSH_TARGET_COMMIT:-3a3a198}"
API="https://api.github.com/repos/${REPO}"

: "${GITHUB_TOKEN:?Set GITHUB_TOKEN to a token with release write permission}"

if [[ -z "${REPO}" || "${REPO}" != */* ]]; then
  echo "GITHUB_REPO must be in owner/repo format" >&2
  exit 1
fi

ASSETS=(
  "artifacts/QRSH-Sprint1-Hotfix02-arm64-debug.apk"
  "artifacts/QRSH-Sprint1-Hotfix02-source.zip"
  "artifacts/QRSH-Sprint1-Hotfix02.bundle"
  "artifacts/QRSH-Sprint1-Hotfix02-checksums.txt"
)
for asset in "${ASSETS[@]}"; do
  [[ -f "${asset}" ]] || { echo "Missing asset: ${asset}" >&2; exit 1; }
done

NOTES="artifacts/QRSH-Sprint1-Hotfix02-RELEASE_NOTES.md"
[[ -f "${NOTES}" ]] || { echo "Missing notes: ${NOTES}" >&2; exit 1; }

auth_header=( -H "Authorization: Bearer ${GITHUB_TOKEN}" -H "Accept: application/vnd.github+json" )

code="$(curl -sS -o /dev/null -w '%{http_code}' "${auth_header[@]}" "${API}")"
if [[ "${code}" != "200" ]]; then
  echo "ERROR: could not reach ${API} (HTTP ${code}). Check GITHUB_TOKEN and GITHUB_REPO." >&2
  exit 1
fi

python3 - "${NOTES}" "${TARGET_COMMITISH}" "${TAG}" "${TITLE}" > /tmp/qrsh-hf02-release.json <<'PY'
import json, pathlib, sys
notes_path, target, tag, title = sys.argv[1:5]
notes = pathlib.Path(notes_path).read_text()
print(json.dumps({
    "tag_name": tag,
    "name": title,
    "body": notes,
    "target_commitish": target,
    "prerelease": True,
    "draft": False,
}))
PY

create_code="$(curl -sS -o /tmp/qrsh-hf02-release-response.json -w '%{http_code}' -X POST \
  "${auth_header[@]}" -H 'Content-Type: application/json' \
  --data-binary @/tmp/qrsh-hf02-release.json "${API}/releases")"

if [[ "${create_code}" == "201" ]]; then
  echo "Release created."
else
  echo "ERROR creating release (HTTP ${create_code}):" >&2
  cat /tmp/qrsh-hf02-release-response.json >&2
  exit 1
fi

upload_url="$(python3 -c 'import json;print(json.load(open("/tmp/qrsh-hf02-release-response.json"))["upload_url"])')"
upload_base="${upload_url%%\{*\}}"

for asset in "${ASSETS[@]}"; do
  echo "Uploading ${asset} ..."
  code="$(curl -sS -o /dev/null -w '%{http_code}' -X POST \
    "${auth_header[@]}" -H 'Content-Type: application/octet-stream' \
    --data-binary "@${asset}" "${upload_base}?name=${asset##*/}")"
  if [[ "${code}" != "201" ]]; then
    echo "ERROR uploading ${asset} (HTTP ${code})" >&2
    exit 1
  fi
done

echo "Release published: https://github.com/${REPO}/releases/tag/QRSH-Sprint1-Hotfix02"
