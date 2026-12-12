# Windows 운영 배치 파일

두 개의 배치 파일을 제공한다.

## 1. Start_NanoCluster.bat

역할: - WSL Ubuntu 실행 - `cm5-tftp.service`와 `nfs-server.service` 상태
확인 - WSL eth0가 `192.168.0.17`인지 확인 - 서버가 준비되면 `[READY]`
출력 - `sleep infinity`로 WSL 실행 세션을 유지

실제 준비 메시지:

``` text
Starting Ubuntu and checking NanoCluster services...
Waiting for TFTP, NFS and the expected LAN address.

[OK] TFTP and NFS are active. Server IP: 192.168.0.17
[READY] You can power on the NanoCluster.
Keep this window open until all nodes have shut down.
```

사용 순서: 1. Windows 로그인. 2. 사용자가 Start 배치 파일을 실행. 3.
READY 메시지 확인. 4. NanoCluster 전원 켜기. 5. 모든 노드를 정상 종료할
때까지 Start 창 유지. 6. 노드 종료 후 Start 창을 닫는다.

Windows 로그인 시 자동 실행은 사용하지 않는다.

## 2. Monitor_NanoCluster_v2.bat

역할: - WSL `tcpdump`를 실행해 실시간 패킷 출력. - TFTP와 NFS를 색상으로
구분. - 로그 파일 저장 없이 화면에만 출력. - `Ctrl+C`로 종료.

사용 시 Start 배치 파일은 유지하고 Monitor를 별도 창에서 실행한다.

## 파일 위치

실제 배치 파일은 repository의 `scripts/` 디렉터리에 보존한다.

## 주요 옵션과 오류 확인

| 실행 위치 | 명령 | 주요 옵션과 정상 결과 | 오류 확인 |
| --- | --- | --- | --- |
| Windows에서 Start 배치 실행 | wsl.exe, systemctl, ip, grep, sleep | -d Ubuntu는 배포판, --exec는 명령 직접 실행, is-active --quiet는 서비스 상태의 종료 코드 확인, ip -4 -o는 IPv4를 한 줄씩 표시, grep -Fq는 주소 문자열의 일치만 검사한다. [READY] 뒤 sleep infinity로 세션을 유지한다. | [ERROR]와 함께 서비스 상태와 주소가 표시된다. 출력에서 Ubuntu 배포판, 두 서비스 및 eth0 주소를 확인한다. |
| Windows의 별도 창에서 Monitor 배치 실행 | powershell.exe, wsl.exe, tcpdump | -NoLogo와 -NoProfile은 시작 배너와 사용자 프로필을 생략한다. -u root는 캡처 권한을 부여하고, tcpdump -i eth0는 캡처 인터페이스, -nn은 이름 해석 생략, -l은 줄 버퍼링, -q는 짧은 출력이다. 패킷이 있으면 [TFTP] 및 [NFS]가 표시된다. | 캡처 오류가 나면 Ubuntu 배포판, eth0 이름과 tcpdump 설치를 확인한다. |
