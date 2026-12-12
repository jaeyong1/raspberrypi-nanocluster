# TFTP 서버

## 역할

TFTP는 CM5 부트로더가 Linux kernel, initramfs, device tree 및 boot
configuration을 가져오는 데 사용한다. TFTP root는 `/srv/tftp`이며 노드별
하위 디렉터리를 사용한다.

## DHCP와 TFTP 분리

처음 dnsmasq에서 DHCP bind를 시도했을 때 `Address already in use`가
발생했다. Windows ICS가 UDP 67을 점유하고 있었다. 따라서 WSL dnsmasq는
DHCP를 사용하지 않고 TFTP 전용으로 실행했다. IP 주소는 ipTIME 공유기의
기존 DHCP가 할당한다.

## TFTP 설정

`/etc/cm5-tftp.conf`:

``` ini
port=0
interface=eth0
enable-tftp
tftp-root=/srv/tftp
tftp-port-range=50000,50010
log-facility=-
```

항목 설명: - `port=0`: dnsmasq DNS 기능 비활성화. - `interface=eth0`:
WSL의 eth0에서 서비스. - `enable-tftp`: TFTP 활성화. - `tftp-root`: TFTP
파일의 최상위 디렉터리. - `tftp-port-range`: 데이터 전송에 사용할 포트
범위. - `log-facility=-`: 로그를 표준 출력/journal에 기록.

## systemd 서비스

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

활성화:

``` bash
sudo systemctl daemon-reload
sudo systemctl enable --now cm5-tftp.service
systemctl is-enabled cm5-tftp.service
systemctl is-active cm5-tftp.service
```

설명: - `daemon-reload`: systemd unit 파일 다시 읽기. - `enable`: WSL
systemd가 시작될 때 자동 시작하도록 등록. - `--now`: 지금 즉시 서비스
시작. - `is-enabled` / `is-active`: 자동 시작 여부와 현재 실행 상태
확인.

## 노드별 TFTP 파일

``` text
/srv/tftp/
├── f9be0a67/
└── b962748f/
```

부팅 중 요청된 파일 예: - `config.txt` - `cmdline.txt` -
`kernel_2712.img` - `initramfs_2712` - `bcm2712-rpi-cm5l-cm5io.dtb` -
`overlays/*`

## 로그 확인

``` bash
sudo journalctl -u cm5-tftp.service -f
```

`-f`는 로그를 실시간 follow한다.
