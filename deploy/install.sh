#!/bin/sh
# Install a single persistent, disposable NAS Services trial on the Ubuntu host.
set -eu

fail()
{
    code=$1
    shift
    printf '%s\n' "$*" >&2
    exit "$code"
}

[ "$(id -u)" -eq 0 ] || fail 1 'Run this installer as root.'
[ "$#" -eq 1 ] || fail 2 'Usage: install.sh ghcr.io/massimilianonardi-ai/nas-services:<tag-or-digest>'
image=$1
case "$image" in
    ghcr.io/massimilianonardi-ai/nas-services:*|ghcr.io/massimilianonardi-ai/nas-services@sha256:*) ;;
    *) fail 3 'Expected an explicit NAS Services image reference.' ;;
esac
src=$(CDPATH= cd -- "$(dirname -- "$0")" && pwd) || fail 4 'Cannot locate deployment files.'
command -v podman >/dev/null || fail 5 'Podman is required.'
command -v apparmor_parser >/dev/null || fail 6 'AppArmor parser is required.'
systemctl is-active --quiet apparmor.service || fail 7 'Host AppArmor must be active.'

if podman container exists nas-services; then
    fail 8 'Container nas-services already exists. Preserve its state; this installer is for a clean installation.'
fi
for path in /etc/apparmor.d/nas-services /etc/systemd/system/nas-services.service; do
    [ ! -e "$path" ] && [ ! -L "$path" ] || fail 9 "Existing deployment file: $path"
done

if ! podman image exists "$image"; then
    podman pull "$image" || fail 10 'Image pull failed.'
fi
apparmor_parser -Q -K "$src/apparmor/nas-services" || fail 11 'AppArmor profile syntax rejected.'
install -m 0644 -- "$src/apparmor/nas-services" /etc/apparmor.d/nas-services || fail 12 'Profile installation failed.'
apparmor_parser -r -K /etc/apparmor.d/nas-services || fail 13 'Profile loading failed.'

podman create \
    --name nas-services \
    --hostname nas-services \
    --pull=never \
    --systemd=always \
    --stop-timeout=120 \
    --cap-add=SYS_ADMIN \
    --security-opt apparmor=nas-services \
    --network=bridge \
    -p 127.0.0.1:29090:9090 \
    -p 127.0.0.1:30000:10000 \
    -p 127.0.0.1:2445:445 \
    "$image" || fail 14 'Container creation failed; inspect Podman output. No host NAS paths were mounted.'

install -m 0644 -- "$src/systemd/nas-services.service" /etc/systemd/system/nas-services.service || fail 15 'Service installation failed.'
systemctl daemon-reload || fail 16 'systemd daemon-reload failed.'
systemctl enable --now nas-services.service || fail 17 'Service start failed; inspect journalctl -u nas-services.service.'
printf '%s\n' 'NAS Services installed. Use systemctl status nas-services.service and podman ps to inspect startup.'
printf '%s\n' 'Create an administrator interactively inside the container before attempting a web login.'
