#!/usr/bin/env bash
#
# Configures AWS CLI for Yandex Object Storage.
# Invoked by .github/workflows/publish-cdn.yml after install-aws-cli.sh.
#
# Follows the Yandex Cloud guide:
# https://yandex.cloud/ru/docs/storage/tools/aws-cli
#
# Expected environment variables:
#   AWS_ACCESS_KEY_ID     - Object Storage static access key ID
#   AWS_SECRET_ACCESS_KEY - Object Storage static access key secret
#   AWS_REGION            - region; ru-central1 for Yandex Object Storage
#   ENDPOINT              - S3-compatible Object Storage endpoint URL
set -euo pipefail

: "${AWS_ACCESS_KEY_ID:?AWS_ACCESS_KEY_ID is required}"
: "${AWS_SECRET_ACCESS_KEY:?AWS_SECRET_ACCESS_KEY is required}"
: "${AWS_REGION:?AWS_REGION is required}"
: "${ENDPOINT:?ENDPOINT is required}"

# Write the same files `aws configure` produces: a static access key, the
# region ru-central1, and the Object Storage endpoint.
mkdir -p "$HOME/.aws"
{
  printf '[default]\n'
  printf 'aws_access_key_id = %s\n' "$AWS_ACCESS_KEY_ID"
  printf 'aws_secret_access_key = %s\n' "$AWS_SECRET_ACCESS_KEY"
} > "$HOME/.aws/credentials"
{
  printf '[default]\n'
  printf 'region = %s\n' "$AWS_REGION"
  printf 'endpoint_url = %s\n' "$ENDPOINT"
} > "$HOME/.aws/config"
chmod 600 "$HOME/.aws/credentials" "$HOME/.aws/config"

echo "AWS CLI configured for region ${AWS_REGION}"
