#!/usr/bin/env python3
"""Gera os ajustes do r8q dentro do rootfs extraído: regras udev (a partir do
ueventd do LineageOS) e o serviço que liga o Wi-Fi qcacld."""
import os, re, sys

root, ueventd = os.path.realpath(sys.argv[1]), sys.argv[2]
IDS = dict(root=0, system=1000, radio=1001, bluetooth=1002, graphics=1003,
           input=1004, audio=1005, camera=1006, wifi=1010, media=1013,
           drmrpc=1026, nfc=1027, media_rw=1023, shell=2000, net_raw=3004)


def write(path, text):
    full = root + path
    os.makedirs(os.path.dirname(full), exist_ok=True)
    # nunca escrever através de um link do rootfs para fora dele
    if os.path.realpath(full) != full:
        sys.exit("caminho passa por um link: " + path)
    with open(full, "w") as f:
        f.write(text)


rules = []
for line in open(ueventd):
    p = line.split()
    if len(p) < 4 or not p[0].startswith("/dev/") or not re.fullmatch(r"0[0-7]{3}", p[1]):
        continue
    if p[2] not in IDS or p[3] not in IDS:
        continue
    name = p[0].rsplit("/", 1)[1]
    if name in ("", "*"):  # pasta/*: casaria com todo dispositivo
        continue
    rules.append('ACTION=="add", KERNEL=="%s", OWNER="%d", GROUP="%d", MODE="%s"'
                 % (name, IDS[p[2]], IDS[p[3]], p[1]))
write("/etc/udev/rules.d/70-r8q.rules", "\n".join(rules) + "\n")

write("/etc/systemd/system/r8q-wlan.service", """[Unit]
Description=Liga o driver Wi-Fi qcacld
After=lxc-android-config.service

[Service]
Type=simple
ExecStart=/bin/sh -c 'for i in $(seq 90); do [ -e /dev/wlan ] && echo ON > /dev/wlan && exit 0; sleep 1; done; exit 1'

[Install]
WantedBy=multi-user.target
""")
wants = root + "/etc/systemd/system/multi-user.target.wants"
os.makedirs(wants, exist_ok=True)
if os.path.realpath(wants) != wants:
    sys.exit("caminho passa por um link: multi-user.target.wants")
os.symlink("../r8q-wlan.service", wants + "/r8q-wlan.service")
print(len(rules), "regras udev")
