# NAS Services

Ubuntu-based OCI system container for NAS-USB. The host retains NAS-USB, OpenSSH and rsync. The container runs its own systemd, Samba, Cockpit with File Sharing and Scheduler, Webmin File Manager, rsync and an outbound SSH client. No inbound SSH server, host systemd socket or privileged container is intended.

## Build and publication

GitHub Actions builds AMD64 images on main and publishes successful builds to private GHCR. No automated test suite or container smoke-test job is run. Build integrity and dependency checks remain; publication is not proof of runtime functionality. The workflow summary records the exact tag and registry digest. Prefer that digest for installation. Keep GHCR private; see [upstream sources and redistribution](UPSTREAM.md).

## Install the integration candidate on a clean Ubuntu VM

The deployment below is for a trusted administrative system container on the dedicated NAS VM, not production storage integration. Use native Ubuntu Podman and AppArmor packages. Do not remove existing native services or attach real NAS devices or directories.

Authenticate to GHCR as an authorized account with a classic PAT restricted to read:packages. Enter the token at the prompt, not on the command line.

```sh
sudo podman login --username massimilianonardi-ai ghcr.io
```

Set the exact image reference from the successful workflow summary (including the digest). The image includes the matching host deployment files; no repository checkout is required.

```sh
image=ghcr.io/massimilianonardi-ai/nas-services@sha256:DIGEST
sudo podman pull "$image"

(
    rootfs=$(sudo podman image mount "$image") || exit 1
    trap 'sudo podman image unmount "$image"' 0
    trap 'exit 1' HUP INT TERM
    sudo sh "$rootfs/usr/share/nas-services/deploy/install.sh" "$image"
)
```

Replace DIGEST with the actual digest. Alternatively, from this revision's repository checkout, run sudo sh deploy/install.sh with the same image reference.

The installer loads a dedicated AppArmor profile derived from Ubuntu's Podman default, allows mount operations, and grants SYS_ADMIN. It creates a rootful container with private namespaces, default seccomp and only loopback-published ports. No host NAS bind, device passthrough, privileged mode, SYS_TIME or AUDIT_CONTROL is requested. Rootful SYS_ADMIN and broad mount permissions weaken host isolation; this is not a security boundary for untrusted workloads. The host systemd service starts the existing container directly, avoiding inherited SSH loginuid. It loads the profile on every start. The installer refuses an existing container or deployment files instead of replacing their state.

The trial deliberately uses a normal systemd unit rather than recreating the container through Quadlet: the container's writable layer retains accounts, configuration, certificates and jobs across stop/start and VM reboot. It does NOT retain them across container removal or image replacement. No production state migration or upgrade mechanism is implemented. Quadlet and explicit persistent volume boundaries remain future work.

## Initial access

After startup, create a unique administrative account inside the container. Enter the password interactively.

```sh
sudo podman exec -it nas-services useradd -m -s /bin/bash -G sudo nastest
sudo podman exec -it nas-services passwd nastest
```

From the client computer, tunnel the loopback ports over the host SSH connection:

```sh
ssh -N -L 29090:127.0.0.1:29090 -L 30000:127.0.0.1:30000 admino@nas-usb
```

Use the actual SSH host and username if different. Open https://localhost:29090 (Cockpit) or https://localhost:30000 (Webmin), verify the instance certificate and log in with the container account. Enable Administrative access in Cockpit before using File Sharing. Webmin is retained for File Manager, not general host administration. SMB is available only on host loopback port 2445 until access policy is decided. Samba accounts need their own password provisioning.

## Operation

```sh
sudo systemctl status nas-services.service
sudo journalctl -u nas-services.service -b
sudo podman exec nas-services systemctl --failed
sudo systemctl restart nas-services.service
sudo systemctl stop nas-services.service
sudo systemctl start nas-services.service
```

These commands are operator diagnostics, not automated tests. The service is enabled at host boot. Stopping or disabling it preserves the existing container. To deactivate without deleting state, use sudo systemctl disable --now nas-services.service. To deliberately destroy the trial after preserving any desired data, stop and disable the service, then:

```sh
sudo podman rm nas-services
sudo apparmor_parser -R /etc/apparmor.d/nas-services
sudo rm -- /etc/apparmor.d/nas-services /etc/systemd/system/nas-services.service
sudo systemctl daemon-reload
```

Removing the container deletes its writable layer, including accounts, settings, certificates, jobs and synthetic files. Never store real NAS data there. If installation fails, retain the diagnostics and inspect existing container/service/profile state before retrying.

## Pending physical acceptance

The previous candidate passed operator-assisted systemd startup, web authentication, user sessions, hostname/time queries and basic plugin UI checks with the tested runtime policy. This new image and installer still require clean-VM validation. Actual authenticated SMB I/O, Scheduler execution, Webmin File Manager, persistence across stop/start and boot, volume/identity mapping, fail-closed missing-media behavior, mount propagation and shutdown coordination must be verified before exposing real storage or LAN listeners. No NAS-USB product changes are part of this deployment.
