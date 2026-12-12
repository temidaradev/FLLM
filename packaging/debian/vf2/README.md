# VisionFive 2 host display manager

This experimental profile is specific to a Debian host with GDM, systemd,
bubblewrap, KWin on `/dev/dri/card0` and a trusted Plasma 6.7.4 filesystem
at `/opt/plasma68-root`. The host must already provide
`/usr/share/wayland-sessions/plasma-vf2-wayland.desktop` and its launcher.
Keep SSH available during the first boot.

The daemon and helper load Qt and KDE from the Plasma root. Both run with
host privileges, so the runtime loader, libraries and all their parent
directories must be controlled by root. The loader's library path applies
only to these processes. PAM, logind and desktop launchers stay on the host.
The greeter runs as `flufflinuxlogin` in a separate mount namespace with
software rendering. The selected desktop keeps its own GPU settings.

## Stage on a fresh host

Run the following as root from this directory after verifying the riscv64
bundle against the build machine's SHA-256 digest. Check that none of the
destination files already belong to another installation. The backup and
installation directories must be new.

```sh
set -eu
base=/opt/fllm-vf2
root=/opt/plasma68-root
backup=/var/backups/fllm-vf2
test "$(cat /etc/X11/default-display-manager)" = /usr/sbin/gdm3
test -L /etc/systemd/system/display-manager.service
test -x "$root/usr/bin/kwin_wayland"
test -f /usr/share/wayland-sessions/plasma-vf2-wayland.desktop
mkdir -m 700 "$backup"
cp -a /etc/systemd/system/display-manager.service /etc/X11/default-display-manager "$backup/"
mkdir -m 755 "$base"
tar --no-same-owner -xzf "${BUNDLE:?Set BUNDLE to the verified archive}" -C "$base"
chmod 755 "$base"
install -d -m 755 "$root/var/lib/FLLM" "$root$base"
install -m 644 FLLM.conf "$root/etc/FLLM.conf"
install -m 755 greeter ui wait-greeter "$base/"
install -m 755 launcher /usr/bin/fllm
install -D -m 755 launcher /usr/libexec/plasmalogin-helper
install -m 755 fllm-restore-gdm /usr/local/sbin/
for file in usr/lib/sysusers.d/FLLM.conf usr/lib/tmpfiles.d/FLLM.conf \
    usr/share/dbus-1/system.d/org.freedesktop.DisplayManager.conf \
    etc/pam.d/plasmalogin etc/pam.d/plasmalogin-greeter
do
    install -D -m 644 "$base/$file" "/$file"
done
install -d /usr/share/plasmalogin/scripts
install -m 755 "$base"/usr/share/plasmalogin/scripts/* /usr/share/plasmalogin/scripts/
systemd-sysusers /usr/lib/sysusers.d/FLLM.conf
systemd-tmpfiles --create /usr/lib/tmpfiles.d/FLLM.conf
install -m 644 fllm.service /etc/systemd/system/
systemd-analyze verify /etc/systemd/system/fllm.service
```

## Select for the next boot

These commands leave the running display manager alone.

```sh
systemctl --root=/ enable --force fllm.service
printf '/usr/bin/fllm\n' > /etc/X11/default-display-manager
systemctl --root=/ is-enabled fllm.service
readlink -f /etc/systemd/system/display-manager.service
```

After booting with a display attached, check `journalctl -b -u fllm.service`,
sign in to Plasma and log out again. A virtual display can verify the
greeter connection, but physical output, input and session handoff require
a separate test.

If startup fails or the greeter fails to connect in time, systemd requests
GDM for that boot. This check cannot detect a blank monitor once the
greeter connects. To restore GDM for subsequent boots, run
`sudo /usr/local/sbin/fllm-restore-gdm` from the host over SSH.
