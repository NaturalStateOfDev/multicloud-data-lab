#!/usr/bin/env bash
set -euo pipefail

# Configure a user-level git config inside the container (runs as `vscode`)
# without relying on the host ~/.gitconfig. This keeps the container setup
# self-contained while still allowing GitHub access via SSH.

: "${HOME:?HOME not set}"

echo "Configuring git in ${HOME}"

# Configure identity when provided via env vars (optional but recommended)
if [ -n "${GIT_USER_NAME:-}" ]; then
  git config --global user.name "${GIT_USER_NAME}"
  echo "Configured git user.name from GIT_USER_NAME"
fi

if [ -n "${GIT_USER_EMAIL:-}" ]; then
  git config --global user.email "${GIT_USER_EMAIL}"
  echo "Configured git user.email from GIT_USER_EMAIL"
fi

# Force GitHub HTTPS remotes to use SSH so mounted host keys work seamlessly
git config --global --add url."git@github.com:".insteadOf "https://github.com/"
git config --global --add url."git@github.com:".insteadOf "https://www.github.com/"
echo "Ensured https://github.com remotes are rewritten to SSH"

# Optional signing configuration
if [ -n "${GIT_SIGNING_KEY:-}" ]; then
  git config --global user.signingkey "${GIT_SIGNING_KEY}"
  git config --global commit.gpgsign true
  echo "Configured git signing from GIT_SIGNING_KEY"
fi

exit 0
