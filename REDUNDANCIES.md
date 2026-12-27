# Intentional omissions

Things left out of this image on purpose, so they don't get added back. Checked against `fedora-base:45` on 2026-12-23.

## Already in the base image

- **bootc and ostree setup:** root filesystem symlinks, `useradd` defaults, SELinux store, bootupd metadata, `atomic-update-ca-trust.service`
- **Dracut config:** the initramfs is identical without it
- **Config:** persistent journald, zram, dnf `installonlypkgs`, base tmpfiles directories
- **Packages:** `flatpak`, `just`, `fzf`, `git-core`, `orca`, `glibc-all-langpacks`, `grub2-efi`, `shim`, `zlib`, `passwd` and others
- **Unit states:** `auditd`, `bootloader-update`, `firewalld`, `systemd-resolved`, `sshd`, `systemd-timesyncd`, `gcr-ssh-agent.socket`

## Pulled in by something else

- **Packages:** `dms-cli`, `greetd`, `cardwire`, `tuned`, `openconnect`, `lxcfs`, `virtiofsd`, `edk2-ovmf` and the QEMU modules come in as dependencies. Keep `openh264` listed, or dnf picks the `noopenh264` stub. Keep `qemu-kvm` listed too, because `incus-agent` only recommends QEMU.
- **Font cache:** the `fonts` module and RPM triggers rebuild it

## Removed or replaced

| Item | Reason |
|---|---|
| ibus and its data | fcitx5 is used |
| Static Noto CJK fonts | the variable versions stay |
| `python3-boto3`, `python3-botocore`, `NetworkManager-adsl` | unused |
| `khal`, `kanshi`, `hyfetch`, `gum`, `stalld`, `vpnc`, `WALinuxAgent-udev`, `fcitx5-chinese-addons` | unused |
| `playerctl`, `brightnessctl` | DMS covers both |
| `distrobox`, `toolbox`, DistroShelf → Incus | Incus system containers cover both |
| `libvirt`, `virt-manager`, `virt-v2v` → Incus and plain QEMU | Incus runs the VMs; `virt-v2v` needs libvirt |
| `virt-viewer` → `spice-gtk-tools` | `virt-viewer` pulls libvirt back in; `incus console --type=vga` also accepts `spicy` |
| `plasma-breeze` → Qt 6 and GTK parts | no KDE Frameworks 5 or Qt 5 |
| `profile.d` variables → `environment.d` | fish doesn't read `/etc/profile.d` |
| Avahi and Brave links to `/usr/share/factory` → real files in `/etc` | SELinux blocks the first; the second dangles inside the Flatpak |

## Decided against

| Item | Reason |
|---|---|
| fcitx5 as a Flatpak | niri hides the input method protocol from sandboxed apps |
| `systemd-sysext` dracut module | runs before ostree sets up the root; `ensure-sysext.service` is used instead |
| `AutomaticUpdatePolicy=stage` | uupd handles updates |
| `incus-tools` | only migration and benchmark tools |
| `incus-user.socket` | `incus-admin` is used; restricted projects can't use syscall interception |
| Replacing the Fedora logos | `fedora-logos` is kept |
