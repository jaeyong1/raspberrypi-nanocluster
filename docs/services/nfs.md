# NFS Root 서버

## 역할

NFS는 CM5가 Linux root filesystem을 네트워크에서 마운트하도록 제공한다.
노드별 root 경로를 분리해 운영한다.

``` text
/srv/nfs/
├── cm5-node01/
└── cm5-node02/
```

## NFS 서버 설정

`/etc/nfs.conf.d/cm5.conf`:

``` ini
[nfsd]
vers3=y
tcp=y
port=2049

[mountd]
port=20048
```

주요 서비스: - rpcbind: TCP/UDP 111 - mountd: TCP/UDP 20048 - NFS: TCP
2049

## exports

Node 01:

``` text
/srv/nfs/cm5-node01 192.168.0.55(rw,sync,no_subtree_check,no_root_squash)
/srv/tftp/f9be0a67 192.168.0.55(rw,sync,no_subtree_check,no_root_squash)
```

Node 02:

``` text
/srv/nfs/cm5-node02 192.168.0.56(rw,sync,no_subtree_check,no_root_squash)
/srv/tftp/b962748f 192.168.0.56(rw,sync,no_subtree_check,no_root_squash)
```

옵션 설명: - `rw`: 읽기/쓰기 허용. - `sync`: 서버가 변경 내용을
안정적으로 기록한 뒤 응답. - `no_subtree_check`: 하위 경로 검사 생략. -
`no_root_squash`: 클라이언트 root를 익명 사용자로 매핑하지 않음.
편리하지만 권한이 강하므로 신뢰된 내부 네트워크와 제한된 client IP에서만
사용.

## exports 반영과 확인

``` bash
sudo exportfs -rav
sudo exportfs -v
rpcinfo -p localhost
sudo systemctl status nfs-kernel-server --no-pager
```

설명: - `exportfs -rav`: exports 파일을 다시 읽고 export 반영. -
`exportfs -v`: 현재 export와 옵션 확인. - `rpcinfo -p`: RPC 프로그램 및
포트 확인. - `systemctl status`: NFS 서비스 상태 확인.

## Node root mount 설정

Node 02 `cmdline.txt`:

``` text
root=/dev/nfs boot=nfs nfsroot=192.168.0.17:/srv/nfs/cm5-node02,vers=3,tcp,nolock rw ip=dhcp rootwait
```

Node 02 `/etc/fstab`:

``` fstab
proc /proc proc defaults 0 0
192.168.0.17:/srv/tftp/b962748f /boot/firmware nfs defaults,_netdev,vers=3,proto=tcp,nolock 0 0
```

`_netdev`는 네트워크 파일시스템임을 systemd에 알린다. `nolock`은 lock
manager를 사용하지 않는다. 실제 애플리케이션에서 파일 잠금이 필요하면
별도 검증한다.

## 주의

Prometheus TSDB처럼 빈번한 random write와 자체 파일시스템 동작을
요구하는 데이터는 NFS export 위에 두지 않는다. Prometheus 데이터는 WSL
로컬 Linux filesystem에 둔다.
