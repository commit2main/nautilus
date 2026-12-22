#!/usr/bin/env bash
set -euxo pipefail

if [ -f /etc/rpm-ostreed.conf ]; then
  sed -i 's|#LockLayering.*|LockLayering=true|' /etc/rpm-ostreed.conf
fi

# Redirect tmpfiles root-home handling to /var/roothome for immutable layout.
sed -i -e 's, /root, /var/roothome,' -e '/^d- \/var\/roothome /d' /usr/lib/tmpfiles.d/provision.conf

# awdl0 is owly's AirDrop link; owly answers mDNS there itself. Edited in place
# because SELinux stops avahi from reading its config through a symlink.
sed -i 's/^#deny-interfaces=.*/deny-interfaces=awdl0/' /etc/avahi/avahi-daemon.conf
grep -qx 'deny-interfaces=awdl0' /etc/avahi/avahi-daemon.conf

# Existing installs have /etc/containers/policy.json symlinked to the old
# factory copy; point that path at the image's default policy (which carries
# the signing module's sigstore entry) so the symlink doesn't dangle.
mkdir -p /usr/share/factory/etc/containers
ln -sf /usr/etc/containers/policy.json /usr/share/factory/etc/containers/policy.json
