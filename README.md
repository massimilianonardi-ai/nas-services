# NAS Services

An Ubuntu-based OCI system container for NAS-USB. The host retains NAS-USB, OpenSSH and rsync. The container runs its own systemd, Samba, Cockpit with File Sharing and Scheduler, Webmin, rsync and an outbound SSH client. No inbound SSH server, host systemd socket or privileged container is intended.

## First integration candidate

This repository is initially an **experimental build**, not a production deployment. GitHub Actions builds an AMD64 image and publishes each successful build from main to GHCR before running smoke tests on a disposable container. Test failure remains visible as a failed workflow, but never blocks publication of an already built candidate. Published trial images are not validated production releases. An image tag identifies a source commit; the registry digest identifies the built artifact. The operator selected private GHCR distribution. Keep the package private, with explicit access for authorized accounts only. Any future public redistribution requires a separate decision and verification of corresponding-source availability and upstream license obligations (see [upstream sources](UPSTREAM.md)).

## Trial on Ubuntu

Install Podman, OpenSSH server/client and rsync using the native Ubuntu repositories. Do not stop or remove existing native services. Authenticate to GHCR using a personal access token (classic) with read:packages only and an authorized GitHub username. Enter the token at the password prompt, never in the command line or repository. Use rootful Podman consistently for the trial. The default login storage may be volatile across reboot.

```sh
sudo podman login --username massimilianonardi-ai ghcr.io
```

After the publication step succeeds, use the exact image digest reported in the workflow summary, even if subsequent smoke tests fail. Review the test outcome separately and use disposable data:

```sh
sudo podman pull ghcr.io/massimilianonardi-ai/nas-services@sha256:DIGEST
mkdir -p "$HOME/nas-services-trial/data"
sudo podman run -d --name nas-services-trial --systemd=always --stop-timeout=120 \
    -p 127.0.0.1:19090:9090 -p 127.0.0.1:20000:10000 \
    -p 127.0.0.1:1445:445 \
    -v "$HOME/nas-services-trial/data:/srv/nas:rw" \
    ghcr.io/massimilianonardi-ai/nas-services@sha256:DIGEST
sudo podman exec nas-services-trial systemctl --failed
sudo podman exec nas-services-trial systemctl status cockpit.socket smbd webmin --no-pager
```

Replace DIGEST with the actual reported digest, not a literal placeholder. Use an SSH tunnel to reach the loopback web ports. Create a test account interactively with a unique password in the running container; no login credentials are supplied in the image. Verify GUI authentication and permissions before exposing any network listener. Use only disposable data. Stop with `sudo podman stop nas-services-trial`. Remove the trial only after preserving any desired diagnostics.

Production state volumes, user identity mapping, fail-closed mount readiness, mount propagation and Quadlet boot/shutdown are pending reference-VM validation. Do not bind the real NAS until these are resolved. Never bake real credentials, keys, device identifiers or private configuration into the image.
