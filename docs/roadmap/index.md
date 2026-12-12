# 프로젝트 로드맵

## 현재

-   [x] CM5 Lite 4GB Node 01 Diskless Boot
-   [x] CM5 Lite 4GB Node 02 Headless Diskless Boot
-   [x] WSL TFTP/NFS 중앙 서버
-   [x] Windows Start/Monitor batch files
-   [x] Node 01 fio/iperf3 baseline

## 다음 단계

-   [ ] 두 노드 동시 콜드 부팅 및 장시간 안정성 테스트
-   [ ] 두 노드 동시 NFS/네트워크 성능 측정
-   [ ] Prometheus/Grafana를 WSL에 설치
-   [ ] Node Exporter를 각 CM5에 설치
-   [ ] Python / Node.js 애플리케이션 메트릭
-   [ ] SSH key 기반 인증
-   [ ] Ansible 기반 노드 설정 자동화
-   [ ] Node 03\~07 추가
-   [ ] CM5 Lite 2GB worker 구매 및 검증
-   [ ] K3s server/agent 구성
-   [ ] containerd snapshotter와 NFS root 호환성 검증
-   [ ] Zenoh / Zenoh-Pico 통신 실험
-   [ ] 분산 Node.js / Python workload
-   [ ] 장애 복구 및 workload 재배치 실험

## 목표 아키텍처

``` mermaid
flowchart TB
    WSL["WSL central<br/>TFTP + NFS + Prometheus + Grafana"]
    CP["Node 01 / 4GB<br/>K3s Server"]
    A2["Node 02 / 4GB<br/>K3s Agent + Zenoh Router"]
    A3["Node 03 / 2GB<br/>Worker"]
    A4["Node 04 / 2GB<br/>Worker"]
    A5["Node 05 / 2GB<br/>Zenoh-Pico"]
    A6["Node 06 / 2GB<br/>Worker"]
    A7["Node 07 / 2GB<br/>Worker"]
    WSL --> CP
    WSL --> A2
    WSL --> A3
    WSL --> A4
    WSL --> A5
    WSL --> A6
    WSL --> A7
    CP --- A2
    A2 --- A3
    A3 --- A4
    A4 --- A5
    A5 --- A6
    A6 --- A7
```

이 구성은 목표안이며 아직 구매/설치/검증이 완료되지 않았다.

## 기술적 선행 검증

K3s를 설치하기 전에 NFS root 환경에서 containerd OverlayFS snapshotter가
정상 동작하는지 확인해야 한다. Prometheus TSDB는 WSL 로컬 filesystem에
저장한다. etcd/데이터베이스의 쓰기 성능과 내구성도 별도로 평가한다.
