# 문제 해결 기록

## 1. dnsmasq DHCP bind 실패

증상:

``` text
dnsmasq: failed to bind DHCP server socket: Address already in use
```

확인 결과 Windows ICS (`SharedAccess`)가 UDP 67을 점유하고 있었다. WSL
dnsmasq에서 DHCP를 비활성화하고 TFTP 전용으로 구성했다. 공유기 DHCP는
그대로 사용했다.

## 2. rpiboot 빌드 실패

증상:

``` text
pkg-config: not found
fatal error: libusb.h: No such file or directory
```

해결:

``` bash
sudo apt install -y pkg-config libusb-1.0-0-dev
make
```

## 3. USB 장치가 WSL에서 보이지 않음

확인:

``` powershell
usbipd list
```

공유/연결:

``` powershell
usbipd bind --busid <BUSID>
usbipd attach --wsl --busid <BUSID>
```

WSL:

``` bash
lsusb
```

USB 장치가 재열거되면 BUSID 상태를 다시 확인하고 재attach가 필요할 수
있다.

## 4. Node 01 NFS boot mount 실패

초기에는 `nfs-common`과 `/usr/sbin/mount.nfs`가 없었다. `nfs-common`
설치 후 직접 NFS mount가 성공했다. 오류 메시지는 원본 로그에서 확인한다.

## 5. Node 02 systemctl --root Exec format error

WSL x86_64에서 ARM64 rootfs의 `update-rc.d`를 실행하려다
`Exec format error`가 발생했다. 이후 systemd wants symlink를 직접 만들어
SSH 자동 시작을 준비했고, 실제 Headless 부팅과 SSH 접속에 성공했다.

## 6. Node 02 최초 부팅 failed units

최초 `systemctl --failed`에는 `boot-firmware.mount`와
`systemd-growfs-root.service`가 있었다. `/boot/firmware`를 마운트하고
fstab을 조정한 뒤 재부팅했으며, 이후 failed units는 0이었다. growfs 최초
실패의 구체적 원인은 미확정이다.

## 7. TFTP 파일 not found / Early terminate

`armstub8-2712.bin not found`, Node 02 `pieeprom.sig not found`,
`Early terminate` 로그가 있었다. 이후 kernel/initramfs 전송과 OS 부팅이
성공했다. 이 메시지들의 모든 원인이 확인된 것은 아니므로 치명적 오류로
단정하지 않는다.

## 8. Ping 100% loss

CM5에서 WSL로 ping 20회가 모두 응답하지 않았지만 iperf3 TCP는 양방향 약
936\~941Mbps로 성공했다. ICMP 차단 가능성이 있지만 차단 위치와 원인은
미확정이다.
