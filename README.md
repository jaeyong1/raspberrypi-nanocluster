# Raspberry Pi CM5 NanoCluster

Windows 11의 WSL2에서 TFTP와 NFS를 제공하고, Sipeed NanoCluster에서 Raspberry Pi CM5 Lite 두 대를 디스크 없이 부팅하는 구축 기록이다. Node 01의 HDMI 초기 설정, Node 02의 Headless 설치, 운영 배치 파일, 벤치마크와 7노드 확장 계획을 포함한다.

- [NanoCluster 기술 문서](https://jaeyong1.github.io/raspberrypi-nanocluster/)
- [아키텍처](docs/architecture/index.md)
- [실험 로그](docs/lab-log/index.md)
- [Windows 운영 스크립트](scripts/)

## 로컬 빌드

Python 가상환경을 활성화한 뒤 저장소 루트에서 실행한다.

    python -m pip install -r requirements.txt
    python -m mkdocs build --strict
    python -m mkdocs serve

첫 명령은 문서 빌드 의존성을 설치한다. 두 번째 명령은 경고가 있으면 실패 처리하고 성공 시 site/를 생성한다. 세 번째 명령의 미리보기 주소는 http://127.0.0.1:8000/ 이다. MkDocs 모듈을 찾지 못하면 가상환경과 의존성 설치 상태를 확인한다.

GitHub Pages는 저장소 Settings → Pages에서 Source를 GitHub Actions로 설정한다.
