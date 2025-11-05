#!/usr/bin/env bash
set -euo pipefail

# Create a user-level git config inside the container from environment variables
# This runs at post-create time (as the `vscode` user) and avoids mounting
# host ~/.gitconfig into the container.

: "${HOME:?HOME not set}"

GITCONFIG_PATH="$HOME/.gitconfig"

if [ -f "$GITCONFIG_PATH" ]; then
  echo ".$(basename "$GITCONFIG_PATH") already exists, skipping creation"
  exit 0
fi

if [ -z "${GIT_USER_NAME:-}" ] || [ -z "${GIT_USER_EMAIL:-}" ]; then
  echo "GIT_USER_NAME and/or GIT_USER_EMAIL not set; skipping gitconfig creation"
  echo "To create one, set these env vars on your host and map them into the container (see README)"
  exit 0
fi

echo "Creating $GITCONFIG_PATH from environment variables"
cat > "$GITCONFIG_PATH" <<EOF
[user]
    name = ${GIT_USER_NAME}
    email = ${GIT_USER_EMAIL}
EOF

if [ -n "${GIT_SIGNING_KEY:-}" ]; then
  cat >> "$GITCONFIG_PATH" <<EOF
[user]
    signingkey = ${GIT_SIGNING_KEY}
[commit]
    gpgsign = true
EOF
fi

echo "Created $GITCONFIG_PATH"

exit 0
