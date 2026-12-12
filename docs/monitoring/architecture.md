# 중앙 모니터링 아키텍처

## 확정된 설계

Prometheus와 Grafana는 Windows PC의 WSL2 Ubuntu에서 중앙 실행한다. CM5
엣지 노드에는 가벼운 exporter와 애플리케이션 계측만 둔다.

``` mermaid
flowchart TB
    subgraph WSL["Windows PC / WSL2 Ubuntu"]
      P["Prometheus<br/>scrape + TSDB"]
      G["Grafana<br/>dashboards"]
      P --> G
    end
    subgraph EDGE["NanoCluster edge nodes"]
      N1["Node 01<br/>node_exporter + app /metrics"]
      N2["Node 02<br/>node_exporter + app /metrics"]
      N3["Node 03-07<br/>future exporters + app metrics"]
    end
    N1 -->|"HTTP scrape"| P
    N2 -->|"HTTP scrape"| P
    N3 -->|"HTTP scrape"| P
```

## 역할 분리

| 구성 요소 | 위치 | 역할 |
| --- | --- | --- |
| Prometheus | WSL | 메트릭 수집 및 TSDB 저장 |
| Grafana | WSL | 대시보드 |
| Node Exporter | 각 CM5 | CPU/RAM/filesystem/network 메트릭 |
| Python Prometheus client | Python 앱 | 앱 메트릭 |
| Node.js Prometheus client | Node.js 앱 | 앱 메트릭 |
| kube-state-metrics | K3s 설치 후 | Kubernetes 오브젝트 상태 |
| metrics-server | K3s 설치 후 | Metrics API/HPA용 리소스 메트릭 |

Prometheus는 각 노드의 `/metrics` endpoint를 주기적으로 scrape한다. 엣지
노드에 Prometheus/Grafana 서버를 설치하지 않는다.

## 데이터 저장

Prometheus TSDB는 WSL 로컬 Linux filesystem에 저장한다. NFS
export(`/srv/nfs`)에 Prometheus TSDB를 두지 않는다. Grafana 설정과 내장
DB도 WSL 로컬 filesystem에 둔다.

## 도입 순서

1.  WSL에 Prometheus와 Grafana 설치.
2.  Node 01/02에 Node Exporter 설치.
3.  WSL Prometheus에서 `192.168.0.55:9100`, `192.168.0.56:9100` scrape.
4.  Python/Node.js 앱에 `/metrics` endpoint 추가.
5.  K3s 구축 후 kube-state-metrics 등 추가.
6.  Grafana에 CPU/RAM/network/application dashboard 구성.

## 운영 주의

WSL은 TFTP/NFS와 중앙 모니터링의 공통 의존성이다. Windows PC가
종료/절전되거나 WSL이 멈추면 NFS root를 사용하는 노드와 모니터링이
영향을 받는다.
