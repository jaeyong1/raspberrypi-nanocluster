# 단품 CM5 물리 설치

이 페이지는 CM5 한 장을 NanoCluster 슬롯에 설치하고 USB Boot 및 일반
네트워크 부팅을 준비하는 과정을 설명한다.

!!! warning "전원 안전"
    CM5를 장착하거나 분리하기 전에 NanoCluster의 PD 및 PoE 전원을 모두 분리한다. 커넥터 방향을 확인하고 무리한 힘을 주지 않는다.

## 1. 준비물

-   CM5 모듈
-   NanoCluster carrier / IO board
-   전원 어댑터
-   Ethernet 케이블
-   USB-C 데이터 케이블 (충전 전용 케이블은 사용하지 않음)
-   Windows PC
-   EEPROM 작업 시 BOOT 버튼/보드 점퍼 절차 확인

## 2. 모듈 장착

1.  NanoCluster 전원을 끈다.
2.  CM5를 CM4/CM5 어댑터의 보드 간 커넥터에 맞춰 장착한다.
3.  CM5를 장착한 어댑터를 NanoCluster 메인보드의 빈 슬롯에 삽입한다.
4.  모듈이 기울거나 한쪽 커넥터만 걸리지 않았는지 확인한다.
5.  Ethernet 및 전원 연결을 준비한다.

아래 자체 도식은 조립 순서와 연결 지점을 나타낸다. 커넥터 방향과 고정 구조는 [Sipeed 공식 CM4/CM5 조립 그림](https://wiki.sipeed.com/hardware/en/cluster/NanoCluster/use.html#cm4-and-cm5-installation)에서 확인한다.

~~~mermaid
flowchart LR
    CM["CM5 모듈"] -->|"보드 간 커넥터"| AD["CM4/CM5 어댑터"]
    AD -->|"슬롯 삽입"| NC["NanoCluster 메인보드"]
    AD --- BOOT["어댑터의 BOOT 버튼"]
    AD --- OTG["어댑터의 USB-C OTG 포트"]
~~~

## 3. EEPROM 작업용 USB 연결

1. 대상 CM5 어댑터의 BOOT 버튼을 누른 채 USB-C **OTG 포트**를 데이터 케이블로 Windows PC에 연결한다.
2. Windows 장치 관리자에서 BCM2712D0 Boot가 나타나면 버튼을 놓는다.
3. PowerShell에서 usbipd list를 실행해 현재 BUSID를 찾는다. 옵션 없이 연결된 USB 장치의 목록과 공유 상태를 출력한다.
4. 장치가 보이지 않으면 케이블이 데이터를 지원하는지, 어댑터의 OTG 포트에 연결했는지 확인한 뒤 BOOT 버튼을 누른 채 다시 연결한다. 이후 [usbipd와 EEPROM 업데이트](eeprom-rpiboot.md)를 진행한다.

버튼과 포트의 공식 절차는 [Sipeed CM4/CM5 Flashing](https://wiki.sipeed.com/hardware/en/cluster/NanoCluster/use.html#cm4cm5-flashing)을 참고한다.

``` mermaid
flowchart TD
    A["NanoCluster 전원 OFF / 대상 CM5 준비"] --> B["BOOT 버튼 누름"]
    B --> C["USB-C 데이터 케이블을 Windows PC에 연결"]
    C --> D["Windows: BCM2712D0 Boot 확인"]
    D --> E["usbipd bind / attach"]
    E --> F["WSL lsusb 확인"]
    F --> G["rpiboot 실행"]
    G --> H["EEPROM metadata 확인"]
```

`rpiboot` 실행 시 다음 안내가 표시됐다.

``` text
Please fit the EMMC_DISABLE / nRPIBOOT jumper before connecting the power and USB cables to the target device.
```

실제 보드에서는 BOOT 버튼 절차로 USB Boot 장치를 인식시켰다. BOOT 버튼과
`EMMC_DISABLE / nRPIBOOT` jumper의 관계는 캐리어 보드 버전/설계에 따라
다를 수 있으므로 사진과 제조사 매뉴얼을 추가해 확정한다.

## 4. 일반 네트워크 부팅 연결

EEPROM 설정이 끝난 뒤에는: 1. USB Boot 작업을 마친다. 2. CM5를
NanoCluster에 정상 장착한다. 3. Ethernet을 연결한다. 4. WSL의 TFTP/NFS
서버를 준비한다. 5. NanoCluster 전원을 켠다. 6. DHCP로 IP를 받고
TFTP/NFS 부팅을 진행한다.

Node 01은 HDMI/키보드로 최초 사용자 설정을 수행했다. Node 02는
`userconf.txt`를 사용해 Headless 설정을 성공시켰다.

## 5. 사진 추가 위치

`docs/assets/photos/cm5-installation/`,
`docs/assets/photos/boot-button-usb/`에 실제 사진을 추가한다.
