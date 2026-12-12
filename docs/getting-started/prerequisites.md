# 사전 준비

## 하드웨어

-   Sipeed NanoCluster carrier / IO board
-   Raspberry Pi CM5 Lite 4GB (현재 2개)
-   데이터 전송을 지원하는 USB-C 케이블
-   Gigabit Ethernet 연결
-   안정적인 전원 공급
-   EEPROM/초기 사용자 설정 시 선택적으로 HDMI 모니터와 USB 키보드

## 소프트웨어

| 구성 | 확인된 버전/상태 |
| --- | --- |
| Windows | 10.0.26300.10253 |
| WSL | 2.5.10.0 |
| WSL kernel | 6.6.87.2-1 |
| Ubuntu | WSL 배포판 이름 `Ubuntu` |
| WSL networking | `mirrored` |
| usbipd | 설치되어 USB 장치 attach에 사용 |
| rpiboot | raspberrypi/usbboot 소스 빌드 |
| dnsmasq | 2.91 |
| NFS server | Linux kernel nfsd |

## 네트워크 계획

| 장치 | IP | 역할 |
| --- | --- | --- |
| ipTIME 공유기 | `192.168.0.1` | 기존 DHCP |
| Windows/WSL | `192.168.0.17` | TFTP/NFS 중앙 서버 |
| Node 01 | `192.168.0.55` | CM5 |
| Node 02 | `192.168.0.56` | CM5 |

공유기 설정은 변경하지 않는 것이 프로젝트 운영 원칙이다. WSL dnsmasq는
DHCP를 비활성화하고 TFTP만 제공한다.

## WSL 환경 확인 명령

실행 위치: WSL Ubuntu.

``` bash
wslinfo --networking-mode
ip -br -4 addr
ip route
```

설명: - `wslinfo --networking-mode`: WSL 네트워크 모드 확인. -
`ip -br -4 addr`: IPv4 주소를 간결하게 표시. - `ip route`: 기본
게이트웨이와 라우팅 확인.

현재 확인된 WSL 인터페이스는 `eth0`, 주소는 `192.168.0.17/24`였다.
