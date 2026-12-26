
set -u
echo "=== warp3 start $(date -u) ==="
APT="sudo -E env DEBIAN_FRONTEND=noninteractive NEEDRESTART_MODE=a apt-get -y -qq -o Dpkg::Options::=--force-confdef -o Dpkg::Options::=--force-confold"
timeout 300 $APT update >/dev/null 2>&1 || true
timeout 300 $APT install wireguard-tools curl >/dev/null 2>&1 || echo "apt rc=$?"
which wg masscan curl
sudo modprobe wireguard 2>/dev/null || true
sudo ip link del wg0 2>/dev/null || true
mkdir -p /tmp/wgcf && cd /tmp/wgcf
if [ ! -x wgcf ]; then curl -sSL -o wgcf https://github.com/ViRb3/wgcf/releases/download/v2.3.1/wgcf_2.3.1_linux_amd64 && chmod +x wgcf; fi
rm -f wgcf-account.toml wgcf-profile.conf
./wgcf register --accept-tos >/dev/null 2>&1; echo "register rc=$?"
./wgcf generate >/dev/null 2>&1; echo "generate rc=$?"
python3 - <<'PY'
prof = open('/tmp/wgcf/wgcf-profile.conf').read().splitlines()
iface, peer, sec = {}, {}, None
for l in prof:
    s = l.strip()
    if s == '[Interface]': sec='i'; continue
    if s == '[Peer]': sec='p'; continue
    if not s or s.startswith('#') or '=' not in s: continue
    k,v = [x.strip() for x in s.split('=',1)]
    (iface if sec=='i' else peer)[k]=v
print("iface keys:", list(iface), "peer keys:", list(peer))
addr = iface.get('Address','').split(',')[0].strip()
conf = "[Interface]\nPrivateKey = %s\n\n[Peer]\nPublicKey = %s\nEndpoint = %s\nAllowedIPs = 0.0.0.0/0\nPersistentKeepalive = 15\n" % (
    iface['PrivateKey'], peer['PublicKey'], peer['Endpoint'])
open('/tmp/wgcf/warp.conf','w').write(conf)
open('/tmp/wgcf/addr.txt','w').write(addr)
print("waddr:", addr, "endpoint:", peer['Endpoint'])
PY
cat /tmp/wgcf/addr.txt; echo
sudo mkdir -p /etc/wireguard && sudo cp /tmp/wgcf/warp.conf /etc/wireguard/warp.conf
echo "--- conf head:"; sudo sed 's/PrivateKey = .*/PrivateKey = <hidden>/' /etc/wireguard/warp.conf
sudo ip link add wg0 type wireguard; echo "add rc=$?"
sudo wg setconf wg0 /etc/wireguard/warp.conf; echo "setconf rc=$?"
WADDR="$(cat /tmp/wgcf/addr.txt)"
sudo ip addr add "$WADDR" dev wg0; echo "addr rc=$?"
sudo ip link set mtu 1280 up dev wg0; echo "up rc=$?"
sleep 8
sudo wg show wg0
echo "--- ping/trace via wg0"
timeout 15 curl --interface wg0 -s --max-time 12 https://www.cloudflare.com/cdn-cgi/trace | grep -E '^(ip|warp|colo)=' || echo "trace failed rc=$?"
echo "=== warp3 done $(date -u) ==="
