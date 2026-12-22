# Intentional deltas from Zirconium

Nautilus ports config from [Zirconium](https://github.com/zirconium-dev/zirconium).
Zirconium builds from scratch with mkosi; Nautilus starts from
`ghcr.io/blue-build/base-images/fedora-base`, which already provides some of that config.
The items below were removed or trimmed here because they are redundant on this base or
within the repo. Use this list when diffing against Zirconium so they aren't re-added.

Checked against `fedora-base:45` on 2026-11-07. Zirconium reviewed up to `d67686b` (2026-12-19).

## Redundant with the base image

| Removed from Nautilus | Zirconium source | Provided by base image |
|---|---|---|
| `setup-bootc.sh`: `HOME=/var/home` sed, `rm -rf` + rootfs symlinks (`/home`, `/root`, `/mnt`, `/media`, `/srv`, `/opt`, `/ostree`, `/usr/local`) | `mkosi.profiles/bootc-ostree/mkosi.postinst.chroot` | symlinks and `/etc/default/useradd` already set |
| `setup-bootc.sh`: `local-fs.target.wants/tmp.mount` link | same | shipped by systemd |
| `setup-system.sh`: `newuidmap`/`newgidmap` chmod | Zirconium postinst | already `0755`, not setuid |
| `setup-system.sh`: SELinux `store-root` + policy store copy | Zirconium postinst | `store-root=/etc/selinux` set, `/etc/selinux/targeted/active` present |
| `usr/lib/tmpfiles.d/bootc-base-directories.conf` | `bootc-ostree/mkosi.extra` | `rpm-ostree-0-integration*.conf`, `rpm-ostree-autovar.conf` |
| `usr/lib/systemd/journald.conf.d/10-bootc-persistent.conf` | `bootc-ostree/.../10-persistent-journald.conf` | `journald.conf.d/10-persistent.conf` |
| `usr/lib/systemd/zram-generator.conf` | `bootc-ostree/mkosi.extra` | same setting from `zram-generator-defaults` |
| `usr/share/dnf5/libdnf.conf.d/20-ostree-installonlypkgs.conf` | `bootc-ostree/mkosi.extra` | byte-identical file |
| all of `dracut.conf.d` (`20-bootc-base`, `22-bootc-generic`, `30-bootc-standard`, `bootc-initramfs`, `49-bootc-tpm2-tss`, `passkeys`) | `bootc-ostree/mkosi.extra` | the base initramfs has the same modules and files; compared with and without them on 2026-12-23 |
| `setup-bootc.sh`: `bootupctl backend generate-update-metadata` | `bootc-ostree/mkosi.postinst.chroot` | metadata for the same grub2 and shim versions already in `/usr/lib/bootupd/updates` |
| Packages installed by the base (`flatpak`, `distrobox`, `just`, `fzf`, `git-core`, `orca`, `glibc-all-langpacks`, ...) and names that only resolve to them (`grub2-efi`, `shim`, `zlib`, `passwd`, `webp-pixbuf-loader`) | `*.conf` | already installed |
| Unit presets for `auditd`, `bootloader-update`, `firewalld`, `systemd-resolved`, `sshd`, `systemd-timesyncd`, `gcr-ssh-agent.socket` | `01-zirconium.preset` | same state in the base |
| `atomic-update-ca-trust.service` (never added) | `bootc-ostree/mkosi.extra` | same unit, already wanted by `sysinit.target` |
| `gssproxy` lines of `tmpfiles.d/99-selinux.conf` (never added; `tuned` line kept in `tuned-state.conf`) | `mkosi.extra` | `rpm-ostree-autovar.conf` |

## Duplicated within the repo

| Removed from Nautilus | Zirconium source | Reason |
|---|---|---|
| `xdg-user-dirs` in `dnf/extras.yml` | `zirconium.conf` | also in `dnf/base.yml` (from `base-desktop.conf`) |
| Packages required by another listed package (`dms-cli`, `greetd`, `cardwire`, `tuned`, `openconnect`, `qemu-*` parts, ...) | several | pulled in as dependencies; `openh264` stays listed, or dnf picks `noopenh264` |
| `setup-system.sh`: `fc-cache` | Zirconium postinst | the `fonts` module and RPM triggers run it |
| `glibc-minimal-langpack` in `dnf/base.yml` | `base/.../base.conf` | superseded by `glibc-all-langpacks` |
| `google-noto-color-emoji-fonts` in `dnf/extras.yml` | `zirconium.conf` | required by `default-fonts-core-emoji` |
| `custom-flatpaks.yml` merged into `default-flatpaks.yml` | `default-flatpaks.yml` mirrored `zirconium.preinstall` (TextEditor not installed) | same module settings |
| Commented `remove:` entries in `dnf/extras.yml` | — | duplicated `exclude:` in `dnf/niri.yml` |
| Commented `foot` package and `foot-server` units | `zirconium.conf`, `01-zirconium.preset` | replaced by kitty |
| `setup-bootc.sh`: duplicate `/usr/local` in `rm -rf`, `> /dev/null` on `sed -i` | Zirconium postinst | removed with the block above; the redirect worked around rpm-ostree#5388 |

## Moved or changed

| Nautilus change | Zirconium source | Reason |
|---|---|---|
| `profile.d/fcitx5.sh`, `font-settings.sh`, `dms-vars.sh` (and Nautilus' `proton.sh`) → `usr/lib/environment.d/60-nautilus.conf`; matching `99-factory.conf` lines dropped | `factory/etc/profile.d/fcitx5.sh`, `zirconium-font-settings.sh`, `zirconium-dms-vars.sh` | fish doesn't source `/etc/profile.d`; environment.d reaches the user manager, niri and services regardless of shell |
| `setup-system.sh`: `AutomaticUpdatePolicy=stage` sed dropped (`LockLayering` kept) | `bootc-ostree/mkosi.postinst.chroot` | uupd owns updates; `bootc-fetch-apply-updates.timer` is disabled |
| `avahi-daemon.conf` edited in `setup-system.sh`, Brave policy shipped in `/etc`, instead of `/usr/share/factory` links | `99-factory.conf` pattern | SELinux stops avahi from following the link, and it dangles inside the Brave Flatpak |
| `libvirt` → `libvirt-daemon-kvm`, `libvirt-client`, `libvirt-daemon-config-network` | — | drops the Xen, LXC and VirtualBox daemons |
| `plasma-breeze` → `plasma-breeze-qt6`, `breeze-gtk-gtk3`, `breeze-gtk-gtk4` | `zirconium.conf` | keeps theming without the KDE Frameworks 5 and Qt 5 stack |
| Base packages removed: ibus and its data, static Noto CJK fonts, `python3-boto3`/`botocore`, `NetworkManager-adsl` | — | fcitx5 is used, the variable CJK fonts stay, the rest is unused |
| `bootc/10-install.toml` → `bootc/install/10-install.toml`; `[composefs]` and `[sysroot]` dropped | `bootc-ostree/mkosi.extra/usr/lib/bootc/10-install.toml` | bootc only reads `install/` and rejects unknown sections; `prepare-root.conf` in the base image sets both |

## Not adopted

| Zirconium change | Commit | Reason |
|---|---|---|
| `khal`, `kanshi`, `hyfetch`, `gum`, `stalld`, `vpnc`, `WALinuxAgent-udev`, `fcitx5-chinese-addons` | — | unused |
| fcitx5 as Flatpaks | `29b78e0`, `25bafe5` | niri hides `zwp_input_method_v2` from sandboxed clients, so the Flatpak can't provide input to native Wayland apps (tested on niri 26.04) |
| `systemd-sysext` dracut module | `f37dea2` | in VM tests it ran before ostree set up the root and never started services from extensions; `ensure-sysext.service` does this after boot instead |
| Zirconium logo over the Fedora logos | `97f7eb2` | `fedora-logos` is kept |
| `xdg-native-messaging-proxy` | `d3cab11` | optional; for Flatpak browsers talking to host apps such as KeePassXC |
| `quiet rhgb` in `bootc/kargs.d` | `6bed7b5` | optional; only matters for fresh `bootc install` setups |
