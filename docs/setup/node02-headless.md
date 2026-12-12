# Node 02 Headless 구축

Node 02는 HDMI와 USB 키보드 없이 초기 사용자 계정을 자동 생성하도록
준비했다.

## 1. 노드 정보

| 항목 | 값 |
| --- | --- |
| Hostname | `cm5-node02` |
| Username | jaeyo |
| MAC | 2c:cf:67:e3:90:29 |
| Serial | b962748f |
| IP | `192.168.0.56` |
| TFTP 서버 | `192.168.0.17` |
| TFTP 경로 | `/srv/tftp/b962748f` |
| NFS root | `/srv/nfs/cm5-node02` |
| RAM | 4GB |
| 로컬 SD/eMMC/NVMe | 사용하지 않음 |

## 2. 원본 이미지 복사

Node 02는 Node 01의 운영 root를 복제하지 않고, 깨끗한 Raspberry Pi OS
원본 이미지에서 독립 root filesystem을 만들었다. 따라서 각 노드의
Machine ID, SSH host keys 등 고유 상태를 중복 복사하는 위험을 줄인다.
다만 첫 부팅 후 고유 정보 생성 여부를 확인한다.

``` bash
sudo mkdir -p /srv/tftp/b962748f
sudo mkdir -p /srv/nfs/cm5-node02
sudo mkdir -p /mnt/cm5-boot02 /mnt/cm5-root02

sudo mount -o loop,ro,offset=$((16384*512)),sizelimit=$((1048576*512)) \
  ~/cm5-images/raspios-lite.img /mnt/cm5-boot02
sudo mount -o loop,ro,offset=$((1064960*512)),sizelimit=$((5029888*512)) \
  ~/cm5-images/raspios-lite.img /mnt/cm5-root02

sudo rsync -rt --info=progress2 \
  /mnt/cm5-boot02/ /srv/tftp/b962748f/
sudo rsync -aHAX --numeric-ids --info=progress2 \
  /mnt/cm5-root02/ /srv/nfs/cm5-node02/

sudo umount /mnt/cm5-boot02
sudo umount /mnt/cm5-root02
```

## 3. Node 02 cmdline / fstab / hostname

`/srv/tftp/b962748f/cmdline.txt`:

``` text
console=serial0,115200 console=tty1 root=/dev/nfs boot=nfs nfsroot=192.168.0.17:/srv/nfs/cm5-node02,vers=3,tcp,nolock rw ip=dhcp rootwait
```

초기 `/srv/nfs/cm5-node02/etc/fstab`:

``` fstab
proc /proc proc defaults 0 0
192.168.0.17:/srv/tftp/b962748f /boot/firmware nfs defaults,noauto,_netdev,vers=3,proto=tcp,nolock 0 0
```

`noauto`는 최초 사용자 설정 단계에서 boot mount가 root의
`/boot/firmware` 디렉터리를 덮지 않도록 임시로 사용했다. 첫 부팅 이후
제거하고 NFS boot partition을 mount했다.

Hostname:

``` bash
echo 'cm5-node02' | sudo tee /srv/nfs/cm5-node02/etc/hostname
```

`sed`로 hosts 파일의 `127.0.1.1` hostname을 `cm5-node02`로 바꿨다.

## 4. Headless 사용자 설정

WSL에서 NFS root의 `/boot/firmware/userconf.txt`에 사용자 이름과 SHA-512
password hash를 기록했다. 비밀번호와 hash는 공개 문서에 포함하지 않는다.

``` bash
ROOT=/srv/nfs/cm5-node02
sudo sed -i 's/defaults,_netdev/defaults,noauto,_netdev/' "$ROOT/etc/fstab"
sudo mkdir -p "$ROOT/boot/firmware"

HASH=$(openssl passwd -6)
printf 'jaeyo:%s\n' "$HASH" | \
  sudo sh -c 'umask 077; cat > "$1"' sh \
  "$ROOT/boot/firmware/userconf.txt"
unset HASH
```

설명: - `openssl passwd -6`: SHA-512 crypt 형식의 비밀번호 해시 생성. -
`umask 077`: 새 파일을 소유자만 읽고 쓸 수 있게 제한. - `userconf.txt`:
Raspberry Pi OS 최초 사용자 설정 서비스가 읽는 파일. - `unset HASH`:
현재 shell 변수에서 hash 제거.

실제 파일 권한은 `-rw-------`로 확인됐다.

## 5. SSH 서비스 사전 활성화

WSL x86_64에서 ARM64 rootfs에 `systemctl --root=... enable`을 시도했을
때 `update-rc.d: Exec format error`가 발생했다. 이후 서비스 wants
symlink를 직접 생성했다.

``` bash
ROOT=/srv/nfs/cm5-node02
sudo mkdir -p "$ROOT/etc/systemd/system/multi-user.target.wants"
sudo ln -sfn /usr/lib/systemd/system/ssh.service \
  "$ROOT/etc/systemd/system/multi-user.target.wants/ssh.service"
sudo ln -sfn /usr/lib/systemd/system/ssh.service \
  "$ROOT/etc/systemd/system/sshd.service"
```

이 방법으로 `ssh.service` 및 `userconfig.service`가 `enabled`로
확인됐고, 실제 Node 02의 Headless 첫 부팅 및 SSH 접속에 성공했다.

## 6. 첫 부팅 후

Node 02는 DHCP로 `192.168.0.56`을 받았다. TFTP 파일을 내려받은 뒤 NFS
root를 마운트하고 Headless 사용자 설정을 수행했다.

최초 `systemctl --failed`에는 다음 두 항목이 있었다. -
`boot-firmware.mount` - `systemd-growfs-root.service`

`/boot/firmware`는 `nfs-common`/mount 설정을 확인하고 수동 마운트했다.
이후 fstab에서 `noauto`를 제거하고 재부팅한 뒤 자동 mount가 확인됐다.
`systemd-growfs-root.service`의 최초 실패 원인은 확정하지 않았다. 재부팅
후 `systemctl --failed`는 0 loaded units listed였다.

## 7. 최종 검증 명령

``` bash
hostname
whoami
uptime
free -h
findmnt /
findmnt --mountpoint /boot/firmware
systemctl --failed
```

실제 확인: - hostname `cm5-node02` - Linux user 생성 성공 - RAM 약
4.0GiB - root: `192.168.0.17:/srv/nfs/cm5-node02` - boot:
`192.168.0.17:/srv/tftp/b962748f` - 실패한 systemd units: 0
