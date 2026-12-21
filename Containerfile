FROM docker.io/library/ubuntu:26.04 AS scheduler-build

ENV DEBIAN_FRONTEND=noninteractive
ENV NODE_OPTIONS=--max-old-space-size=4096

RUN apt-get update && apt-get install -y --no-install-recommends \
    ca-certificates git make gettext nodejs npm node-corepack \
    jq moreutils python3 && corepack enable

WORKDIR /build
RUN git clone --branch v1.10.1-2 --recurse-submodules \
    https://github.com/45Drives/cockpit-scheduler.git && \
    test "$(git -C cockpit-scheduler rev-parse HEAD)" = f5b0d247e516c1428425e02ae11101d4f333d502

WORKDIR /build/cockpit-scheduler
RUN make && make -o scheduler/dist/index.html install DESTDIR=/stage


FROM docker.io/library/ubuntu:26.04

LABEL org.opencontainers.image.source="https://github.com/massimilianonardi-ai/nas-services"
LABEL org.opencontainers.image.description="NAS Services integration candidate"

ENV DEBIAN_FRONTEND=noninteractive

# Install the packages without starting daemons in the image build.
# Remove install-generated identities and private TLS keys before committing the layer.
RUN set -eu; \
    printf '#!/bin/sh\nexit 101\n' > /usr/sbin/policy-rc.d; \
    chmod 755 /usr/sbin/policy-rc.d; \
    apt-get update; \
    apt-get install -y --no-install-recommends \
        systemd systemd-sysv dbus dbus-user-session libpam-systemd \
        sudo ca-certificates curl openssl procps \
        cockpit cockpit-ws cockpit-bridge cockpit-system \
        samba smbclient openssh-client rsync \
        python3 python3-requests smartmontools mbuffer pv rclone \
        netcat-openbsd; \
    curl -fsSL --retry 3 \
        https://github.com/45Drives/cockpit-file-sharing/releases/download/v4.6.4/cockpit-file-sharing_4.6.4-1jammy_all.deb \
        -o /tmp/file-sharing.deb; \
    echo '210f4833e84fa72b7d4dd73e1d1aed1e012cb8c0003a558b0fa75da2fc077598  /tmp/file-sharing.deb' | sha256sum -c -; \
    apt-get install -y --no-install-recommends /tmp/file-sharing.deb; \
    curl -fsSL --retry 3 \
        https://github.com/webmin/webmin/releases/download/2.680/webmin_2.680_all.deb \
        -o /tmp/webmin.deb; \
    echo '70ef66513dc8fb073f6971f0cb7c26219487aacf5d5ac0da074b047f8f021a17  /tmp/webmin.deb' | sha256sum -c -; \
    apt-get install -y --no-install-recommends /tmp/webmin.deb; \
    test -f /etc/webmin/miniserv.conf; \
    rm -f /etc/webmin/*.pem /etc/webmin/*.key /etc/cockpit/ws-certs.d/*; \
    sed -i '/^keyfile=/d; /^certfile=/d; /^ssl=/d' /etc/webmin/miniserv.conf; \
    printf '\nssl=1\nkeyfile=/etc/webmin/miniserv.pem\n' >> /etc/webmin/miniserv.conf; \
    printf 'LANG=C.UTF-8\n' > /etc/default/locale; \
    passwd -l root; \
    truncate -s 0 /etc/machine-id; \
    rm -f /var/lib/dbus/machine-id; \
    ln -s /etc/machine-id /var/lib/dbus/machine-id; \
    rm -f /tmp/file-sharing.deb /tmp/webmin.deb; \
    mkdir -p /srv/nas /usr/share/doc/nas-services; \
    dpkg-query -W -f='${binary:Package}\t${Version}\t${source:Package}\t${source:Version}\n' > /usr/share/doc/nas-services/package-versions.tsv; \
    apt-get clean; \
    rm -rf /var/lib/apt/lists/*; \
    rm -f /usr/sbin/policy-rc.d

COPY --from=scheduler-build /stage/ /
COPY config/smb.conf /etc/samba/smb.conf
COPY config/webmin-tls.conf /etc/systemd/system/webmin.service.d/10-instance-tls.conf

RUN systemctl --root=/ enable cockpit.socket smbd.service webmin.service && \
    systemctl --root=/ mask nmbd.service nfs-server.service rpcbind.service rpcbind.socket ssh.service ssh.socket

COPY deploy/ /usr/share/nas-services/deploy/

EXPOSE 445 9090 10000
STOPSIGNAL SIGRTMIN+3
CMD ["/sbin/init"]
