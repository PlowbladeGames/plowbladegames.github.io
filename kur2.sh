#!/bin/bash
# Paket kilidini bekler, sonra kur.sh'nin indirdiği dosyalarla kurulumu bitirir. Hiçbir işlemi zorla kapatmaz.
[ "$(id -u)" = 0 ] || { echo "root ile çalıştır (sudo bash)"; exit 1; }
export DEBIAN_FRONTEND=noninteractive
S=b4032e2fdf1ee8140b414f2ba7928bbf333c1208cb50a6ddb695214e909a0366
[ -f /root/plowblade/kur.sh ] || { echo "Paket bulunamadı, önce ilk komutu çalıştır."; exit 1; }
tutan() { # kilidi tutan işlemlerin numaraları
  local p f h
  for p in /proc/[0-9]*; do
    for f in $p/fd/*; do
      h=$(readlink $f 2>/dev/null)
      case "$h" in /var/lib/dpkg/lock*|/var/lib/apt/lists/lock) echo ${p#/proc/}; break;; esac
    done
  done
}
n=0
while P=$(tutan); [ -n "$P" ]; do
  if [ $((n % 6)) = 0 ]; then
    echo "Ubuntu şu an kendi paket işini yapıyor, bekliyorum ($((n*10/60)). dakika):"
    ps -o pid=,etime=,args= -p "$(echo $P | tr ' ' ,)" | cut -c1-140
  fi
  n=$((n+1)); [ $n -ge 120 ] && { echo; echo "20 dakika oldu, hâlâ bitmedi. Yukarıdaki satırları Claude'a yapıştır."; exit 1; }
  sleep 10
done
echo "Kilit boşta."
dpkg --audit | grep -q . && { echo "Yarım kalan paketler tamamlanıyor..."; dpkg --force-confdef --force-confold --configure -a; }
if ! command -v caddy >/dev/null; then
  echo "Caddy kuruluyor..."
  apt-get -o DPkg::Lock::Timeout=600 -qq update
  apt-get -o DPkg::Lock::Timeout=600 -qq install -y caddy >/dev/null || { echo "HATA: Caddy kurulamadı, bu ekranı Claude'a yapıştır."; exit 1; }
fi
for f in /root/ExileOfEmpyrean.apk /var/www/plowblade/ExileOfEmpyrean.apk; do [ -s $f ] && [ "$(sha256sum $f | cut -d' ' -f1)" = $S ] && echo "Oyun dosyası sağlam: $f"; done
exec bash /root/plowblade/kur.sh
