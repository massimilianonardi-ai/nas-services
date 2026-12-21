# NAS Services

Ubuntu-based OCI system container for NAS-USB. The host retains NAS-USB, OpenSSH and rsync. The container runs its own systemd, Samba, Cockpit with File Sharing and Scheduler, Webmin File Manager, rsync and an outbound SSH client. No inbound SSH server, host systemd socket or privileged container is intended.

## Build and publication

GitHub Actions builds AMD64 images on main and publishes successful builds to private GHCR. No automated test suite or container smoke-test job is run. Build integrity and dependency checks remain; publication is not proof of runtime functionality. The workflow summary records the exact tag and registry digest. Prefer that digest for installation. Keep GHCR private; see [upstream sources and redistribution](UPSTREAM.md).

## Deployment and operation

Host-side installation, systemd lifecycle and operational documentation are maintained in [nas-usb-deploy](https://github.com/massimilianonardi-ai/nas-usb-deploy), under [nas-services/](https://github.com/massimilianonardi-ai/nas-usb-deploy/tree/main/nas-services).

Use its [installation and operational reference](https://github.com/massimilianonardi-ai/nas-usb-deploy/blob/main/nas-services/README.md) for a new instance. The former root-level setup script and host unit have moved there. Existing containers, accounts, mounts and installed services require no change due to this repository migration. Do not run installation again on a working instance.

This repository owns the OCI build, internal image configuration and upstream source information. Host deployment changes do not require a new image.
