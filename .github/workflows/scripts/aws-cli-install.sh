#!/usr/bin/env bash
#
# Installs AWS CLI v2 on the runner.
# Invoked by .github/workflows/publish-cdn.yml before configure-aws-cli.sh.
#
# Follows the official install guide:
# https://docs.aws.amazon.com/cli/latest/userguide/getting-started-install.html
set -euo pipefail

# Pick the installer that matches the runner architecture.
case "$(uname -m)" in
  x86_64) aws_arch='x86_64' ;;
  aarch64 | arm64) aws_arch='aarch64' ;;
  *)
    echo "::error::Unsupported architecture: $(uname -m)"
    exit 1
    ;;
esac

curl -fsSL "https://awscli.amazonaws.com/awscli-exe-linux-${aws_arch}.zip" -o awscliv2.zip
unzip -q awscliv2.zip
# --update lets the installer replace the preinstalled AWS CLI on the runner.
sudo ./aws/install --update
rm -rf aws awscliv2.zip

aws --version
