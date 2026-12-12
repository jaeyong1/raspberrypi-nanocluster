# Raspberry Pi CM5 NanoCluster --- Codex Handoff

> 목적: 현재까지 구축한 Sipeed NanoCluster + Raspberry Pi CM5 Diskless
> Boot 환경을 Codex에 전달하고, 기존 저장소에서 기술 문서와 GitHub Pages
> 사이트를 제작하기 위한 인계 문서.
>
> 기록 기준: 2026-12-12 \~ 2026-12-13 (Asia/Seoul)
>
> 사실성 원칙: 이 문서는 대화에서 사용자가 실제로 실행해 공유한
> 명령·출력과 확인된 상태를 우선한다. 실행 여부가 확인되지 않은 제안
> 명령은 실제 실행으로 간주하지 않는다.

## 1. Codex 작업 목표

현재 구축된 NanoCluster 환경을 문서화하고, 저장소 안에 MkDocs Material
기반 GitHub Pages 사이트를 만든다.

문서화 목표:

1.  구축 순서와 아키텍처를 설명한다.
2.  실제 실행한 명령어와 실제 출력 로그를 보존한다.
3.  성공한 단계, 실패한 단계, 오류 원인 및 해결 과정을 구분한다.
4.  Node 01과 Node 02의 차이 및 공통 구성을 기록한다.
5.  TFTP/NFS 설정, EEPROM 설정, Windows 배치 파일을 문서화한다.
6.  fio/iperf3 실측 결과를 기록한다.
7.  Node 03\~07 확장을 위한 반복 가능한 절차를 작성한다.
8.  GitHub Actions로 GitHub Pages를 배포한다.

### Codex 작업 제한

-   우선 문서화만 수행한다. 실제 장비, EEPROM, WSL, Windows 네트워크,
    방화벽, 공유기 설정을 임의로 변경하지 않는다.
-   사용자가 실행하지 않은 명령을 "실행 완료"라고 쓰지 않는다.
-   원본 로그의 오류 메시지를 지우거나 성공처럼 바꾸지 않는다.
-   추정은 `추정`, 미확인은 `미검증`, 실행 증거가 없는 것은
    `실행 여부 미확인`으로 표시한다.
-   공개용 페이지에서는 MAC 주소, 시리얼, 내부 IP, 로컬 계정명 등 운영
    식별정보를 필요에 따라 익명화한다.
-   비밀번호, 비밀번호 해시, 개인 SSH 키는 문서나 Git에 절대 포함하지
    않는다.
-   사용자에게 확인하지 않고 저장소에 push하거나 GitHub Pages를 공개하지
    않는다.

## 2. 사용자 운영 선호 및 제약

-   ipTIME A6004NS 공유기 설정은 변경하지 않는다.
-   공유기의 기존 DHCP 서버가 IP 주소를 할당한다.
-   WSL에서는 DHCP 서버를 실행하지 않고 TFTP와 NFS만 제공한다.
-   Windows 부팅 시 클러스터 서버를 자동으로 시작하지 않는다.
-   사용자가 클러스터를 사용할 때 `Start_NanoCluster.bat`를 직접
    실행한다.
-   서버 준비 메시지가 나온 뒤 NanoCluster 전원을 켠다.
-   실행 배치 파일 창은 노드를 종료할 때까지 유지한다.
-   모니터링은 별도 `Monitor_NanoCluster_v2.bat` 창에서 필요할 때
    실행한다.

## 3. 현재 구축 환경

### 3.1 Windows / WSL 서버

| 항목 | 확인값 |
| --- | --- |
| Windows 버전 | `10.0.26300.10253` |
| WSL 버전 | `2.5.10.0` |
| WSL 커널 | `6.6.87.2-1` |
| 배포판 | `Ubuntu` |
| WSL 모드 | `mirrored` |
| WSL 인터페이스 | `eth0` |
| WSL 서버 IP | `192.168.0.17/24` |
| 기본 게이트웨이 | `192.168.0.1` |
| 공유기 | ipTIME A6004NS |
| DHCP | 공유기의 기존 DHCP 사용 |

실제 네트워크 값은 사설망 값이다. 공개 문서에서는 필요에 따라 예시
주소로 치환한다.

### 3.2 NanoCluster 노드

두 모듈 모두 Raspberry Pi Compute Module 5 Lite 4GB로 구축했다. eMMC가
없는 Lite 모듈이며, 현재 SD카드와 NVMe SSD 없이 네트워크 부팅한다.

| 항목 | Node 01 | Node 02 |
| --- | --- | --- |
| Hostname | `cm5-node01` | `cm5-node02` |
| Linux 사용자 | `jaeyo` | `jaeyo` |
| 시리얼 식별자 | `f9be0a67` | `b962748f` |
| MAC 주소 | 2c:cf:67:e3:90:70 | 2c:cf:67:e3:90:29 |
| 현재 IP | `192.168.0.55` | `192.168.0.56` |
| CPU | Cortex-A76 4코어 | Cortex-A76 4코어 |
| RAM | 4GB | 4GB |
| 로컬 저장장치 | 없음 | 없음 |
| TFTP 디렉터리 | /srv/tftp/f9be0a67 | /srv/tftp/b962748f |
| NFS root | `/srv/nfs/cm5-node01` | `/srv/nfs/cm5-node02` |
| 상태 | 네트워크 부팅 성공 | Headless 네트워크 부팅 성공 |


### 3.3 현재 아키텍처

``` text
Windows PC
└── WSL2 Ubuntu (Mirrored Networking, eth0)
    ├── TFTP server: dnsmasq
    │   └── /srv/tftp/
    │       ├── f9be0a67/       # Node 01 boot files
    │       └── b962748f/       # Node 02 boot files
    ├── NFS kernel server
    │   └── /srv/nfs/
    │       ├── cm5-node01/     # Node 01 root filesystem
    │       └── cm5-node02/     # Node 02 root filesystem
    └── Server IP: 192.168.0.17
             │
       Gigabit Ethernet
             │
       Sipeed NanoCluster
         ├── CM5 Node 01 (192.168.0.55)
         └── CM5 Node 02 (192.168.0.56)
```

## 4. EEPROM / 네트워크 부팅 설정

두 노드의 EEPROM 업데이트 결과는 모두 `EEPROM_UPDATE: success`였다.

공통 `boot.conf`:

``` ini
[all]
BOOT_UART=1
POWER_OFF_ON_HALT=1
BOOT_ORDER=0xf2461
TFTP_IP=192.168.0.17
```

`BOOT_ORDER=0xf2461`은 현재 사용한 부팅 순서 설정이다. 실제 장비에
기록된 EEPROM 이미지 해시는 두 노드 모두 다음 값으로 기록됐다.

``` text
b0c612ccb9f4489a04913cfec3530e83d63045f9c3e607ed07416991ee04ae51
```

Node 01 metadata: - `USER_SERIAL_NUM`: `f9be0a67` - `MAC_ADDR`:
`2c:cf:67:e3:90:70` - `EEPROM_UPDATE`: `success` - `USER_BOARDREV`:
`c041a0` - `SD_EMMC_BOOT_DISABLED`: `0`

Node 02 metadata: - `USER_SERIAL_NUM`: `b962748f` - `MAC_ADDR`:
`2c:cf:67:e3:90:29` - `EEPROM_UPDATE`: `success` - `USER_BOARDREV`:
`c041a0` - `SD_EMMC_BOOT_DISABLED`: `0`

USB 프로그래밍은 Windows `usbipd`와 WSL `lsusb`를 사용했다. USB 재인식
시 `usbipd attach --wsl --busid <BUSID>`로 재연결해야 했던 단계가
있었다.

## 5. WSL 서버 구성

### 5.1 DHCP와 TFTP 분리

처음 dnsmasq를 DHCP/TFTP 겸용으로 실행하려 했으나 UDP 67 포트가 이미
사용 중이었다.

Windows에서 확인된 점유 프로세스: - UDP 67 - 주소 `172.27.240.1` - PID
`4984` - 프로세스 `svchost` - 서비스 `SharedAccess` --- Internet
Connection Sharing (ICS), Running

따라서 Windows ICS를 중지하지 않았고, WSL dnsmasq에서 DHCP 기능을
사용하지 않도록 했다. 공유기(ipTIME)의 기존 DHCP가 노드 IP를 할당하고,
EEPROM의 `TFTP_IP`가 WSL TFTP 서버 주소를 지정한다.

### 5.2 TFTP 설정 파일

`/etc/cm5-tftp.conf`:

``` ini
port=0
interface=eth0
enable-tftp
tftp-root=/srv/tftp
tftp-port-range=50000,50010
log-facility=-
```

`/etc/systemd/system/cm5-tftp.service`:

``` ini
[Unit]
Description=NanoCluster TFTP Boot Server
Wants=network-online.target
After=network-online.target

[Service]
Type=simple
ExecStart=/usr/sbin/dnsmasq --keep-in-foreground --conf-file=/etc/cm5-tftp.conf
Restart=on-failure
RestartSec=5

[Install]
WantedBy=multi-user.target
```

확인 결과: - `cm5-tftp.service`: enabled / active -
`nfs-server.service`: enabled / active - `nfs-kernel-server`의
`systemctl is-enabled` 출력은 `alias`였고, 실제 `nfs-server.service`는
enabled였다.

### 5.3 NFS 서버 설정

`/etc/nfs.conf.d/cm5.conf`:

``` ini
[nfsd]
vers3=y
tcp=y
port=2049

[mountd]
port=20048
```

Node 01 export 파일 `/etc/exports.d/cm5.exports`:

``` text
/srv/nfs/cm5-node01 192.168.0.55(rw,sync,no_subtree_check,no_root_squash)
/srv/tftp/f9be0a67 192.168.0.55(rw,sync,no_subtree_check,no_root_squash)
```

Node 02 export 파일 `/etc/exports.d/cm5-node02.exports`:

``` text
/srv/nfs/cm5-node02 192.168.0.56(rw,sync,no_subtree_check,no_root_squash)
/srv/tftp/b962748f 192.168.0.56(rw,sync,no_subtree_check,no_root_squash)
```

Node 01 exports는 `exportfs -v` 출력으로 확인됐다. Node 02도 NFS root
부팅과 `/boot/firmware` 마운트가 성공했으므로 실제 접근이 성공한 것은
확인됐다.

`no_root_squash`는 노드 root 권한을 NFS 서버에 그대로 전달하므로 신뢰된
전용 LAN 환경에서만 사용한다. 공개 문서에서는 보안 주의사항을 명시한다.

### 5.4 Windows Hyper-V 방화벽

TFTP 관련 UDP 허용 규칙을 만들었다. NFS는 TCP/UDP 111, 2049, 20048을
허용했다. Node 01의 NFS 규칙은 `192.168.0.55`로 원격 주소를 제한했다.
Node 02 규칙도 동일한 방식으로 추가하도록 안내됐고, Node 02 NFS 부팅이
실제로 성공했다.

Hyper-V VMCreatorId: `{40E0AC32-46A5-438A-A0B2-2B479E8F2E90}`

공개 문서에서는 내부 IP와 방화벽 규칙을 환경별 예시로 바꾸도록 안내한다.

## 6. Raspberry Pi OS 이미지와 파티션

다운로드 URL:

``` text
https://downloads.raspberrypi.com/raspios_lite_arm64_latest
```

실제 다운로드 파일: - `raspios-lite.img.xz`: 549,090,824 bytes
(523.65M) - 압축 해제 이미지: `raspios-lite.img` - 이미지 크기:
3,120,562,176 bytes (2.91 GiB)

`fdisk -l` 결과:

``` text
Disk /home/<WSL_USER>/cm5-images/raspios-lite.img: 2.91 GiB, 3120562176 bytes, 6094848 sectors
Units: sectors of 1 * 512 = 512 bytes
Sector size (logical/physical): 512 bytes / 512 bytes
I/O size (minimum/optimal): 512 bytes / 512 bytes
Disklabel type: dos
Disk identifier: 0x0b2f08c5

Device                                   Boot   Start     End Sectors  Size Id Type
...img1        16384 1064959 1048576  512M  c W95 FAT32 (LBA)
...img2      1064960 6094847 5029888  2.4G 83 Linux
```

-   Boot partition: start sector 16384, 1,048,576 sectors, FAT32, 512MB.
-   Root partition: start sector 1,064,960, 5,029,888 sectors,
    Linux/ext4, 2.4GB.
-   Sector size: 512 bytes.

원본 이미지 파티션은 WSL에서 loop mount, read-only로 마운트하고
`rsync`로 각 노드별 TFTP/NFS 경로에 복사했다.

## 7. 노드별 최종 파일시스템 구성

``` text
/srv/
├── tftp/
│   ├── f9be0a67/
│   └── b962748f/
└── nfs/
    ├── cm5-node01/
    └── cm5-node02/
```

Node 01: - TFTP 파일 약 77MB - 초기 NFS root 복사 약 2.0GB, 운영 후
`du`에서 4.1GB 관찰 - root: `192.168.0.17:/srv/nfs/cm5-node01` - boot:
`192.168.0.17:/srv/tftp/f9be0a67`

Node 02: - TFTP 파일 약 77MB - NFS root 복사 약 1,949,662,212 bytes,
`du`에서 2.0GB - root: `192.168.0.17:/srv/nfs/cm5-node02` - boot:
`192.168.0.17:/srv/tftp/b962748f`

Node 02의 최종 `/etc/fstab`:

``` fstab
proc /proc proc defaults 0 0
192.168.0.17:/srv/tftp/b962748f /boot/firmware nfs defaults,_netdev,vers=3,proto=tcp,nolock 0 0
```

Node 01의 최종 mount 결과는 정상 확인됐으나, 마지막 `/etc/fstab` 파일
원문은 로그에 다시 출력되지 않았다. Node 01과 같은 구조로 사용 중인
것으로 관찰됐다.

## 8. Headless Node 02 초기 설정

Node 02는 HDMI/키보드 없이 사용자 설정을 하도록 WSL에서 rootfs를 사전
구성했다.

사용자 설정 파일은 NFS root의 `/boot/firmware/userconf.txt`에 만들었다.
비밀번호는 `openssl passwd -6`으로 해시를 생성했고, 파일 권한은
`600`이었다. 실제 해시와 비밀번호는 이 문서에 포함하지 않는다.

Node 02 초기 fstab에는 첫 부팅 사용자 설정이 끝날 때까지 `noauto`를 임시
사용했다. 첫 부팅 후 Node 02에서 `noauto`를 제거하고 `/boot/firmware`를
수동 마운트했다. 이후 재부팅에서 자동 마운트가 확인됐다.

`systemctl --root="$ROOT" enable ssh.service`는 WSL x86_64에서 ARM64
rootfs의 `update-rc.d`를 실행하려다 다음 오류가 발생했다.

``` text
chroot: failed to run command ‘/usr/sbin/update-rc.d’: Exec format error
```

이후 rootfs에 systemd wants 심볼릭 링크를 직접 생성했다.

``` bash
ROOT=/srv/nfs/cm5-node02
sudo mkdir -p "$ROOT/etc/systemd/system/multi-user.target.wants"
sudo ln -sfn /usr/lib/systemd/system/ssh.service \
  "$ROOT/etc/systemd/system/multi-user.target.wants/ssh.service"
sudo ln -sfn /usr/lib/systemd/system/ssh.service \
  "$ROOT/etc/systemd/system/sshd.service"
```

`systemctl --root="$ROOT" is-enabled ssh.service`와
`userconfig.service`는 모두 `enabled`로 확인됐다.

Node 02의 실제 첫 부팅 후: - hostname: `cm5-node02` - user:
`jaeyo` - SSH 접속 성공 - NFS root mount 성공 -
`/boot/firmware` mount 성공 - 재부팅 후 `systemctl --failed`:
`0 loaded units listed.`

## 9. 성능 측정 결과

Node 01에서 NFS 경로 `~/benchmark`에 `fio`를 실행했다.
`findmnt -T "$PWD"`로 경로가 NFS root에 있음을 확인했다.

### 9.1 fio 측정값

  -----------------------------------------------------------------------
  테스트                     fio BW               IOPS     평균 지연
  -------------- ------------------ ------------------ ------------------
  Sequential       57.5 MiB/s (60.3              57.49      17.39 ms
  write, 1MiB                 MB/s)
  block

  Sequential         106 MiB/s (111             106.11      9.42 ms
  read, 1MiB                  MB/s)
  block

  Random read,     8669 KiB/s (8877            2167.20       460 µs
  4KiB block                  kB/s)

  Random write,      857 KiB/s (878             214.33      4.664 ms
  4KiB block                  kB/s)
  -----------------------------------------------------------------------

테스트 파일 `~/benchmark/benchmark.dat`는 측정 후 삭제했다.

### 9.2 iperf3 및 ping

| 테스트 | 결과 |
| --- | --- |
| CM5 → WSL | sender 938 Mbps, receiver 936 Mbps |
| WSL → CM5 (`-R`) | sender 944 Mbps, receiver 941 Mbps |
| TCP retransmits | 0 |
| ping 20회 | 20 transmitted, 0 received, 100% loss |

TCP 대역폭은 양방향 약 936\~941Mbps로 확인됐다. Ping은 100% 손실이었지만
TCP 연결은 성공했다. ICMP 차단 가능성은 있으나 차단 위치와 원인은
확정되지 않았다.

### 9.3 측정 해석 주의

-   fio의 `direct=1`은 CM5 측 page cache 영향을 줄이지만, WSL/Windows 측
    캐시 영향을 완전히 제거한다고 보장하지 않는다.
-   단일 노드, 단일 작업, `ioengine=sync`, `iodepth=1` 테스트다.
-   두 노드 동시 부하 성능은 아직 측정하지 않았다.
-   실제 저장장치 비교를 동일 조건으로 수행한 것은 아니다.
-   1GbE 이론 최대는 125MB/s(십진 MB 기준)이며 실제 TCP throughput은
    프로토콜 오버헤드로 낮다.

## 10. Windows 운영 배치 파일

패키지의 `scripts/` 폴더에 실제 사용한 파일을 포함한다.

-   `Start_NanoCluster.bat`: Ubuntu WSL 시작, TFTP/NFS active 확인,
    `eth0`의 예상 IP 확인, 서버 준비 메시지 출력, `sleep infinity`로
    창을 유지한다.
-   `Monitor_NanoCluster_v2.bat`: WSL `tcpdump`를 PowerShell로
    스트리밍해 TFTP와 NFS를 색상 구분한다. 파일 저장은 하지 않는다.

운영 방식: 1. Windows PC 로그인. 2. 사용자가 `Start_NanoCluster.bat`를
수동 실행. 3. `[READY]` 메시지 확인. 4. NanoCluster 전원 켜기. 5.
필요하면 `Monitor_NanoCluster_v2.bat` 실행. 6. 모든 CM5를 정상 종료한 후
서버 실행 창을 닫는다.

Windows 부팅 시 자동 실행하는 작업 스케줄러는 사용자가 원하지 않으므로
등록하지 않는다.

## 11. 현재 검증된 상태

| 기능 | Node 01 | Node 02 |
| --- | --- | --- |
| EEPROM update success | 확인 | 확인 |
| DHCP 주소 할당 | 확인 | 확인 |
| TFTP kernel/initramfs 다운로드 | 확인 | 확인 |
| NFS root mount | 확인 | 확인 |
| `/boot/firmware` NFS mount | 확인 | 확인 |
| 사용자 계정 | 초기 설정 완료 | Headless 자동 설정 성공 |
| SSH 접속 | 성공 | 성공 |
| 재부팅 | 성공 | 성공 |
| `systemctl --failed` 0 | 확인 | 확인 |

두 노드가 함께 NanoCluster에 장착된 상태에서 TFTP 요청이 각각
`192.168.0.55`와 `192.168.0.56`으로 나타난 로그가 있다. Node 02가 NFS
root를 마운트하고 SSH 접속까지 성공했다.

## 12. 알려진 이슈 / 추가 검증

1.  TFTP 로그에 `armstub8-2712.bin not found`, Node 02의
    `pieeprom.sig not found`, `Early terminate` 메시지가 있었다. 이후
    커널 및 initramfs 다운로드와 OS 부팅이 성공했으므로 현재 차단 요인은
    아니지만, 원인과 필요 여부를 확정하지 않았다.
2.  Node 02 최초 부팅 직후 `boot-firmware.mount`와
    `systemd-growfs-root.service`가 failed로 표시됐다.
    `/boot/firmware`를 마운트한 뒤 재부팅 후에는 `systemctl --failed`가
    0이었다. growfs 오류의 구체적 원인과 해결 명령은 로그에서 확인되지
    않는다.
3.  Node 01에서 `nfs-common`이 없어서 `/boot/firmware` 마운트가
    실패했다. `nfs-common` 설치 후 수동 mount가 성공했다.
4.  Node 02의 `/boot/firmware`는 최초 rootfs 설정에서 `noauto`로
    두었다가 첫 부팅 후 제거하고 mount했다. 최종 재부팅 후 자동 mount가
    확인됐다.
5.  공유기 DHCP lease가 바뀌면 NFS exports 및 Windows Hyper-V firewall
    remote address를 수정해야 할 수 있다. 사용자는 공유기 설정 변경을
    원하지 않는다.
6.  WSL 서버는 Windows PC가 켜져 있고 WSL이 실행 중이어야 한다. PC
    절전/종료 시 노드의 NFS root 연결이 영향을 받는다.
7.  NFS exports는 `no_root_squash`를 사용한다. 신뢰된 LAN에서만 유지하고
    공개 문서에 보안 주의를 표시한다.
8.  K3s, containerd, overlayfs, 데이터베이스의 NFS root 환경 호환성은
    아직 검증하지 않았다.
9.  두 노드 동시 fio/iperf3 부하, 장시간 안정성, 서버 전원 차단 복구,
    WSL cold-start 반복 테스트는 아직 수행하지 않았다.

## 13. 다음 작업 우선순위

1.  두 노드 동시 콜드 부팅 테스트를 기록한다.
2.  Node 01/02 동시 NFS 성능을 측정한다.
3.  NFS 서버 부하와 Windows SSD 사용량을 모니터링한다.
4.  SSH 공개키 인증을 설정한다.
5.  Ansible로 노드 공통 설정을 자동화한다.
6.  Node 03\~07용 노드 추가 절차를 스크립트화한다.
7.  K3s 설치 전에 containerd 데이터 디렉터리와 overlayfs의 NFS 호환성을
    검증한다.
8.  필요하면 로컬 NVMe를 일부 노드에 추가해 데이터베이스/고IO 워크로드를
    분리한다.

## 14. Codex에 요청할 문서 사이트 구조

권장 도구: MkDocs Material + GitHub Actions + GitHub Pages.

권장 페이지: - Home / Overview - Architecture - Hardware - Windows +
WSL2 setup - TFTP server - EEPROM configuration - Node 01 build - Node
02 headless build - NFS root filesystem - Windows start/monitor
scripts - Benchmark results - Troubleshooting - Add Node 03\~07 -
Original lab log

`logs/LAB_LOG_2026-12-12_13.md`는 원본 실험 기록으로 보존한다. 별도의
설명 문서에서는 해당 로그를 참조한다.

공개 Pages를 만들기 전에 사설 IP, MAC 주소, 시리얼, 로컬 계정명 등 식별
정보를 익명화한 공개용 로그를 별도로 생성한다. 원본 로그는 저장소의
비공개 영역 또는 별도 비공개 보관본으로 유지하는 방식을 권장한다.

## Monitoring architecture decision (2026-12-13)

### Decision

Prometheus and Grafana will run centrally on the Windows PC's WSL2
Ubuntu instance. CM5 edge nodes will run only lightweight metric
exporters and application instrumentation. No Prometheus server or
Grafana server will run on CM5 nodes.

### Responsibilities

  -------------------------------------------------------------------------------
  Layer             Component            Location          Responsibility
  ----------------- -------------------- ----------------- ----------------------
  Central           Prometheus           WSL2 Ubuntu       Scrape and retain
  monitoring                                               metrics

  Visualization     Grafana              WSL2 Ubuntu       Dashboards and queries

  Host metrics      Node Exporter        Each CM5          Expose CPU, memory,
                                                           filesystem and network
                                                           metrics

  Application       Prometheus client    Node.js and       Expose
  metrics           libraries /          Python workloads  application-specific
                    `/metrics` endpoint  on CM5            metrics

  Kubernetes state  kube-state-metrics   K3s cluster       Expose Kubernetes
  (later phase)                                            object state

  Cluster resource  metrics-server       K3s cluster       Provide resource
  metrics (later                                           metrics to Kubernetes
  phase)                                                   APIs/HPA; not a
                                                           replacement for
                                                           Prometheus
  -------------------------------------------------------------------------------

### Design principles

1.  Keep monitoring servers off edge nodes to preserve RAM and CPU for
    workloads.
2.  Install only lightweight exporters and application instrumentation
    on edge nodes.
3.  Prometheus uses a pull model: it periodically scrapes edge metrics
    endpoints.
4.  Store Prometheus TSDB on WSL's local Linux filesystem, not on NFS
    exports.
5.  Store Grafana configuration and its local database on WSL local
    storage by default.
6.  Start with a short retention period and monitor WSL virtual disk
    growth.
7.  Expose metrics endpoints only to the trusted LAN / central
    Prometheus host.
8.  WSL is already critical for TFTP and NFS diskless boot. If Windows
    sleeps, shuts down, or WSL stops, node root filesystems and central
    monitoring are affected.

### Suggested rollout

-   Phase 1: install Prometheus and Grafana on WSL; configure scrape
    targets for Node 01 and Node 02.
-   Phase 2: install Node Exporter on both CM5 nodes and verify WSL can
    scrape `http://<node-ip>:9100/metrics`.
-   Phase 3: add application metrics to Python and Node.js workloads.
-   Phase 4: after K3s is installed, add kube-state-metrics and required
    K3s/container metrics exporters.
-   Phase 5: build Grafana dashboards for node health, CPU, memory,
    network, filesystem, and application throughput/latency.

### Important distinction

Node Exporter is an exporter, not a central monitoring server. It
exposes host metrics on each CM5; Prometheus in WSL performs collection
and storage. Application metrics are exposed by the application itself
or a lightweight exporter.
