# Node 01 구축 기록

Node 01은 첫 번째 Diskless CM5다. 초기 사용자 설정에 HDMI 모니터와 USB
키보드를 사용했다.

## 1. 노드 정보

| 항목 | 값 |
| --- | --- |
| Hostname | `cm5-node01` |
| Username | jaeyo |
| MAC | 2c:cf:67:e3:90:70 |
| Serial | f9be0a67 |
| IP | `192.168.0.55` |
| TFTP 서버 | `192.168.0.17` |
| TFTP 경로 | `/srv/tftp/f9be0a67` |
| NFS root | `/srv/nfs/cm5-node01` |
| RAM | 4GB |
| 로컬 SD/eMMC/NVMe | 사용하지 않음 |

## 2. OS 이미지 다운로드

WSL Ubuntu:

``` bash
mkdir -p ~/cm5-images
cd ~/cm5-images
wget -O raspios-lite.img.xz \
  https://downloads.raspberrypi.com/raspios_lite_arm64_latest
xz -dk raspios-lite.img.xz
```

설명: - `wget -O`: 지정 URL을 정해진 파일명으로 다운로드. - `xz -dk`: xz
압축 해제. `-k`는 원본 압축 파일을 유지. - Raspberry Pi OS Lite 64-bit
이미지를 사용했다.

## 3. 파티션 확인

``` bash
sudo fdisk -l ~/cm5-images/raspios-lite.img
```

확인된 이미지: - Boot FAT32: 시작 섹터 16384, 1,048,576 sectors,
512MB. - Root Linux: 시작 섹터 1,064,960, 5,029,888 sectors, 약 2.4GB. -
Sector size: 512 bytes.

## 4. 이미지 마운트와 복사

Node 01에서 사용한 방식은 원본 이미지 파티션을 read-only loop mount한 뒤
TFTP와 NFS 폴더로 복사하는 것이다.

``` bash
sudo mkdir -p /mnt/cm5-boot /mnt/cm5-root
sudo mount -o loop,ro,offset=$((16384*512)),sizelimit=$((1048576*512)) \
  ~/cm5-images/raspios-lite.img /mnt/cm5-boot
sudo mount -o loop,ro,offset=$((1064960*512)),sizelimit=$((5029888*512)) \
  ~/cm5-images/raspios-lite.img /mnt/cm5-root
```

옵션 설명: - `loop`: 일반 이미지 파일을 block device처럼 마운트. - `ro`:
원본 이미지를 읽기 전용으로 보호. - `offset`: 파티션 시작 byte offset. -
`sizelimit`: 파티션 크기만큼 마운트.

복사 명령:

``` bash
sudo rsync -rt --info=progress2 /mnt/cm5-boot/ /srv/tftp/f9be0a67/
sudo rsync -aHAX --numeric-ids --info=progress2 /mnt/cm5-root/ /srv/nfs/cm5-node01/
```

`rsync` 설명: - `-r`: 하위 디렉터리 재귀 복사. - `-t`: timestamp 유지. -
`-a`: archive mode, 권한/소유자/링크 등 보존. - `-H`: hard link 보존. -
`-A`: ACL 보존. - `-X`: extended attributes 보존. - `--numeric-ids`:
사용자/그룹 이름 매핑 대신 숫자 UID/GID 보존. - `--info=progress2`: 전체
진행률 표시.

마운트 해제:

``` bash
sudo umount /mnt/cm5-boot
sudo umount /mnt/cm5-root
```

## 5. 노드별 부팅 설정

Node 01 `cmdline.txt`의 네트워크 root 설정은 다음 구조다.

``` text
console=serial0,115200 console=tty1 root=/dev/nfs boot=nfs nfsroot=192.168.0.17:/srv/nfs/cm5-node01,vers=3,tcp,nolock rw ip=dhcp rootwait
```

설명: - `root=/dev/nfs`: root filesystem을 NFS에서 마운트. - `boot=nfs`:
initramfs의 NFS boot 경로 지정. - `nfsroot=...`: NFS 서버와 export
경로. - `vers=3,tcp`: NFSv3 over TCP. - `nolock`: NFS lock manager를
사용하지 않는 옵션. - `rw`: root를 read/write로 마운트. - `ip=dhcp`:
커널 네트워크 설정을 DHCP로 획득. - `rootwait`: root device/network root
준비 대기.

## 6. 초기 사용자와 SSH

Node 01은 HDMI 모니터와 USB 키보드로 초기 사용자 설정 화면을 진행했다.
Node 01의 실험 계정은 jaeyo다.

Windows PowerShell에서 SSH 접속:

``` powershell
ssh jaeyo@192.168.0.55
```

CM5에서 SSH 활성화:

``` bash
sudo systemctl enable --now ssh
```

## 7. NFS boot partition mount

초기에는 `nfs-common`이 설치되어 있지 않았고 `/usr/sbin/mount.nfs`가
없었다.

``` bash
dpkg -l nfs-common
ls -l /usr/sbin/mount.nfs
```

설치:

``` bash
sudo apt update
sudo apt install -y nfs-common
```

설명: - `nfs-common`은 NFS client mount helper와 관련 유틸리티를 제공. -
`apt update`는 패키지 목록을 갱신. - `apt install`은 NFS client 도구
설치.

수동 마운트 성공:

``` bash
sudo mount -v -t nfs \
  -o vers=3,proto=tcp,nolock \
  192.168.0.17:/srv/tftp/f9be0a67 \
  /boot/firmware
findmnt --mountpoint /boot/firmware
```

## 8. 최종 검증

Node 01에서 다음 항목을 확인했다. - `findmnt /`: NFS root
`/srv/nfs/cm5-node01` - `findmnt /boot/firmware`: NFS TFTP export - SSH
원격 접속 - 재부팅 후 두 NFS mount 유지 - `systemctl --failed`: 0 loaded
units listed
