# 하드웨어 구성

## 현재 사용 중인 장비

  -----------------------------------------------------------------------
  항목                    구성                    상태
  ----------------------- ----------------------- -----------------------
  Carrier / IO board      Sipeed NanoCluster 호환 사용 중, 정확한
                          보드                    SKU/리비전 추후 기록

  Compute Module          Raspberry Pi CM5 Lite   2개 사용 중
                          4GB

  eMMC                    Lite 모듈, eMMC 없음    미사용

  SD card                 사용하지 않음           Diskless

  NVMe                    현재 미사용             향후 선택

  네트워크                Gigabit Ethernet        사용 중

  중앙 서버               Windows PC + WSL2       사용 중
                          Ubuntu
  -----------------------------------------------------------------------

두 노드 모두 OS root는 WSL NFS export에서 제공된다.

## 향후 구매 후보

추가 노드 03\~07은 비용과 워크로드를 고려해 CM5 Lite 2GB를 후보로 검토
중이다. 아직 구매 완료가 아니다. 2GB 노드는 K3s Worker, 경량
Node.js/Python workload, Zenoh-Pico 실습 후보로 계획한다.

## 구매 정보

정확한 SKU, 판매처, 구매일, 가격, 링크는 [구매 목록](bom.md)에 실제
영수증과 상품 페이지를 확인한 뒤 기록한다.
