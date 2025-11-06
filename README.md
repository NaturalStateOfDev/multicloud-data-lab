# Summary
`muticloud-data-lab` demonstrates domain knowledge for end-to-end and partial pipelines across a variety of technologies. The goal is to populate a sample data lake using the medallion (bronze/silver/gold) architecture. It ingests diverse sources across Azure (with planned AWS/GCP support), demonstrates Delta-based staging, transformation, and serving layers, and includes CI-friendly pipeline patterns plus reproducible infrastructure examples for building and validating scalable data engineering workflows.

# Agentic AI/LLM Prompting
For demonstration purposes, in this repository, you'll find some example prompts used to generate this repository. Generally, there will be a pre-prompt, that instructs the LLM to craft a better prompt. This takes advantage of recent enchancements in the GPT-5 models around meta-prompting, delivering a much better response.

# Development

## The Developer Workflow features in this repository
### Visual Studio Code - Tasks
With the default keybind of `Ctrl + Shift + P`, you can select `Tasks: Run Task`.

#### Task - Docker: Build Dev Container (with cache)
Executes a scripted docker build command that does not bypass caching, allowing a quick rebuild of the docker dev container

#### Task - Docker: Build Dev Container (without catch)
Executes a scripted docker build command that does not utilize caching. This is used if something substational in the Dockerfile (i.e. a tool version change) and utilizing the cache will lead to errors.

## Expectations
- GPT-5 mini or higher
- Ubuntu (25.10 but any recent version will work)
- Visual Studio Code
- Docker Desktop installed & running

## Optional Requirements
- Atleast one cloud account of Azure, AWS or GCP, for upstream dependencies

# Development Setup Guide
Follow the step by step [docs/Development Setup Guide](./docs/dev_setup.md) to get started!

# Devcontainer: providing secrets and git config
If you want the container to have a user-level Git config (so commits inside the container use your name/email) or to provide secrets (for example a Databricks PAT), follow these steps:

1. Export the secret(s) on your host machine. For example:

```bash
export GIT_USER_NAME="Your Name"
export GIT_USER_EMAIL="you@example.com"
# export DATABRICKS_TOKEN="<your-pat>"
```

2. Map those host environment variables into the devcontainer by editing `.devcontainer/devcontainer.json` and adding entries under `remoteEnv` that reference the host variables using `${localEnv:...}`. Example:

```json
"remoteEnv": {
	"TF_PLUGIN_CACHE_DIR": "/work/.terraform.d/plugin-cache",
	"GIT_USER_NAME": "${localEnv:GIT_USER_NAME}",
	"GIT_USER_EMAIL": "${localEnv:GIT_USER_EMAIL}",
	"DATABRICKS_TOKEN": "${localEnv:DATABRICKS_TOKEN}"
}
```

3. Rebuild / reopen the devcontainer so VS Code uses the updated environment mapping. On first container start the repository's `postCreateCommand` will run a helper script which creates `/home/vscode/.gitconfig` inside the container from `GIT_USER_NAME` and `GIT_USER_EMAIL` if those variables are provided. This avoids bind-mounting your host `~/.gitconfig` and keeps secrets out of the repository.

Notes and security
- For secrets (tokens, keys), prefer setting them as host environment variables and mapping them into the container using `${localEnv:...}` in `devcontainer.json`; this avoids committing secrets to the repo.
- On CI you should provide secrets via the CI provider's secret mechanism and map them into the container similarly (or use the CI/CD runtime's environment injection).
- If you prefer to mount your host `~/.gitconfig` file directly, ensure it's a file (not a directory) and you understand that it will make your container's git user configuration mirror your host exactly.
