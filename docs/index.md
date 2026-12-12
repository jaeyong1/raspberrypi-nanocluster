# Raspberry Pi CM5 NanoCluster

**Sipeed NanoCluster와 Raspberry Pi Compute Module 5로 만드는 Diskless
Edge Cluster 학습 프로젝트**

이 문서는 하드웨어 준비부터 EEPROM, USB Boot, TFTP/NFS 네트워크 부팅,
노드 운영, 성능 측정, K3s 및 분산 애플리케이션 학습까지 진행 과정을
기록한다.

!!! info "프로젝트 상태" 현재 CM5 4GB Lite 두 노드의 TFTP/NFS Diskless
Boot와 SSH 접속을 확인했다. K3s, Zenoh, Prometheus/Grafana 운영 구성과
나머지 노드 확장은 향후 작업이다.

## 현재 구성

| 항목 | 값 |
| --- | --- |
| 컴퓨트 모듈 | CM5 Lite 4GB × 2 |
| Hostname | `cm5-node01`, `cm5-node02` |
| WSL 서버 | `192.168.0.17` |
| Node 01 IP | `192.168.0.55` |
| Node 02 IP | `192.168.0.56` |
| 부팅 방식 | EEPROM → DHCP → TFTP → NFS root |
| 로컬 저장장치 | SD/eMMC/NVMe 없이 부팅 |
| 중앙 서버 | Windows PC + WSL2 Ubuntu |

## 전체 구조

``` mermaid
flowchart TB
    PC["Windows PC"]
    WSL["WSL2 Ubuntu<br/>192.168.0.17"]
    TFTP["TFTP / dnsmasq"]
    NFS["NFS Server"]
    PC --> WSL
    WSL --> TFTP
    WSL --> NFS
    TFTP --> C1["CM5 Node 01<br/>192.168.0.55"]
    TFTP --> C2["CM5 Node 02<br/>192.168.0.56"]
    NFS --> C1
    NFS --> C2
    C1 --> APP1["Linux + workloads"]
    C2 --> APP2["Linux + workloads"]
```

## 문서 안내

-   [아키텍처](architecture/index.md): 네트워크와 부팅 흐름
-   [하드웨어](hardware/overview.md): 구성과 구매 기록
-   [단품 노드 물리 설치](setup/physical-install.md): 모듈 장착과 BOOT
    버튼/USB
-   [USB Boot와 EEPROM](setup/eeprom-rpiboot.md): usbipd와 rpiboot
-   [Node 01](setup/node01.md): 첫 노드 설치
-   [Node 02 Headless](setup/node02-headless.md): 키보드 없이 초기 설정
-   [TFTP](services/tftp.md) / [NFS](services/nfs.md): 중앙 부팅 서버
-   [벤치마크](benchmark/node01.md): fio와 iperf3
-   [모니터링](monitoring/architecture.md): WSL 중앙 Prometheus/Grafana
    설계

## 프로젝트 방향

현재 두 노드를 기반으로 Node 03\~07을 추가하고, K3s에서 Node.js/Python
애플리케이션을 분산 실행한다. Zenoh/Zenoh-Pico 통신을 학습하고,
Prometheus/Grafana는 WSL 중앙에서 운영하며 엣지 노드에는 exporter와
애플리케이션 메트릭만 둔다.
