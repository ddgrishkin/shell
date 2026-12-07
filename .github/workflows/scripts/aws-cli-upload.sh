#!/usr/bin/env bash
#
# Uploads build artifacts to an S3-compatible Object Storage bucket.
# Invoked by .github/workflows/publish-cdn.yml, which installs and configures
# the AWS CLI before this script runs.
#
# Expected environment variables:
#   ARTIFACTS - newline-separated list of directories and files to upload
#   TARGET    - target directory inside the bucket; web/shell/ is always prepended
#   ENDPOINT  - S3-compatible Object Storage endpoint URL
#   BUCKET    - target bucket name
#   DELETE    - "true" to delete objects missing from the source (optional)
set -euo pipefail

# Installation and credentials live in the calling workflow, so fail fast with a
# clear message instead of a bare "command not found".
if ! command -v aws >/dev/null 2>&1; then
  echo "::error::AWS CLI is not installed. Install and configure it before running this script."
  exit 1
fi

delete_flag=''
[ "${DELETE:-false}" = 'true' ] && delete_flag='--delete'

# Normalize the target prefix: exactly one leading slash, no trailing slash.
target="/${TARGET#/}"
target="${target%/}"

# Every artifact is always published under the web/shell/ prefix.
target="/web/shell${target}"

while IFS= read -r line; do
  # Trim surrounding whitespace from the path.
  path="${line#"${line%%[![:space:]]*}"}"
  path="${path%"${path##*[![:space:]]}"}"
  [ -z "$path" ] && continue
  path="${path#./}"
  path="${path%/}"

  if [ -d "$path" ]; then
    echo "Syncing directory ${path} -> s3://${BUCKET}${target}"
    aws s3 sync "$path" "s3://${BUCKET}${target}" \
      --endpoint-url "$ENDPOINT" ${delete_flag}
  elif [ -f "$path" ]; then
    echo "Uploading file ${path} -> s3://${BUCKET}${target}/${path##*/}"
    aws s3 cp "$path" "s3://${BUCKET}${target}/${path##*/}" \
      --endpoint-url "$ENDPOINT"
  else
    echo "::warning::Artifact not found: ${path}"
  fi
done <<< "$ARTIFACTS"
