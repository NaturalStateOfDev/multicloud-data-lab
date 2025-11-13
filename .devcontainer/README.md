# Devcontainer — databricks_agenticai

This devcontainer provides a reproducible development environment for new engineers working on this repository. It is designed to be idempotent, secure (non-root `vscode` user), and modular.

Key tools available
- terraform (pinned via build arg TERRAFORM_VERSION)
- azure-cli (installed from Microsoft apt repo)
- python3, pip, virtualenv
- databricks-cli (pip)
- git, docker CLI (client), jq, make, build-essential

How to open
1. Install Docker on your host and ensure it is running.
2. From VS Code: Remote - Containers -> Open Folder in Container and select this repo.

Build args & quick customization
- To change pinned versions, edit the `build.args` in `.devcontainer/devcontainer.json`.
- You can also build the Dockerfile directly for debugging:

```bash
docker build -t databricks_agenticai_dev .devcontainer --build-arg TERRAFORM_VERSION=1.5.9 --build-arg PYTHON_VERSION=3.10
```

Security / credentials
- Do not bake credentials into the image.
- Use `az login` (device code or service principal) after opening the devcontainer. For CI / prebuild, prefer service principal environment variables: `ARM_CLIENT_ID`, `ARM_CLIENT_SECRET`, `ARM_TENANT_ID`, `ARM_SUBSCRIPTION_ID`.
- We mount `~/.gitconfig` and `~/.ssh` read-only by default for developer convenience. If you prefer not to mount them, remove the corresponding `runArgs` entry.

Verification steps
After opening the devcontainer (or after `postCreateCommand` completes), run:

```bash
az --version
terraform version
python3 --version
pip show databricks-cli
git --version
# terraform init smoke test (from repo root)
cd infra/example || true
terraform init -input=false

# TF plugin cache location
echo $TF_PLUGIN_CACHE_DIR
ls -la $TF_PLUGIN_CACHE_DIR || true
```

CI / Prebuild recommendation
- Add a CI job that runs `docker build` with the same build args and executes `.devcontainer/verify.sh` in the built image to prevent regressions.

Where to change versions
- `.devcontainer/devcontainer.json` -> `build.args`
- `.devcontainer/Dockerfile` -> ADD/UPDATE install steps or new scripts under `.devcontainer/scripts/`

Extras
- Add `.devcontainer/FEATURES.md` describing adding dbt, spark, tflint, etc.
- Add a GitHub Actions workflow that builds the devcontainer and runs `.devcontainer/verify.sh`.
