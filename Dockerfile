FROM odoo:20.0
USER root
RUN apt-get update

# требуется для auto_backup
RUN apt-get update && apt-get install -y --no-install-recommends \
    python3-paramiko \
    python3-packaging \
    python3-cryptography \
    && rm -rf /var/lib/apt/lists/*

RUN python3 -m pip install --no-cache-dir --break-system-packages --no-deps pysftp

USER odoo
