# 명령어 사전

명령어를 복사하기 전에 실행 위치를 확인한다.

## Windows PowerShell

### USB 장치 확인

``` powershell
usbipd list
```

USB 장치의 BUSID, VID:PID, 이름, 공유/연결 상태를 확인한다.

### USB 장치 WSL 연결

``` powershell
usbipd bind --busid <BUSID>
usbipd attach --wsl --busid <BUSID>
```

`bind`는 WSL에서 사용할 수 있도록 장치를 공유 상태로 만들고, `attach`는
WSL에 연결한다. BUSID는 연결 시점마다 확인한다.

### SSH 접속

``` powershell
ssh jaeyo@192.168.0.55
ssh jaeyo@192.168.0.56
```

각 CM5의 SSH 서버에 접속한다.

## WSL Ubuntu

### 네트워크 확인

``` bash
ip -br -4 addr
ip route
```

IP 주소와 기본 경로를 확인한다.

### rpiboot 빌드

``` bash
sudo apt install -y pkg-config libusb-1.0-0-dev
make
```

빌드 도구와 libusb 개발 파일을 설치하고 usbboot 프로그램을 컴파일한다.

### EEPROM 업데이트

``` bash
sudo ../rpiboot -d . -j metadata
```

현재 recovery 디렉터리의 boot files를 사용하고 결과 metadata를 저장한다.

### TFTP 서비스

``` bash
sudo systemctl daemon-reload
sudo systemctl enable --now cm5-tftp.service
systemctl is-active cm5-tftp.service
```

unit 파일을 다시 읽고 TFTP 서비스를 활성화 및 시작한다.

### NFS export 반영

``` bash
sudo exportfs -rav
sudo exportfs -v
rpcinfo -p localhost
```

NFS export 및 RPC 포트를 확인한다.

### OS 이미지 파티션 마운트

``` bash
sudo mount -o loop,ro,offset=$((16384*512)),sizelimit=$((1048576*512)) \
  raspios-lite.img /mnt/cm5-boot
```

이미지 파일 안의 boot 파티션 시작 offset과 size를 지정해 읽기 전용으로
마운트한다.

### 파일 복사

``` bash
sudo rsync -aHAX --numeric-ids --info=progress2 \
  /mnt/cm5-root/ /srv/nfs/cm5-node01/
```

Linux root filesystem의 권한, 소유자, 링크, ACL 및 extended attributes를
보존해 복사한다.

## CM5 SSH shell

### 시스템 정보

``` bash
hostname
uptime
free -h
findmnt /
findmnt --mountpoint /boot/firmware
systemctl --failed
```

각 명령의 목적: - `hostname`: 노드 이름 확인. - `uptime`: 부팅 후 경과
시간과 load average. - `free -h`: 메모리 사용량. - `findmnt /`: root
filesystem이 NFS인지 확인. - `findmnt --mountpoint /boot/firmware`: boot
partition mount 확인. - `systemctl --failed`: 실패한 systemd unit 확인.

### 정상 종료 / 재부팅

``` bash
sudo poweroff
sudo reboot
```

각각 노드 정상 종료와 재부팅에 사용한다. NFS root를 사용하는 노드는
Windows/WSL 서버를 먼저 종료하지 말고 노드를 먼저 정상 종료한다.

## 명령별 옵션과 결과

SSH 실행 위치는 Windows PowerShell, Linux 명령은 아래 표에 지정한 셸이다. sudo는 시스템 파일 쓰기나 서비스 설정에 필요한 권한으로 명령을 실행한다. 오류가 기록된 사례는 [문제 해결](../troubleshooting/index.md)과 [시간순 실험 로그](../lab-log/raw/LAB_LOG_2026-12-12_13.md)에서 확인할 수 있다.

| 실행 위치 | 명령과 주요 옵션 | 정상 결과와 오류 확인 |
| --- | --- | --- |
| Windows PowerShell | usbipd list는 장치를 열거한다. 관리자 셸에서 bind --busid로 장치를 공유하고 attach --wsl --busid로 WSL에 전달한다. | BCM2712D0 Boot가 Attached 상태여야 한다. 재열거 후 BUSID가 달라졌다면 목록을 다시 읽고 새 BUSID로 연결한다. |
| WSL | lsusb로 USB 전달을 확인한다. grep은 필요한 문자열만 골라낸다. | Broadcom Boot 장치를 확인한다. 표시가 없으면 Windows 쪽 공유와 연결을 확인한다. |
| WSL 사용자 홈 | apt update는 목록을 갱신하고 apt install -y는 확인에 자동 응답한다. git clone --depth=1은 최근 커밋만 가져온다. cd는 작업 디렉터리를 바꾼다. make는 Makefile을 실행하며 ls -l 또는 -lh는 상세 목록 또는 읽기 쉬운 파일 크기를 표시한다. | usbboot 디렉터리에서 rpiboot가 생성된다. libusb 또는 pkg-config 오류는 개발 패키지를 설치한 뒤 다시 빌드한다. |
| WSL의 usbboot/recovery5 | update-pieeprom.sh로 boot.conf를 이미지에 반영한다. rpiboot -d .은 현재 recovery 디렉터리에서 부팅 파일을 읽고 -j metadata는 메타데이터를 저장한다. ls -lt는 최신 파일부터 표시하고 cat은 파일 내용을 출력한다. | pieeprom.bin과 서명이 생성되고 대상 Serial의 JSON을 확인한다. Waiting 상태가 계속되면 재연결과 WSL USB 전달 상태를 확인한다. |
| WSL | ip -br -4 addr는 IPv4 주소를 간략히 표시하고 ip route는 라우팅 표를 표시한다. | eth0에 192.168.0.17이 보인다. 주소가 다르면 미러 네트워크 설정과 Windows 인터페이스를 확인한다. |
| WSL | fdisk -l은 이미지의 파티션을 열거한다. mkdir -p는 누락된 상위 디렉터리도 만든다. mount -o loop,ro는 이미지를 읽기 전용 루프 장치로 열고 offset과 sizelimit는 섹터 수를 바이트 단위로 지정한다. | 부트와 루트 파일을 각각 읽을 수 있다. 마운트 오류 시 새 이미지에서 섹터 시작점, 크기 및 파일명을 다시 읽는다. |
| WSL | rsync -rt는 재귀 복사와 시간 보존, -aHAX는 보관 모드와 하드링크·ACL·확장 속성 보존, --numeric-ids는 숫자 UID/GID 보존, --info=progress2는 전체 진행률이다. 소스 끝의 /는 디렉터리 내용만 복사한다. umount는 이미지 마운트를 해제한다. | TFTP 디렉터리와 NFS root에 파일이 복사된다. 권한 오류는 실행 권한 및 목적지 파일시스템을 검사한다. 대상이 사용 중이면 해당 작업 디렉터리에서 나온 뒤 umount를 다시 실행한다. |
| WSL | systemctl daemon-reload는 유닛 정의를 다시 읽고 enable --now는 부팅 시 활성화와 즉시 시작을 적용한다. is-enabled/is-active는 상태를 묻는다. journalctl -u는 유닛을 고르고 -f는 새 로그를 따라간다. | enabled와 active가 표시되고 부팅 중 TFTP 전송 로그를 확인할 수 있다. 실패하면 유닛 로그와 69/UDP 포트 충돌 여부를 확인한다. |
| WSL | exportfs -rav의 -r은 재적용, -a는 전체, -v는 상세 출력이다. exportfs -v는 현재 export를, rpcinfo -p는 RPC 프로그램과 포트를, systemctl status --no-pager는 서비스 상태를 그대로 표시한다. | 두 노드의 export가 표시되고 RPC 목록에서 nfs 및 mountd를 확인한다. 누락 시 exports 파일, 서비스 상태, 방화벽 규칙을 확인한다. |
| WSL의 Node 02 루트 준비 단계 | sed -i로 fstab을 직접 편집한다. openssl passwd -6은 SHA-512 crypt 형식으로 해시를 만들고 printf와 sh -c는 계정 설정 파일을 작성한다. umask 077은 다른 사용자 권한을 차단한다. ln -sfn은 SSH 유닛의 심볼릭 링크를 갱신한다. | Node 02의 root와 boot 구성이 준비되고 재부팅 후 SSH 접속이 가능하다. 실험 중 초기 로그인 실패는 noauto와 SSH 활성화 링크, root 쪽의 초기 계정 파일을 함께 적용해 해결했다. |
| Windows → CM5 | ssh jaeyo@주소로 해당 노드에 접속한다. SSH가 준비되지 않은 Node 01에서는 로컬 콘솔에서 systemctl enable --now ssh를 실행한다. | 로그인 후 hostname으로 대상을 확인한다. Connection refused면 SSH 유닛 상태를, 인증 실패면 노드의 초기 계정 설정을 확인한다. |
| CM5 | mount -v는 상세 출력, -t nfs는 파일시스템 종류, -o vers=3,proto=tcp,nolock은 NFSv3/TCP와 별도 잠금 프로토콜 생략이다. findmnt --mountpoint는 정확한 마운트점을 확인한다. | /boot/firmware가 해당 노드의 TFTP 디렉터리를 가리킨다. mount.nfs 누락은 apt update와 apt install -y nfs-common으로 해결했다. |
| CM5 | hostname, uptime, free -h, findmnt /, systemctl --failed로 노드 이름, 부팅 경과, 읽기 쉬운 메모리 단위, 루트 마운트, 실패 유닛을 확인한다. | 노드 이름과 NFS 루트가 일치하고 실패한 유닛이 0개다. 실패 유닛이 있으면 상태 및 journalctl 로그를 확인한다. |
| CM5 | sudo poweroff와 sudo reboot는 각각 종료와 재부팅이다. | SSH가 끊기고 reboot의 경우 다시 접속할 수 있다. 재접속에 실패하면 공유기 임대 정보와 WSL의 TFTP/NFS 상태를 확인한다. |
| Node 01 및 WSL | fio와 iperf3의 위치와 옵션은 [벤치마크 페이지](../benchmark/node01.md)에 있다. ping -c 20은 ICMP를 20회 전송하고 rm은 실험 파일을 삭제한다. | fio의 BW/IOPS와 iperf3의 TCP 속도를 확인한다. ICMP는 실험에서 100% 손실이었으며 원인은 확인되지 않았다. TCP 측정은 양방향 성공했다. |
