
set -u
echo "=== warp4 start $(date -u) ==="
APT="sudo -E env DEBIAN_FRONTEND=noninteractive NEEDRESTART_MODE=a apt-get -y -qq -o Dpkg::Options::=--force-confdef -o Dpkg::Options::=--force-confold"
timeout 300 $APT update >/dev/null 2>&1 || true
timeout 300 $APT install wireguard-tools curl python3 >/dev/null 2>&1 || echo "apt rc=$?"
which wg curl
echo "--- udp egress probe"
python3 - <<'PY'
import socket, time
for host, port in [("1.1.1.1",53),("8.8.8.8",53),("162.159.192.1",2408),("162.159.193.1",2408)]:
    s=socket.socket(socket.AF_INET, socket.SOCK_DGRAM); s.settimeout(3)
    try:
        if port==53:
            # DNS query for example.com
            q=bytes.fromhex("abcd01000001000000000000076578616d706c6503636f6d0000010001")
            s.sendto(q,(host,port))
            try: d,_=s.recvfrom(512); print("udp",host,port,"got",len(d),"B")
            except Exception as e: print("udp",host,port,"no reply",e)
        else:
            s.sendto(b"\x01\x00\x00\x00"*2,(host,port))
            try: d,_=s.recvfrom(512); print("udp",host,port,"got",len(d),"B")
            except Exception as e: print("udp",host,port,"no reply",e)
    finally: s.close()
PY
sudo modprobe wireguard 2>/dev/null || true
sudo ip link del wg0 2>/dev/null || true
mkdir -p /tmp/wgcf && cd /tmp/wgcf
if [ ! -x wgcf ]; then curl -sSL -o wgcf https://github.com/ViRb3/wgcf/releases/download/v2.3.1/wgcf_2.3.1_linux_amd64 && chmod +x wgcf; fi
rm -f wgcf-account.toml wgcf-profile.conf
./wgcf register --accept-tos >/dev/null 2>&1; echo "reg rc=$?"
./wgcf generate >/dev/null 2>&1; echo "gen rc=$?"
python3 - <<'EX'
prof=open('/tmp/wgcf/wgcf-profile.conf').read().splitlines()
iface,peer,sec={},{},None
for l in prof:
    t=l.strip()
    if t=='[Interface]': sec='i'; continue
    if t=='[Peer]': sec='p'; continue
    if not t or t.startswith('#') or '=' not in t: continue
    k,v=[x.strip() for x in t.split('=',1)]
    (iface if sec=='i' else peer)[k]=v
addr=iface.get('Address','').split(',')[0].strip()
conf="[Interface]\nPrivateKey = %s\n\n[Peer]\nPublicKey = %s\nEndpoint = 162.159.192.1:2408\nAllowedIPs = 0.0.0.0/0\nPersistentKeepalive = 15\n"%(iface['PrivateKey'],peer['PublicKey'])
open('/tmp/wgcf/warp.conf','w').write(conf)
open('/tmp/wgcf/addr.txt','w').write(addr)
open('/tmp/wgcf/pub.txt','w').write(peer['PublicKey'])
print("warp addr",addr,"privlen",len(iface['PrivateKey']),"endpoint",peer['Endpoint'])
EX
sudo mkdir -p /etc/wireguard
sudo cp /tmp/wgcf/warp.conf /etc/wireguard/warp.conf
PUBWP=$(cat /tmp/wgcf/pub.txt)
ADDR=$(cut -d/ -f1 /tmp/wgcf/addr.txt)
sudo ip link add wg0 type wireguard
sudo wg setconf wg0 /etc/wireguard/warp.conf; echo "setconf rc=$?"
sudo ip addr add $ADDR/32 dev wg0
sudo ip link set mtu 1280 up dev wg0
for ep in 162.159.192.1:2408 162.159.192.1:500 162.159.192.1:4500 162.159.192.1:1701 162.159.193.1:2408 162.159.195.1:2408 188.114.96.1:2408 188.114.97.1:2408 188.114.98.1:2408 188.114.99.1:2408; do
  sudo wg set wg0 peer $PUBWP endpoint $ep 2>/dev/null
  sleep 6
  T=$(sudo wg show wg0 | grep transfer | tail -1)
  echo "ep=$ep $T"
  echo "$T" | grep -q " [1-9][0-9]* B received" && { echo "HANDSHAKE OK $ep"; break; }
done
echo "--- trace"
timeout 15 curl --interface wg0 -s --max-time 12 https://www.cloudflare.com/cdn-cgi/trace | grep -E '^(ip|warp|colo)=' || echo "trace failed"
echo "=== warp4 done $(date -u) ==="
