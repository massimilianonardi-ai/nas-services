# Upstream inputs and redistribution

This candidate uses unmodified upstream software. The repository contains deployment configuration, not a fork of those applications.

- Ubuntu 26.04 base and packages: https://hub.docker.com/_/ubuntu ; https://packages.ubuntu.com/source/resolute/ . Exact installed package/source versions are recorded in /usr/share/doc/nas-services/package-versions.tsv. Ubuntu packages retain their copyright files under /usr/share/doc.
- Cockpit: Ubuntu packages; upstream https://github.com/cockpit-project/cockpit .
- Samba: Ubuntu packages; upstream https://www.samba.org/ .
- rsync: Ubuntu packages; upstream https://github.com/RsyncProject/rsync .
- OpenSSH client: Ubuntu packages; upstream https://www.openssh.com/ .
- File Sharing: release v4.6.4, jammy all.deb, checksum in Containerfile; source https://github.com/45Drives/cockpit-file-sharing/tree/v4.6.4 (including submodules).
- Scheduler: release v1.10.1-2, commit f5b0d247e516c1428425e02ae11101d4f333d502; source https://github.com/45Drives/cockpit-scheduler/tree/v1.10.1-2 (including recursive submodules).
- Webmin: release 2.680, DEB with checksum in Containerfile; source https://github.com/webmin/webmin/tree/2.680 .

These links and the manifest support auditing, but are not a completed corresponding-source distribution or license-compliance determination. Before changing the candidate registry package to public, verify the redistribution conditions of the actual image, including source availability for copyleft components, exact package revisions and bundled frontend dependencies. Retain required notices and arrange corresponding-source access as required by the licenses. Do not mark the candidate production-ready merely because the build succeeds.

Ubuntu APT dependencies and base image tags are not yet locked to immutable snapshots. Each successful build is identified by its OCI digest.
