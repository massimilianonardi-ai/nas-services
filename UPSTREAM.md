# Upstream inputs and redistribution

This candidate uses unmodified upstream software. The repository contains deployment configuration, not a fork of those applications.

- AppArmor deployment profile: derived from the containers/common default policy as rendered by Ubuntu golang-github-containers-common 0.66.0+ds2-3; https://github.com/containers/common/tree/main/pkg/apparmor . Local changes are the dedicated profile name and permission to mount; Apache-2.0 license notice retained in the profile.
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

## Preliminary license review (2026-12-21)

**Public distribution: feasible in principle; release clearance pending.** Private registry distribution remains the operator's selected mode. This review does not authorize changing package visibility.

| Component | Principal upstream license | Evidence |
| --- | --- | --- |
| File Sharing 4.6.4 | GPL-3.0-or-later | https://github.com/45Drives/cockpit-file-sharing/blob/v4.6.4/manifest.json and LICENSE; commit 9c82418337eb6f37d1d2ada11b858cb5c9882fd7 |
| Scheduler 1.10.1-2 | GPL-3.0-or-later | https://github.com/45Drives/cockpit-scheduler/blob/v1.10.1-2/manifest.json and LICENSE; commit f5b0d247e516c1428425e02ae11101d4f333d502 |
| Houston Common | GPLv3 license text | LICENSE at https://github.com/45Drives/houston-common/blob/5322e0d91305fe9ebb2413e8913dfda120e1da5a/LICENSE and https://github.com/45Drives/houston-common/blob/f6497d263479bb37635da5b8b2b62e7ea955b4d7/LICENSE |
| Webmin 2.680 | BSD-3-Clause | https://github.com/webmin/webmin/blob/2.680/LICENCE; commit c6ab8972eecdf54786e61cce1348241af9d97f00 |
| Cockpit | principally LGPL-2.1-or-later; other included licenses | https://cockpit-project.org/ and https://github.com/cockpit-project/cockpit |
| Samba | GPL-3.0-or-later and LGPL-3.0-or-later | https://www.samba.org/samba/devel/copyright-policy.html |
| rsync | GPLv3 family | https://rsync.samba.org/GPL.html |
| systemd | principally LGPL-2.1-or-later | https://github.com/systemd/systemd/blob/main/LICENSES/README.md |
| OpenSSH client | BSD-style and other permissive licenses | https://www.openssh.org/ |
| rclone | MIT | https://github.com/rclone/rclone/blob/master/docs/content/licence.md |
| smartmontools | GPLv2 family | https://github.com/smartmontools/smartmontools/blob/main/README.md |
| mbuffer | GPL-3.0-or-later (package metadata) | https://packages.fedoraproject.org/pkgs/mbuffer/mbuffer/ |
| pv | upstream changed Artistic 2.0 to GPLv3+; resolve installed version | https://www.ivarch.com/programs/pv.shtml |

Exact tagged license texts and manifests for the two plugins, the two Houston Common revisions and Webmin were retrieved. Other entries are upstream-level findings, not a complete audit of the actual binary packages, bundled JS/Python libraries or base image.

### Release gate

- Record final OCI digest, exact base digest, package/source versions, and complete SBOM or equivalent inventory, including transitive runtime and bundled frontend components. Audit all relevant copyright notices and licenses; ensure base-image minimization has not removed required notices. Scheduler's staged install copies frontend and system_files but does not explicitly copy the upstream root LICENSE; verify actual payload and add missing license/notice material before public release.
- Supply exact complete corresponding source of GPL/LGPL works, including distro patches, necessary build scripts, pinned submodules and required frontend dependencies, under the applicable license terms. The Containerfile alone and generic upstream homepages do not establish this. GPLv3 section 6(d) permits equivalent download access on another server with clear directions and continued availability; GPLv2 section 3 and applicable LGPL versions must also be satisfied. Prefer durable source archives linked to each binary digest and available alongside the image, no extra charge. See https://opensource.org/license/GPL-3.0 and https://opensource.org/license/GPL-2.0 . For Ubuntu source packages see https://ubuntu.com/project/docs/contributors/setup/get-the-source-of-a-package/ ; source package versions must match the installed binaries, including Ubuntu packaging changes.
- Preserve BSD/MIT and other required attribution and disclaimer text. Mere aggregation of independent programs does not automatically relicense the whole container or our independent deployment files under GPL. Select an explicit license for our own repository only with operator approval; do not imply a grant beyond third-party license rights.
- Review Canonical's aggregate-image and trademark terms at https://canonical.com/legal/intellectual-property-policy (sections 2–5). Rights under individual open-source licenses are preserved, but redistribution of modified Ubuntu-branded images is separately constrained. Use NAS Services branding without suggesting Canonical endorsement; verify whether the actual derivative image and retained branding meet the policy or require permission/adjustments. A neutral project name alone is not a definitive clearance.
- Keep image private for same-owner testing while this gate is unresolved. A private registry is not a general exemption from license conditions when distributing copies to third parties.

No final image-level license inventory, corresponding-source bundle, or legal clearance has been completed in this review. No build/workflow, package visibility or license grant has been changed.
