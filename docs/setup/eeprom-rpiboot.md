# USB Boot, usbipd 및 EEPROM 업데이트

## 1. rpiboot 소스 준비 및 빌드

실행 위치: WSL Ubuntu.

``` bash
sudo apt update
sudo apt install -y pkg-config libusb-1.0-0-dev
git clone --depth=1 https://github.com/raspberrypi/usbboot
cd ~/usbboot
make
ls -l rpiboot
```

명령 설명: - `apt update`: Ubuntu 패키지 목록 갱신. - `pkg-config`: 빌드
시 libusb 컴파일/링크 플래그 조회. - `libusb-1.0-0-dev`: USB Boot
프로그램 컴파일용 헤더와 개발 라이브러리. - `git clone`: 공식 usbboot
저장소 복제. - `make`: `rpiboot` 실행 파일 빌드. - `ls -l`: 실행 파일
생성 여부와 권한 확인.

초기에는 `pkg-config: not found`, `libusb.h: No such file or directory`
오류가 있었다. 위 개발 패키지 설치 후 빌드에 성공했다.

## 2. EEPROM boot.conf

실행 위치: WSL Ubuntu.

`~/usbboot/recovery5/boot.conf`:

``` ini
[all]
BOOT_UART=1
POWER_OFF_ON_HALT=1
BOOT_ORDER=0xf2461
TFTP_IP=192.168.0.17
```

항목 설명: - `BOOT_UART=1`: 부팅 UART 진단 출력을 활성화. -
`POWER_OFF_ON_HALT=1`: halt 시 전원 동작 설정. - `BOOT_ORDER=0xf2461`:
사용자가 기록한 부팅 순서 값. - `TFTP_IP`: 네트워크 부팅 파일을 제공하는
WSL TFTP 서버 주소.

## 3. EEPROM 이미지 생성

``` bash
cd ~/usbboot/recovery5
./update-pieeprom.sh
ls -lh pieeprom.bin pieeprom.sig
```

`update-pieeprom.sh`는 `boot.conf` 설정을 원본 EEPROM 이미지에 반영해
`pieeprom.bin`과 서명 파일을 생성한다.

## 4. Windows USB 장치 확인

Windows 관리자 PowerShell:

``` powershell
usbipd list
```

Node 02에서 실제 확인된 항목 예:

``` text
BUSID  VID:PID    DEVICE             STATE
2-3    0a5c:2712  BCM2712D0 Boot     Not shared
```

BUSID는 매번 달라질 수 있으므로 고정값으로 가정하지 않는다.

## 5. USB 장치를 WSL에 연결

PowerShell:

``` powershell
usbipd bind --busid 2-3
usbipd attach --wsl --busid 2-3
usbipd list
```

설명: - `bind`: 해당 USB 장치를 WSL에 공유할 수 있도록 등록. -
`attach --wsl`: 장치를 WSL2 배포판에 연결. - `usbipd list`: 연결 상태를
재확인.

WSL Ubuntu:

``` bash
lsusb
```

기대 장치 예:

``` text
ID 0a5c:2712 Broadcom Corp. BCM2712D0 Boot
```

## 6. rpiboot 실행

WSL Ubuntu:

``` bash
cd ~/usbboot/recovery5
mkdir -p metadata
sudo ../rpiboot -d . -j metadata
```

옵션 설명: - `-d .`: 현재 디렉터리의 recovery boot files를 사용. -
`-j metadata`: EEPROM 업데이트 결과 metadata JSON을 지정 폴더에 저장.

USB 장치가 재열거되어 WSL 연결이 끊기면 PowerShell에서 `usbipd list`를
다시 확인하고 필요하면 다음을 재실행한다.

``` powershell
usbipd attach --wsl --busid <CURRENT_BUSID>
```

## 7. 성공 확인

``` bash
ls -lt metadata/
cat metadata/<SERIAL>.json
```

확인할 필드: - `EEPROM_UPDATE`: `success` - `USER_SERIAL_NUM` -
`MAC_ADDR` - `EEPROM_HASH` - `SD_EMMC_BOOT_DISABLED`

장치 식별자는 [노드 인벤토리](../architecture/index.md)와 대조한다.

Node 01과 Node 02 모두 `EEPROM_UPDATE: success`를 확인했다.
