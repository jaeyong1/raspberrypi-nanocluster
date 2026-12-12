# Node 01 성능 측정

## 테스트 조건

-   대상: CM5 Node 01
-   NFS root: `/srv/nfs/cm5-node01`
-   네트워크: Gigabit Ethernet
-   fio: 3.39
-   fio 위치: `~/benchmark` (NFS root 위)
-   테스트 파일: 1GiB, 테스트 종료 후 삭제
-   fio: `ioengine=sync`, `iodepth=1`, `direct=1`

## 결과 요약

| 테스트 | BW | IOPS | 평균 latency |
| --- | --- | --- | --- |
| Sequential write, 1MiB | 57.5 MiB/s (60.3 MB/s) | 57.49 | 17.39 ms |
| Sequential read, 1MiB | 106 MiB/s (111 MB/s) | 106.11 | 9.42 ms |
| Random read, 4KiB | 8669 KiB/s (8877 kB/s) | 2167.20 | 460 µs |
| Random write, 4KiB | 857 KiB/s (878 kB/s) | 214.33 | 4.664 ms |

## 테스트 명령

Node 01 SSH 셸의 ~/benchmark 디렉터리에서 실행한다. --name은 결과의 작업 이름, --filename은 테스트 파일이다. --rw의 read, randread, randwrite는 각각 순차 읽기, 임의 읽기, 임의 쓰기를 뜻한다. --runtime=30과 --time_based는 30초 동안 반복한다. 정상 출력에는 BW, IOPS, 평균 지연이 나온다. 측정 결과는 위 표를 참고한다.

### Sequential write

``` bash
fio --name=seq-write \
    --filename=benchmark.dat \
    --size=1G \
    --bs=1M \
    --rw=write \
    --ioengine=sync \
    --direct=1 \
    --end_fsync=1 \
    --group_reporting
```

설명: - `--size=1G`: 1GiB 테스트 파일 크기. - `--bs=1M`: 1MiB block. -
`--rw=write`: 순차 쓰기. - `--ioengine=sync`: 동기 I/O. - `--direct=1`:
CM5 page cache 영향을 줄임. - `--end_fsync=1`: 테스트 마지막에 fsync. -
`--group_reporting`: job 결과를 그룹 단위로 출력.

### Sequential read

``` bash
fio --name=seq-read \
    --filename=benchmark.dat \
    --size=1G \
    --bs=1M \
    --rw=read \
    --ioengine=sync \
    --direct=1 \
    --group_reporting
```

### Random read 4KiB

``` bash
fio --name=random-read \
    --filename=benchmark.dat \
    --size=1G \
    --bs=4k \
    --rw=randread \
    --ioengine=sync \
    --direct=1 \
    --runtime=30 \
    --time_based \
    --group_reporting
```

### Random write 4KiB

``` bash
fio --name=random-write \
    --filename=benchmark.dat \
    --size=1G \
    --bs=4k \
    --rw=randwrite \
    --ioengine=sync \
    --direct=1 \
    --runtime=30 \
    --time_based \
    --end_fsync=1 \
    --group_reporting
```

테스트 파일 제거:

``` bash
rm ~/benchmark/benchmark.dat
```

## 네트워크 iperf3

WSL에서 먼저 iperf3 -s를 실행해 서버 모드로 대기시킨다. 아래 두 명령은 Node 01 SSH 셸에서 실행한다. -c는 서버 IP, -t 10은 측정 시간 10초, -R은 서버에서 클라이언트로 보내는 역방향이다. 정상 실행 시 sender와 receiver 결과가 나온다. 연결에 실패하면 WSL 서버가 실행 중인지와 TCP 5201 접근을 확인한다.

CM5 → WSL:

``` bash
iperf3 -c 192.168.0.17 -t 10
```

WSL → CM5:

``` bash
iperf3 -c 192.168.0.17 -t 10 -R
```

결과: - CM5 → WSL receiver: 936 Mbps - WSL → CM5 receiver: 941 Mbps -
TCP retransmits: 0

Ping:

``` bash
ping -c 20 192.168.0.17
```

실제 결과는 20 transmitted, 0 received, 100% loss였다. TCP iperf3는
성공했으므로 ICMP 응답 실패 원인은 확정되지 않았다.

## 해석 주의

`direct=1`은 클라이언트 CM5의 page cache 영향을 줄이지만 WSL/Windows
서버 측 캐시 영향을 완전히 제거하지 않는다. 테스트는 단일 노드/단일
job/iodepth 1 조건이다. 두 노드 동시 부하 결과는 아직 없다.

## 원본 출력

[성능 측정 원본 로그](../lab-log/raw/RAW_BENCHMARK_OUTPUTS.md)에 사용자가 공유한 fio/iperf3/ping 출력이
기록되어 있다.
