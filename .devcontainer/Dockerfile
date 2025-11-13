# Use the Python image (PYTHON_VERSION controlled by build-arg in devcontainer.json)
ARG PYTHON_VERSION=3.11
FROM python:${PYTHON_VERSION}-slim

ARG TERRAFORM_VERSION=1.14.0-rc1
ARG HOST_UID=1000
ARG HOST_GID=1000

ENV DEBIAN_FRONTEND=noninteractive \
    TZ=UTC \
    PYTHONUNBUFFERED=1

# install basic utilities, unzip for terraform, gnupg for MS repo
RUN apt-get update \
    && apt-get install -y --no-install-recommends \
    ca-certificates curl gnupg unzip lsb-release apt-transport-https git build-essential openssh-client \
    && rm -rf /var/lib/apt/lists/*

# Install Terraform with verification
RUN set -ex \
    && TERRAFORM_URL="https://releases.hashicorp.com/terraform/${TERRAFORM_VERSION}/terraform_${TERRAFORM_VERSION}_linux_amd64.zip" \
    && echo "Downloading Terraform from: ${TERRAFORM_URL}" \
    && curl -fsSL --retry 3 "${TERRAFORM_URL}" -o /tmp/terraform.zip \
    && unzip /tmp/terraform.zip -d /tmp \
    && mv /tmp/terraform /usr/local/bin/terraform \
    && chmod +x /usr/local/bin/terraform \
    && rm -f /tmp/terraform.zip \
    && terraform version

# Install Azure CLI: try MS apt repo, fall back to pip if repo/codename is unsupported
RUN set -ex \
    && mkdir -p /etc/apt/keyrings \
    && curl -sLS https://packages.microsoft.com/keys/microsoft.asc | gpg --dearmor > /etc/apt/keyrings/microsoft.gpg \
    && chmod go+r /etc/apt/keyrings/microsoft.gpg \
    && CODENAME="$(. /etc/os-release && echo $VERSION_CODENAME)" \
    && echo "deb [arch=$(dpkg --print-architecture) signed-by=/etc/apt/keyrings/microsoft.gpg] https://packages.microsoft.com/repos/azure-cli/ ${CODENAME} main" \
    > /etc/apt/sources.list.d/azure-cli.list \
    && if apt-get update && apt-get install -y --no-install-recommends azure-cli; then \
    echo "installed azure-cli via apt"; \
    else \
    echo "apt repo unsupported for ${CODENAME}, installing azure-cli via pip as fallback"; \
    python -m pip install --no-cache-dir --upgrade pip setuptools wheel && \
    python -m pip install --no-cache-dir azure-cli; \
    fi \
    && rm -rf /var/lib/apt/lists/* /etc/apt/keyrings/microsoft.gpg \
    && command -v az >/dev/null 2>&1 && az version || true

# Install Databricks CLI using Databricks' recommended installer script in its own layer
RUN set -eux; \
    curl -fsSL https://raw.githubusercontent.com/databricks/setup-cli/main/install.sh | sh; \
    command -v databricks >/dev/null 2>&1 && databricks --version || true

# Create a non-root vscode user matching host UID/GID
RUN groupadd -g ${HOST_GID} vscode || true \
    && useradd -m -u ${HOST_UID} -g ${HOST_GID} -s /bin/bash vscode || true \
    && mkdir -p /work \
    && chown -R vscode:vscode /work

WORKDIR /work

# Ensure pip tooling is available/up-to-date
RUN python -m pip install --upgrade pip setuptools wheel

# default user for the devcontainer (devcontainer.json also sets remoteUser)
USER vscode

# keep image minimal and let devcontainer handle commands
CMD [ "bash" ]
