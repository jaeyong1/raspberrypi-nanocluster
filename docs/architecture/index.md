# 전체 시스템 아키텍처

이 페이지는 **Windows PC 안에서 실행되는 WSL2**, 가정용 네트워크,
NanoCluster 본체, 그리고 CM5 노드 사이의 포함 관계와 통신 흐름을 함께
보여준다.

## 1. 전체 시스템 도식

아래 도식은 현재 실제 구축한 부분과 향후 계획을 구분한다.

``` mermaid
flowchart TB
    subgraph HOME["가정용 LAN · 192.168.0.0/24"]
        direction TB

        ROUTER["ipTIME A6004NS 공유기<br/>192.168.0.1<br/>DHCP 서버"]

        subgraph PC["Windows PC · Windows 11"]
            direction TB
            HOST["Windows Host OS<br/>WSL2 실행 · usbipd · Hyper-V 방화벽"]

            subgraph WSL["WSL2 Ubuntu · jypc · jaeyo · Mirrored Networking"]
                direction TB
                ETH["eth0<br/>192.168.0.17/24"]
                TFTP["TFTP Server<br/>dnsmasq · UDP 69<br/>데이터 포트 50000-50010"]
                NFS["NFS Server<br/>NFSv3 · TCP 2049<br/>rpcbind 111 · mountd 20048"]
                PROM["Prometheus<br/>향후 설치 예정"]
                GRAF["Grafana<br/>향후 설치 예정"]

                ETH --> TFTP
                ETH --> NFS
                PROM --> GRAF
            end

            FW["Hyper-V Firewall<br/>WSL 인바운드 규칙"]
            HOST --> WSL
            HOST --- FW
        end

        subgraph CLUSTER["Sipeed NanoCluster"]
            direction TB

            N1["Node 01 · cm5-node01<br/>CM5 Lite · 4GB RAM · 4 CPU cores<br/>Linux user: jaeyo<br/>IP: 192.168.0.55<br/>MAC: 2c:cf:67:e3:90:70<br/>Serial: f9be0a67"]

            N2["Node 02 · cm5-node02<br/>CM5 Lite · 4GB RAM · 4 CPU cores<br/>Linux user: jaeyo<br/>IP: 192.168.0.56<br/>MAC: 2c:cf:67:e3:90:29<br/>Serial: b962748f"]

            subgraph FUTURE["추가 예정 노드 · 아직 미구축"]
                direction LR
                N3["Node 03<br/>CM5 Lite 2GB 후보"]
                N4["Node 04<br/>CM5 Lite 2GB 후보"]
                N5["Node 05<br/>CM5 Lite 2GB 후보"]
                N6["Node 06<br/>CM5 Lite 2GB 후보"]
                N7["Node 07<br/>CM5 Lite 2GB 후보"]
            end
        end

        ROUTER <-->|"LAN 연결"| PC
        ROUTER <-->|"LAN 연결"| CLUSTER

        ROUTER -->|"DHCP 주소 할당"| N1
        ROUTER -->|"DHCP 주소 할당"| N2
        ROUTER -.->|"향후 DHCP"| FUTURE

        TFTP <-->|"TFTP 부팅 파일"| N1
        NFS <-->|"NFS root / boot mount"| N1
        TFTP <-->|"TFTP 부팅 파일"| N2
        NFS <-->|"NFS root / boot mount"| N2

        FUTURE -.->|"향후 TFTP"| TFTP
        FUTURE -.->|"향후 NFS"| NFS
    end
```

### 도식에서 반드시 이해할 점

1.  **Windows PC가 물리적인 컴퓨터**다. WSL2는 그 Windows PC 안에서
    실행되는 Ubuntu Linux 환경이며 별도의 물리 서버가 아니다.
2.  WSL2 안에 `eth0` 네트워크 인터페이스가 있고, 현재 주소는
    `192.168.0.17`이다.
3.  WSL2 안에서 TFTP와 NFS 서비스를 실행한다.
4.  ipTIME 공유기(`192.168.0.1`)가 기존 DHCP 서버 역할을 한다. WSL의
    dnsmasq는 DHCP 서버가 아니라 TFTP 전용으로 구성했다.
5.  NanoCluster의 CM5는 공유기에서 IP를 할당받고, WSL의 TFTP에서 부팅
    파일을 내려받는다.
6.  Linux가 시작된 다음에는 WSL의 NFS에서 root filesystem과
    `/boot/firmware`를 마운트한다.
7.  Node 03\~07은 확장 목표이며 아직 구매·구축하지 않았다.

## 2. 현재 노드 인벤토리

| 항목 | Node 01 | Node 02 |
| --- | --- | --- |
| Hostname | `cm5-node01` | `cm5-node02` |
| Linux username | `jaeyo` | `jaeyo` |
| 모델 | CM5 Lite | CM5 Lite |
| RAM | 4GB | 4GB |
| CPU | Cortex-A76 4코어 | Cortex-A76 4코어 |
| IP | `192.168.0.55` | `192.168.0.56` |
| MAC | `2c:cf:67:e3:90:70` | `2c:cf:67:e3:90:29` |
| Serial | `f9be0a67` | `b962748f` |
| TFTP 경로 | `/srv/tftp/f9be0a67` | `/srv/tftp/b962748f` |
| NFS root | `/srv/nfs/cm5-node01` | `/srv/nfs/cm5-node02` |
| 상태 | 구축 및 SSH 확인 | Headless 구축 및 재부팅 확인 |

## 3. 부팅 데이터 흐름

``` mermaid
sequenceDiagram
    participant CM as CM5 Node
    participant DHCP as ipTIME DHCP<br/>192.168.0.1
    participant TFTP as WSL2 TFTP<br/>192.168.0.17
    participant NFS as WSL2 NFS<br/>192.168.0.17

    CM->>DHCP: DHCP Discover / Request
    DHCP-->>CM: IP 주소 할당
    Note over CM: EEPROM의 TFTP_IP=192.168.0.17
    CM->>TFTP: config.txt / kernel / initramfs 요청
    TFTP-->>CM: 부팅 파일 전송
    CM->>CM: Linux kernel 및 initramfs 실행
    CM->>NFS: NFS root mount 요청
    NFS-->>CM: 노드별 root filesystem 제공
    CM->>NFS: /boot/firmware mount 요청
    NFS-->>CM: 노드별 boot 파일 제공
    Note over CM: Linux 부팅 및 SSH 접속 가능
```

## 4. WSL2 내부 서비스와 데이터 경로

``` text
Windows PC
└── WSL2 Ubuntu (eth0: 192.168.0.17)
    ├── TFTP Server (dnsmasq)
    │   ├── /srv/tftp/f9be0a67/  → Node 01
    │   └── /srv/tftp/b962748f/  → Node 02
    │
    ├── NFS Server
    │   ├── /srv/nfs/cm5-node01/ → Node 01 root
    │   └── /srv/nfs/cm5-node02/ → Node 02 root
    │
    ├── Prometheus (향후 설치)
    └── Grafana (향후 설치)
```

## 5. 모니터링의 향후 배치

Prometheus와 Grafana는 CM5에 설치하지 않고 WSL2에서 중앙 실행할
계획이다. 각 CM5에는 Node Exporter와 Node.js/Python 애플리케이션 메트릭
노출 기능만 둔다.

``` mermaid
flowchart TB
    subgraph CENTRAL["Windows PC 안의 WSL2 Ubuntu"]
        P["Prometheus<br/>메트릭 수집 및 저장"]
        G["Grafana<br/>대시보드"]
        P --> G
    end
    subgraph EDGE["NanoCluster Edge Nodes"]
        A["Node 01<br/>Node Exporter + 앱 메트릭"]
        B["Node 02<br/>Node Exporter + 앱 메트릭"]
        C["Node 03-07<br/>향후 exporter + 앱 메트릭"]
    end
    P -->|"HTTP scrape"| A
    P -->|"HTTP scrape"| B
    P -.->|"향후 HTTP scrape"| C
```

Prometheus TSDB와 Grafana 데이터는 NFS export가 아닌 WSL의 로컬 Linux
파일시스템에 저장한다.

## 6. 운영상 중요한 의존성

-   Windows PC가 종료되거나 절전되면 WSL2가 중지될 수 있다.
-   WSL2가 중지되면 TFTP/NFS 서비스가 중단된다.
-   NFS root를 사용하는 CM5는 서버와 네트워크에 의존한다.
-   노드를 먼저 `sudo poweroff`로 정상 종료한 뒤 중앙 서버를 종료한다.
-   ipTIME 공유기의 기존 DHCP 설정은 변경하지 않는다.


## 7. 전체 시스템 도식 (고정폭 텍스트 버전)

Mermaid 그래프가 표시되지 않는 환경에서도 전체 포함 관계를 확인할 수 있도록 같은 구성을 텍스트 도식으로도 제공한다. 좁은 화면에서는 가로 스크롤로 확인할 수 있다.

```text
┌───────────────────────────────────────────────────────────────┐
│ Windows PC (Windows 11)                                      │
│                                                               │
│  ┌─────────────────────────────────────────────────────────┐  │
│  │ WSL2 Ubuntu (Mirrored Networking)                       │  │
│  │                                                         │  │
│  │  eth0 : 192.168.0.17/24                                 │  │
│  │                                                         │  │
│  │  ┌──────────────────┐  ┌──────────────────┐              │  │
│  │  │ TFTP Server      │  │ NFS Server       │              │  │
│  │  │ dnsmasq          │  │ NFSv3            │              │  │
│  │  │ UDP 69           │  │ TCP 2049         │              │  │
│  │  └──────────────────┘  └──────────────────┘              │  │
│  │                                                         │  │
│  │  ┌──────────────────┐  ┌──────────────────┐              │  │
│  │  │ Prometheus       │  │ Grafana          │              │  │
│  │  │ (향후 설치)      │  │ (향후 설치)      │              │  │
│  │  └──────────────────┘  └──────────────────┘              │  │
│  └─────────────────────────────────────────────────────────┘  │
└───────────────────────────────┬───────────────────────────────┘
                                │
                         Gigabit Ethernet
                                │
                 ┌──────────────┴──────────────┐
                 │ ipTIME A6004NS 공유기       │
                 │ 192.168.0.1                 │
                 │ DHCP Server                 │
                 └──────────────┬──────────────┘
                                │
                 ┌──────────────┴──────────────┐
                 │ Sipeed NanoCluster          │
                 │                             │
                 │  ┌───────────────────────┐  │
                 │  │ Node 01               │  │
                 │  │ cm5-node01 / 4GB      │  │
                 │  │ IP 192.168.0.55       │  │
                 │  │ MAC 2c:cf:67:e3:90:70 │  │
                 │  │ Serial f9be0a67       │  │
                 │  └───────────────────────┘  │
                 │                             │
                 │  ┌───────────────────────┐  │
                 │  │ Node 02               │  │
                 │  │ cm5-node02 / 4GB      │  │
                 │  │ IP 192.168.0.56       │  │
                 │  │ MAC 2c:cf:67:e3:90:29 │  │
                 │  │ Serial b962748f       │  │
                 │  └───────────────────────┘  │
                 │                             │
                 │  ┌───────────────────────┐  │
                 │  │ Node 03 ~ Node 07    │  │
                 │  │ CM5 Lite 2GB 후보    │  │
                 │  │ 추가 예정             │  │
                 │  └───────────────────────┘  │
                 └─────────────────────────────┘
```

이 텍스트 도식은 장비와 소프트웨어의 포함 관계를 단순하게 표현한다. 실제 LAN 연결, DHCP 흐름, TFTP/NFS 통신은 앞의 Mermaid 도식과 부팅 시퀀스 다이어그램을 함께 참고한다.
