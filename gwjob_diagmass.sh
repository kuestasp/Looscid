cat >/tmp/inner.sh <<'INNER'
set -u
echo "=== diag start $(date -u) ==="
APT="sudo -E env DEBIAN_FRONTEND=noninteractive NEEDRESTART_MODE=a apt-get -y -qq -o Dpkg::Options::=--force-confdef -o Dpkg::Options::=--force-confold"
timeout 300 $APT update >/dev/null 2>&1 || true
timeout 300 $APT install wireguard-tools masscan curl python3 >/dev/null 2>&1 || echo "apt rc=$?"
which wg masscan
sudo modprobe wireguard 2>/dev/null || true
sudo ip link del wg0 2>/dev/null || true
mkdir -p /tmp/wgcf && cd /tmp/wgcf
[ -x wgcf ] || { curl -sSL -o wgcf https://github.com/ViRb3/wgcf/releases/download/v2.3.1/wgcf_2.3.1_linux_amd64 && chmod +x wgcf; }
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
EX
sudo mkdir -p /etc/wireguard && sudo cp /tmp/wgcf/warp.conf /etc/wireguard/warp.conf
sudo ip link add wg0 type wireguard
sudo wg setconf wg0 /etc/wireguard/warp.conf
ADDR=$(cut -d/ -f1 /tmp/wgcf/addr.txt)
sudo ip addr add $ADDR/32 dev wg0
sudo ip link set mtu 1280 up dev wg0
sleep 6
TRACE=$(timeout 15 curl --interface wg0 -s --max-time 12 https://www.cloudflare.com/cdn-cgi/trace || true)
echo "$TRACE" | grep -E '^(ip|warp|colo)='
echo "wgstat before:"; sudo wg show wg0 | grep transfer
cat >/tmp/t.txt <<'TGT'
1.12.0.0-1.15.255.255
8.208.0.0-8.208.135.255
8.209.36.0-8.209.192.255
8.211.232.0-8.212.92.255
8.212.188.0-8.214.159.255
8.220.240.0-8.220.247.255
8.221.0.0-8.221.151.255
8.228.0.0-8.237.255.255
TGT
echo "slice cidrs=$(wc -l < /tmp/t.txt) (approx 700k IPs, expect ~60s at 12000 pps)"
echo "--- pass A: masscan via wg0 (status on, no /dev/null) ---"
S=$(date +%s)
sudo timeout -s INT -k 20 400 masscan -i wg0 --rate 12000 -p20128 --open-only -oL /tmp/oA.txt -iL /tmp/t.txt --wait 5 --retries 0 2>&1 | tr '\r' '\n' | tail -20
echo "passA rc=$? elapsed=$(( $(date +%s) - S ))s ol=$(wc -l < /tmp/oA.txt 2>/dev/null || echo 0)"
echo "wgstat after A:"; sudo wg show wg0 | grep -E "transfer|endpoint"
echo "--- pass B: masscan direct eth0 ---"
IFACE=$(ip route show default | awk '{print $5; exit}')
echo "default iface=$IFACE"
S=$(date +%s)
sudo timeout -s INT -k 20 400 masscan -i $IFACE --rate 12000 -p20128 --open-only -oL /tmp/oB.txt -iL /tmp/t.txt --wait 5 --retries 0 2>&1 | tr '\r' '\n' | tail -8
echo "passB rc=$? elapsed=$(( $(date +%s) - S ))s ol=$(wc -l < /tmp/oB.txt 2>/dev/null || echo 0)"
echo "=== diag done $(date -u) ==="

INNER
timeout -k 5 1200 bash /tmp/inner.sh >/tmp/inner.log 2>&1
rc=$?
cat /tmp/inner.log
echo "INNER_RC=$rc"
