# Node 01 --- 원본 성능 측정 출력

> 아래 명령과 출력은 사용자가 2026-12-12에 공유한 터미널 기록을 바탕으로
> 정리했다. 프롬프트의 로컬 사용자명만 `<LOCAL_USER>`로 치환했다. 숫자,
> 단위, fio 출력 값은 공유된 내용에 맞춰 보존했다.

## 1. NFS 경로 확인

실행:

``` bash
mkdir -p ~/benchmark
cd ~/benchmark
findmnt -T "$PWD"
```

실제 출력:

``` text
TARGET SOURCE    FSTYPE OPTIONS
/      192.168.0.17:/srv/nfs/cm5-node01
                 nfs    rw,relatime,vers=3,rsize=1048576,wsize=1048576,namlen=255,hard,nolock,fatal_neterrors=none,proto=tcp,p
```

## 2. Sequential write

실행:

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

전체 출력:

``` text
seq-write: (g=0): rw=write, bs=(R) 1024KiB-1024KiB, (W) 1024KiB-1024KiB, (T) 1024KiB-1024KiB, ioengine=sync, iodepth=1
fio-3.39
Starting 1 process
seq-write: Laying out IO file (1 file / 1024MiB)
Jobs: 1 (f=1): [W(1)][100.0%][w=58.0MiB/s][w=58 IOPS][eta 00m:00s]
seq-write: (groupid=0, jobs=1): err= 0: pid=2088: Sat Dec 12 13:40:40 2026
  write: IOPS=57, BW=57.5MiB/s (60.3MB/s)(1024MiB/17814msec); 0 zone resets
    clat (usec): min=15611, max=66123, avg=17368.15, stdev=1906.02
     lat (usec): min=15629, max=66134, avg=17390.54, stdev=1905.70
    clat percentiles (usec):
     |  1.00th=[16319],  5.00th=[16450], 10.00th=[16581], 20.00th=[16712],
     | 30.00th=[16909], 40.00th=[16909], 50.00th=[17171], 60.00th=[17171],
     | 70.00th=[17433], 80.00th=[17433], 90.00th=[18220], 95.00th=[19530],
     | 99.00th=[21627], 99.50th=[22152], 99.90th=[31327], 99.95th=[66323],
     | 99.99th=[66323]
   bw (  KiB/s): min=51200, max=61440, per=100.00%, avg=58865.37, stdev=1672.89, samples=35
   iops        : min=   50, max=   60, avg=57.49, stdev= 1.63, samples=35
  lat (msec)   : 20=96.19%, 50=3.71%, 100=0.10%
  cpu          : usr=0.16%, sys=0.16%, ctx=1026, majf=0, minf=5
  IO depths    : 1=100.0%, 2=0.0%, 4=0.0%, 8=0.0%, 16=0.0%, 32=0.0%, >=64=0.0%
     submit    : 0=0.0%, 4=100.0%, 8=0.0%, 16=0.0%, 32=0.0%, 64=0.0%, >=64=0.0%
  complete    : 0=0.0%, 4=100.0%, 8=0.0%, 16=0.0%, 32=0.0%, 64=0.0%, >=64=0.0%
     issued rwts: total=0,1024,0,0 short=0,0,0,0 dropped=0,0,0,0
     latency   : target=0, window=0, percentile=100.00%, depth=1

Run status group 0 (all jobs):
  WRITE: bw=57.5MiB/s (60.3MB/s), 57.5MiB/s-57.5MiB/s (60.3MB/s-60.3MB/s), io=1024MiB (1074MB), run=17814-17814msec
```

## 3. Sequential read

실행:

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

전체 출력:

``` text
seq-read: (g=0): rw=read, bs=(R) 1024KiB-1024KiB, (W) 1024KiB-1024KiB, (T) 1024KiB-1024KiB, ioengine=sync, iodepth=1
fio-3.39
Starting 1 process
Jobs: 1 (f=1): [R(1)][100.0%][r=106MiB/s][r=106 IOPS][eta 00m:00s]
seq-read: (groupid=0, jobs=1): err= 0: pid=2095: Sat Dec 12 13:41:04 2026
  read: IOPS=106, BW=106MiB/s (111MB/s)(1024MiB/9652msec)
    clat (usec): min=9231, max=10028, avg=9423.38, stdev=70.39
     lat (usec): min=9231, max=10029, avg=9423.51, stdev=70.39
    clat percentiles (usec):
     |  1.00th=[ 9241],  5.00th=[ 9241], 10.00th=[ 9372], 20.00th=[ 9372],
     | 30.00th=[ 9372], 40.00th=[ 9372], 50.00th=[ 9503], 60.00th=[ 9503],
     | 70.00th=[ 9503], 80.00th=[ 9503], 90.00th=[ 9503], 95.00th=[ 9503],
     | 99.00th=[ 9634], 99.50th=[ 9634], 99.90th=[ 9634], 99.95th=[10028],
     | 99.99th=[10028]
   bw (  KiB/s): min=108544, max=110592, per=100.00%, avg=108651.79, stdev=469.84, samples=19
   iops        : min=  106, max=  108, avg=106.11, stdev= 0.46, samples=19
  lat (msec)   : 10=99.90%, 20=0.10%
  cpu          : usr=0.02%, sys=0.23%, ctx=1025, majf=0, minf=69
  IO depths    : 1=100.0%, 2=0.0%, 4=0.0%, 8=0.0%, 16=0.0%, 32=0.0%, >=64=0.0%
     submit    : 0=0.0%, 4=100.0%, 8=0.0%, 16=0.0%, 32=0.0%, 64=0.0%, >=64=0.0%
     complete  : 0=0.0%, 4=100.0%, 8=0.0%, 16=0.0%, 32=0.0%, 64=0.0%, >=64=0.0%
     issued rwts: total=1024,0,0,0 short=0,0,0,0 dropped=0,0,0,0
     latency   : target=0, window=0, percentile=100.00%, depth=1

Run status group 0 (all jobs):
   READ: bw=106MiB/s (111MB/s), 106MiB/s-106MiB/s (111MB/s-111MB/s), io=1024MiB (1074MB), run=9652-9652msec
```

## 4. Random read 4KiB

실행:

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

전체 출력:

``` text
random-read: (g=0): rw=randread, bs=(R) 4096B-4096B, (W) 4096B-4096B, (T) 4096B-4096B, ioengine=sync, iodepth=1
fio-3.39
Starting 1 process
Jobs: 1 (f=1): [r(1)][100.0%][r=8624KiB/s][r=2156 IOPS][eta 00m:00s]
random-read: (groupid=0, jobs=1): err= 0: pid=2102: Sat Dec 12 13:41:38 2026
  read: IOPS=2167, BW=8669KiB/s (8877kB/s)(254MiB/30001msec)
    clat (usec): min=208, max=1296, avg=459.89, stdev=43.95
     lat (usec): min=208, max=1296, avg=460.02, stdev=43.96
    clat percentiles (usec):
     |  1.00th=[  241],  5.00th=[  429], 10.00th=[  437], 20.00th=[  449],
     | 30.00th=[  453], 40.00th=[  457], 50.00th=[  461], 60.00th=[  469],
     | 70.00th=[  474], 80.00th=[  478], 90.00th=[  490], 95.00th=[  506],
     | 99.00th=[  553], 99.50th=[  578], 99.90th=[  635], 99.95th=[  652],
     | 99.99th=[  766]
  bw (  KiB/s): min= 7976, max=15464, per=99.99%, avg=8668.80, stdev=900.49, samples=60
   iops        : min= 1994, max= 3866, avg=2167.20, stdev=225.12, samples=60
  lat (usec)   : 250=1.72%, 500=91.60%, 750=6.67%, 1000=0.01%
  lat (msec)   : 2=0.01%
  cpu          : usr=0.31%, sys=1.57%, ctx=65024, majf=0, minf=6
  IO depths    : 1=100.0%, 2=0.0%, 4=0.0%, 8=0.0%, 16=0.0%, 32=0.0%, >=64=0.0%
     submit    : 0=0.0%, 4=100.0%, 8=0.0%, 16=0.0%, 32=0.0%, 64=0.0%, >=64=0.0%
     complete  : 0=0.0%, 4=100.0%, 8=0.0%, 16=0.0%, 32=0.0%, 64=0.0%, >=64=0.0%
     issued rwts: total=65016,0,0,0 short=0,0,0,0 dropped=0,0,0,0
     latency   : target=0, window=0, percentile=100.00%, depth=1

Run status group 0 (all jobs):
  READ: bw=8669KiB/s (8877kB/s), 8669KiB/s-8669KiB/s (8877kB/s-8877kB/s), io=254MiB (266MB), run=30001-30001msec
```

## 5. Random write 4KiB

실행:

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

전체 출력:

``` text
random-write: (g=0): rw=randwrite, bs=(R) 4096B-4096B, (W) 4096B-4096B, (T) 4096B-4096B, ioengine=sync, iodepth=1
fio-3.39
Starting 1 process
Jobs: 1 (f=1): [w(1)][100.0%][w=816KiB/s][w=204 IOPS][eta 00m:00s]
random-write: (groupid=0, jobs=1): err= 0: pid=2109: Sat Dec 12 13:42:11 2026
  write: IOPS=214, BW=857KiB/s (878kB/s)(25.1MiB/30003msec); 0 zone resets
    clat (usec): min=1447, max=17883, avg=4663.56, stdev=1738.67
     lat (usec): min=1447, max=17884, avg=4663.85, stdev=1738.69
    clat percentiles (usec):
     |  1.00th=[ 1582],  5.00th=[ 1729], 10.00th=[ 2868], 20.00th=[ 3261],
     | 30.00th=[ 3621], 40.00th=[ 4178], 50.00th=[ 4490], 60.00th=[ 5080],
     | 70.00th=[ 5407], 80.00th=[ 5800], 90.00th=[ 6849], 95.00th=[ 7373],
     | 99.00th=[10028], 99.50th=[10552], 99.90th=[13173], 99.95th=[15664],
     | 99.99th=[17957]
  bw (  KiB/s): min=  720, max= 1016, per=99.97%, avg=857.33, stdev=76.30, samples=60
   iops        : min=  180, max=  254, avg=214.33, stdev=19.07, samples=60
  lat (msec)   : 2=8.04%, 4=28.99%, 10=61.99%, 20=0.98%
  cpu          : usr=0.02%, sys=0.21%, ctx=6431, majf=0, minf=5
  IO depths    : 1=100.0%, 2=0.0%, 4=0.0%, 8=0.0%, 16=0.0%, 32=0.0%, >=64=0.0%
     submit    : 0=0.0%, 4=100.0%, 8=0.0%, 16=0.0%, 32=0.0%, 64=0.0%, >=64=0.0%
  complete    : 0=0.0%, 4=100.0%, 8=0.0%, 16=0.0%, 32=0.0%, 64=0.0%, >=64=0.0%
     issued rwts: total=0,6430,0,0 short=0,0,0,0 dropped=0,0,0,0
     latency   : target=0, window=0, percentile=100.00%, depth=1

Run status group 0 (all jobs):
  WRITE: bw=857KiB/s (878kB/s), 857KiB/s-857KiB/s (878kB/s-878kB/s), io=25.1MiB (26.3MB), run=30003-30003msec
```

테스트 파일 삭제:

``` bash
rm ~/benchmark/benchmark.dat
```

## 6. iperf3 및 ping

실행:

``` bash
iperf3 -c 192.168.0.17 -t 10
iperf3 -c 192.168.0.17 -t 10 -R
ping -c 20 192.168.0.17
```

CM5 → WSL 전체 출력:

``` text
Connecting to host 192.168.0.17, port 5201
[  5] local 192.168.0.55 port 38184 connected to 192.168.0.17 port 5201
[ ID] Interval           Transfer     Bitrate         Retr  Cwnd
[  5]   0.00-1.00   sec   113 MBytes   950 Mbits/sec    0    404 KBytes
[  5]   1.00-2.00   sec   112 MBytes   938 Mbits/sec    0    404 KBytes
[  5]   2.00-3.00   sec   111 MBytes   931 Mbits/sec    0    404 KBytes
[  5]   3.00-4.00   sec   112 MBytes   938 Mbits/sec    0    404 KBytes
[  5]   4.00-5.00   sec   112 MBytes   935 Mbits/sec    0    404 KBytes
[  5]   5.00-6.00   sec   112 MBytes   938 Mbits/sec    0    404 KBytes
[  5]   6.00-7.00   sec   112 MBytes   935 Mbits/sec    0    404 KBytes
[  5]   7.00-8.00   sec   112 MBytes   940 Mbits/sec    0    423 KBytes
[  5]   8.00-9.00   sec   111 MBytes   933 Mbits/sec    0    423 KBytes
[  5]   9.00-10.01  sec   112 MBytes   934 Mbits/sec    0    423 KBytes
- - - - - - - - - - - - - - - - - - - - - - - - -
[ ID] Interval           Transfer     Bitrate         Retr
[  5]   0.00-10.01  sec  1.09 GBytes   938 Mbits/sec    0            sender
[  5]   0.00-10.01  sec  1.09 GBytes   936 Mbits/sec                  receiver

iperf Done.
```

WSL → CM5 reverse 전체 출력:

``` text
Connecting to host 192.168.0.17, port 5201
Reverse mode, remote host 192.168.0.17 is sending
[  5] local 192.168.0.55 port 60284 connected to 192.168.0.17 port 5201
[ ID] Interval           Transfer     Bitrate
[  5]   0.00-1.00   sec   112 MBytes   940 Mbits/sec
[  5]   1.00-2.00   sec   112 MBytes   942 Mbits/sec
[  5]   2.00-3.00   sec   112 MBytes   941 Mbits/sec
[  5]   3.00-4.00   sec   112 MBytes   942 Mbits/sec
[  5]   4.00-5.00   sec   112 MBytes   941 Mbits/sec
[  5]   5.00-6.00   sec   112 MBytes   941 Mbits/sec
[  5]   6.00-7.00   sec   112 MBytes   942 Mbits/sec
[  5]   7.00-8.00   sec   112 MBytes   941 Mbits/sec
[  5]   8.00-9.00   sec   112 MBytes   942 Mbits/sec
[  5]   9.00-10.00  sec   112 MBytes   941 Mbits/sec
- - - - - - - - - - - - - - - - - - - - - - - - -
[ ID] Interval           Transfer     Bitrate
[  5]   0.00-10.00  sec  1.10 GBytes   944 Mbits/sec                  sender
[  5]   0.00-10.00  sec  1.10 GBytes   941 Mbits/sec                  receiver

iperf Done.
```

Ping 전체 출력:

``` text
PING 192.168.0.17 (192.168.0.17) 56(84) bytes of data.

--- 192.168.0.17 ping statistics ---
20 packets transmitted, 0 received, 100% packet loss, time 19432ms
```
