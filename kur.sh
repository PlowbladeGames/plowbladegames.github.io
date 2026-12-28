#!/bin/bash
# Site + oyun: indirir, doğrular, kurar. Geçicidir, kurulumdan sonra bu dal silinir.
[ "$(id -u)" = 0 ] || { echo "root ile çalıştır (sudo bash)"; exit 1; }
U=https://raw.githubusercontent.com/PlowbladeGames/plowbladegames.github.io/gecici
export DEBIAN_FRONTEND=noninteractive
A="apt-get -o DPkg::Lock::Timeout=300 -qq"
command -v unzip >/dev/null && command -v curl >/dev/null || { $A update; $A install -y unzip curl >/dev/null; }
C="curl -fsSL --retry 5 --retry-delay 2"
echo "Site indiriliyor..."
$C $U/site.zip -o /root/plowblade-vds.zip || { echo "HATA: site indirilemedi"; exit 1; }
echo "6195a54f72aeb62216b8caf4521d2952253ab70418bc086ad51aa3a29a5c494b  /root/plowblade-vds.zip" | sha256sum -c --quiet || { echo "HATA: site paketi bozuk indi, komutu tekrar çalıştır"; exit 1; }
if [ "$(sha256sum /var/www/plowblade/ExileOfEmpyrean.apk 2>/dev/null | cut -d' ' -f1)" != b4032e2fdf1ee8140b414f2ba7928bbf333c1208cb50a6ddb695214e909a0366 ]; then
  T=$(mktemp -d /root/oyun.XXXX)
  for i in $(seq 0 9); do
    echo "Oyun indiriliyor: $((i+1))/10"
    $C $U/p$i -o $T/p$i || { echo "HATA: parça $i inmedi, komutu tekrar çalıştır"; rm -rf $T; exit 1; }
  done
  cat $T/p? > /root/ExileOfEmpyrean.apk; rm -rf $T
fi
unzip -oq /root/plowblade-vds.zip -d /root && exec bash /root/plowblade/kur.sh
