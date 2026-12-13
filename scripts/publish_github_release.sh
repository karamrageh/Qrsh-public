#!/usr/bin/env bash
# Publish the QRSH Sprint 1 Hotfix 01 pre-release to GitHub.
#
# Required environment:
#   GITHUB_TOKEN   a token with permission to create releases / upload assets
#   GITHUB_REPO    owner/repo, e.g. karamrageh/Qrsh   (default: karamrageh/Qrsh)
# Optional:
#   GITHUB_CREATE_REPO=1         create the repository first (user account only)
#   GITHUB_REPO_VISIBILITY=private|public   default: private
#
# Usage (from the repository root):
#   GITHUB_TOKEN=... GITHUB_REPO=owner/repo ./scripts/publish_github_release.sh
#
# The token is never written to a file or committed.

set -euo pipefail

REPO="${GITHUB_REPO:-karamrageh/Qrsh}"
TAG="QRSH-Sprint1-Hotfix01"
TITLE="QRSH Sprint 1 Hotfix 01 (pre-release)"
TARGET_COMMITISH="cc4ea6b"
API="https://api.github.com/repos/${REPO}"

: "${GITHUB_TOKEN:?Set GITHUB_TOKEN to a token with release write permission}"

if [[ -z "${REPO}" || "${REPO}" != */* ]]; then
  echo "GITHUB_REPO must be in owner/repo format" >&2
  exit 1
fi

ASSETS=(
  "artifacts/QRSH-Sprint1-Hotfix01-arm64-debug.apk"
  "artifacts/QRSH-Sprint1-Hotfix01-source.zip"
  "artifacts/QRSH-Sprint1-Hotfix01.bundle"
  "artifacts/QRSH-Sprint1-Hotfix01-checksums.txt"
)
for asset in "${ASSETS[@]}"; do
  [[ -f "${asset}" ]] || { echo "Missing asset: ${asset}" >&2; exit 1; }
done

NOTES="artifacts/QRSH-Sprint1-Hotfix01-RELEASE_NOTES.md"
[[ -f "${NOTES}" ]] || { echo "Missing notes: ${NOTES}" >&2; exit 1; }

auth_header=( -H "Authorization: Bearer ${GITHUB_TOKEN}" -H "Accept: application/vnd.github+json" )

if [[ "${GITHUB_CREATE_REPO:-0}" == "1" ]]; then
  repo_name="${REPO##*/}"
  visibility="${GITHUB_REPO_VISIBILITY:-private}"
  repo_payload="$(python3 - "${repo_name}" "${visibility}" <<'PY'
import json, sys
name, visibility = sys.argv[1], sys.argv[2]
print(json.dumps({
    'name': name,
    'description': 'QRSH Flutter application - Sprint 1 Hotfix 01',
    'private': visibility != 'public',
    'auto_init': False,
}))
PY
)"
  create_code="$(curl -sS -o /tmp/qrsh-github-create-repo.json -w '%{http_code}' -X POST \
    "${auth_header[@]}" -H 'Content-Type: application/json' \
    -d "${repo_payload}" https://api.github.com/user/repos)"
  case "${create_code}" in
    201) echo "Created repository ${REPO}" ;;
    422) echo "Repository ${REPO} already exists or name is unavailable" ;;
    *) echo "Repository creation failed: HTTP ${create_code}" >&2; cat /tmp/qrsh-github-create-repo.json >&2; exit 1 ;;
  esac
fi

repo_code="$(curl -sS -o /dev/null -w '%{http_code}' "${auth_header[@]}" "${API}")"
if [[ "${repo_code}" != "200" ]]; then
  echo "Cannot access GitHub repository ${REPO}: HTTP ${repo_code}" >&2
  echo "Check the repository URL and token permissions." >&2
  exit 1
fi

existing="$(curl -sS "${auth_header[@]}" "${API}/releases/tags/${TAG}")"
upload_url="$(python3 -c '
import json, sys
raw = sys.stdin.read().strip()
if not raw:
    print("")
    raise SystemExit
try:
    data = json.loads(raw)
except json.JSONDecodeError:
    print("")
    raise SystemExit
print(data.get("upload_url", ""))
' <<<"${existing}")"

if [[ -z "${upload_url}" ]]; then
  payload="$(python3 - "${TITLE}" "${TARGET_COMMITISH}" "${NOTES}" <<'PY'
import json, sys
title, target, notes_path = sys.argv[1], sys.argv[2], sys.argv[3]
with open(notes_path, encoding='utf-8') as f:
    body = f.read()
print(json.dumps({
    'tag_name': 'QRSH-Sprint1-Hotfix01',
    'name': title,
    'body': body,
    'target_commitish': target,
    'draft': False,
    'prerelease': True,
}))
PY
)"
  response="$(curl -sS -X POST "${auth_header[@]}" -H 'Content-Type: application/json' \
    -d "${payload}" "${API}/releases")"
  upload_url="$(python3 -c '
import json, sys
data = json.loads(sys.stdin.read())
if "message" in data and "upload_url" not in data:
    raise SystemExit("GitHub create-release failed: " + str(data["message"]))
print(data["upload_url"])
' <<<"${response}")"
  echo "Created pre-release ${TAG}"
else
  echo "Reusing existing pre-release ${TAG}"
fi

base_upload="${upload_url%%\{*}"
for asset in "${ASSETS[@]}"; do
  name="$(basename "${asset}")"
  code="$(curl -sS -o /dev/null -w '%{http_code}' -X POST \
    "${auth_header[@]}" -H 'Content-Type: application/octet-stream' \
    --data-binary "@${asset}" "${base_upload}?name=${name}")"
  echo "Uploaded ${name}: HTTP ${code}"
done

echo "Release page: https://github.com/${REPO}/releases/tag/${TAG}"
