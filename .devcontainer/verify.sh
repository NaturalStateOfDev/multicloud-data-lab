#!/usr/bin/env bash
set -euo pipefail

# verify.sh - run acceptance checks and perform minimal post-create setup
# Usage:
#   ./verify.sh --setup    # create venv and pip install databricks-cli
#   ./verify.sh           # run verification checks

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

function setup() {
  echo "Running post-create setup: create venv and install python deps (user)"
  VENV_DIR="$HOME/.venvs/dev"
  if [ ! -d "$VENV_DIR" ]; then
    python3 -m venv "$VENV_DIR"
  fi
  # shellcheck disable=SC1090
  source "$VENV_DIR/bin/activate"
  pip install --upgrade pip setuptools wheel
  # Tooling is installed in the devcontainer image. If you need user-scoped tools
  # install them manually. We avoid installing CLIs here to keep the container
  # image as the single source of truth for tools and versions.
  :
  deactivate || true
  echo "setup: done"
}

function verify() {
  echo "\n1) Checking binaries and versions"
  echo "az: " && az --version | head -n1 || echo "az missing"
  echo "terraform: " && terraform version || echo "terraform missing"
  echo "python: " && python3 --version || echo "python missing"
  echo "databricks-cli: " && databricks -v || echo "databricks-cli not installed"
  echo "git: " && git --version || echo "git missing"

  echo "\n2) Terraform init smoke test (infra/example)"
  if [ -d "$(pwd)/infra/example" ]; then
    (cd infra/example && terraform init -input=false) || { echo "terraform init failed"; exit 2; }
    echo "terraform init succeeded"
  else
    echo "infra/example not present - skipping terraform init test"
  fi

  echo "\n3) TF plugin cache check"
  echo "TF_PLUGIN_CACHE_DIR=$TF_PLUGIN_CACHE_DIR"
  ls -la "$TF_PLUGIN_CACHE_DIR" || echo "TF plugin cache dir missing or empty"

  echo "\nAll checks completed"
}

if [ "${1:-}" = "--setup" ]; then
  setup
  exit 0
fi

verify
