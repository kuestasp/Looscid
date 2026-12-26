set -u
APT="sudo -E env DEBIAN_FRONTEND=noninteractive NEEDRESTART_MODE=a apt-get -y -qq"
timeout 180 $APT install wireguard-tools curl >/dev/null 2>&1 || true
sudo modprobe wireguard 2>/dev/null || true
sudo ip link del wg0 2>/dev/null || true

echo "=== TEST mullvad_0 mullvad_working.txt 80.66.197.166:51820 ==="
sudo ip link del wg0 2>/dev/null || true
sudo mkdir -p /etc/wireguard
sudo tee /etc/wireguard/wg0.conf >/dev/null <<'WGS'
[Interface]
PrivateKey = eOTAUUnLIlEC3hC0DMwwMj+C1mqJj27fAR6DzzUCskk=
[Peer]
PublicKey = Ett3njTwdDPA+fx7nUM9EmtAUWOXJ586P4OZFEsAAUc=
Endpoint = 80.66.197.166:51820
AllowedIPs = 0.0.0.0/0
PersistentKeepalive = 15
WGS
sudo ip link add wg0 type wireguard 2>/dev/null || true
sudo wg setconf wg0 /etc/wireguard/wg0.conf 2>&1 | head -2
sudo ip addr add 10.70.142.32/32 dev wg0 2>/dev/null || true
sudo ip link set mtu 1420 up dev wg0 2>/dev/null || true
sleep 8
timeout 12 curl --interface wg0 -s --max-time 10 https://am.i.mullvad.net/json | head -c 200; echo
sudo wg show wg0 2>/dev/null | grep -E "transfer|endpoint" | head -2


echo "=== TEST mullvad_1 mullvad_working.txt 80.66.197.3:51820 ==="
sudo ip link del wg0 2>/dev/null || true
sudo mkdir -p /etc/wireguard
sudo tee /etc/wireguard/wg0.conf >/dev/null <<'WGS'
[Interface]
PrivateKey = GP5bbx04PPZG7RSZKUpiSIlPgojNM4MG8MDblU32LHw=
[Peer]
PublicKey = tX1zfo0TPh0pX1ALF9d5S7O1UjMtDWcT4/RXZ6cTJGw=
Endpoint = 80.66.197.3:51820
AllowedIPs = 0.0.0.0/0
PersistentKeepalive = 15
WGS
sudo ip link add wg0 type wireguard 2>/dev/null || true
sudo wg setconf wg0 /etc/wireguard/wg0.conf 2>&1 | head -2
sudo ip addr add 10.76.77.131/32 dev wg0 2>/dev/null || true
sudo ip link set mtu 1420 up dev wg0 2>/dev/null || true
sleep 8
timeout 12 curl --interface wg0 -s --max-time 10 https://am.i.mullvad.net/json | head -c 200; echo
sudo wg show wg0 2>/dev/null | grep -E "transfer|endpoint" | head -2


echo "=== TEST mullvad_2 mullvad_working.txt 176.119.150.3:51820 ==="
sudo ip link del wg0 2>/dev/null || true
sudo mkdir -p /etc/wireguard
sudo tee /etc/wireguard/wg0.conf >/dev/null <<'WGS'
[Interface]
PrivateKey = UPWq6Xbhsx9Oh+DLRkJVURPPODKbtzcL9wdXwMSptkc=
[Peer]
PublicKey = 46oc58R5UuGfrcp+owNJztf4JEAgVKE+uBYjrxwg0ng=
Endpoint = 176.119.150.3:51820
AllowedIPs = 0.0.0.0/0
PersistentKeepalive = 15
WGS
sudo ip link add wg0 type wireguard 2>/dev/null || true
sudo wg setconf wg0 /etc/wireguard/wg0.conf 2>&1 | head -2
sudo ip addr add 10.73.139.236/32 dev wg0 2>/dev/null || true
sudo ip link set mtu 1420 up dev wg0 2>/dev/null || true
sleep 8
timeout 12 curl --interface wg0 -s --max-time 10 https://am.i.mullvad.net/json | head -c 200; echo
sudo wg show wg0 2>/dev/null | grep -E "transfer|endpoint" | head -2


echo "=== TEST mullvad_3 mullvad_working.txt 135.136.19.2:51820 ==="
sudo ip link del wg0 2>/dev/null || true
sudo mkdir -p /etc/wireguard
sudo tee /etc/wireguard/wg0.conf >/dev/null <<'WGS'
[Interface]
PrivateKey = yKl26+Z1cNqlASn153hEgKYBimpFrzu3mhNhkdmGgGM=
[Peer]
PublicKey = V7g+GpphZny5CWgDdClejTQX3ImrYFRh+CVETeOWRBU=
Endpoint = 135.136.19.2:51820
AllowedIPs = 0.0.0.0/0
PersistentKeepalive = 15
WGS
sudo ip link add wg0 type wireguard 2>/dev/null || true
sudo wg setconf wg0 /etc/wireguard/wg0.conf 2>&1 | head -2
sudo ip addr add 10.69.143.89/32 dev wg0 2>/dev/null || true
sudo ip link set mtu 1420 up dev wg0 2>/dev/null || true
sleep 8
timeout 12 curl --interface wg0 -s --max-time 10 https://am.i.mullvad.net/json | head -c 200; echo
sudo wg show wg0 2>/dev/null | grep -E "transfer|endpoint" | head -2


echo "=== TEST mullvad_4 mullvad_fresh.txt 80.66.197.166:51820 ==="
sudo ip link del wg0 2>/dev/null || true
sudo mkdir -p /etc/wireguard
sudo tee /etc/wireguard/wg0.conf >/dev/null <<'WGS'
[Interface]
PrivateKey = cLbexpVweQHHo1F9vi3Of0TSSiIZIH+HE01sbdtb6HY=
[Peer]
PublicKey = Ett3njTwdDPA+fx7nUM9EmtAUWOXJ586P4OZFEsAAUc=
Endpoint = 80.66.197.166:51820
AllowedIPs = 0.0.0.0/0
PersistentKeepalive = 15
WGS
sudo ip link add wg0 type wireguard 2>/dev/null || true
sudo wg setconf wg0 /etc/wireguard/wg0.conf 2>&1 | head -2
sudo ip addr add 10.74.3.83/32 dev wg0 2>/dev/null || true
sudo ip link set mtu 1420 up dev wg0 2>/dev/null || true
sleep 8
timeout 12 curl --interface wg0 -s --max-time 10 https://am.i.mullvad.net/json | head -c 200; echo
sudo wg show wg0 2>/dev/null | grep -E "transfer|endpoint" | head -2


echo "=== TEST mullvad_5 mullvad_fresh.txt 80.66.197.166:51820 ==="
sudo ip link del wg0 2>/dev/null || true
sudo mkdir -p /etc/wireguard
sudo tee /etc/wireguard/wg0.conf >/dev/null <<'WGS'
[Interface]
PrivateKey = eDxkc82Be4CwygyC+5ZccgTn40/XsbEWjL/huhHMZkA=
[Peer]
PublicKey = Ett3njTwdDPA+fx7nUM9EmtAUWOXJ586P4OZFEsAAUc=
Endpoint = 80.66.197.166:51820
AllowedIPs = 0.0.0.0/0
PersistentKeepalive = 15
WGS
sudo ip link add wg0 type wireguard 2>/dev/null || true
sudo wg setconf wg0 /etc/wireguard/wg0.conf 2>&1 | head -2
sudo ip addr add 10.69.32.78/32 dev wg0 2>/dev/null || true
sudo ip link set mtu 1420 up dev wg0 2>/dev/null || true
sleep 8
timeout 12 curl --interface wg0 -s --max-time 10 https://am.i.mullvad.net/json | head -c 200; echo
sudo wg show wg0 2>/dev/null | grep -E "transfer|endpoint" | head -2


echo "=== TEST mullvad_6 mullvad_fresh.txt 80.66.197.166:51820 ==="
sudo ip link del wg0 2>/dev/null || true
sudo mkdir -p /etc/wireguard
sudo tee /etc/wireguard/wg0.conf >/dev/null <<'WGS'
[Interface]
PrivateKey = 0EJ8JHi03Dmx/AzKvAqK98NSi3UhpZMcdiDg7RZqFlM=
[Peer]
PublicKey = Ett3njTwdDPA+fx7nUM9EmtAUWOXJ586P4OZFEsAAUc=
Endpoint = 80.66.197.166:51820
AllowedIPs = 0.0.0.0/0
PersistentKeepalive = 15
WGS
sudo ip link add wg0 type wireguard 2>/dev/null || true
sudo wg setconf wg0 /etc/wireguard/wg0.conf 2>&1 | head -2
sudo ip addr add 10.74.79.100/32 dev wg0 2>/dev/null || true
sudo ip link set mtu 1420 up dev wg0 2>/dev/null || true
sleep 8
timeout 12 curl --interface wg0 -s --max-time 10 https://am.i.mullvad.net/json | head -c 200; echo
sudo wg show wg0 2>/dev/null | grep -E "transfer|endpoint" | head -2


echo "=== TEST mullvad_7 mullvad_fresh.txt 80.66.197.166:51820 ==="
sudo ip link del wg0 2>/dev/null || true
sudo mkdir -p /etc/wireguard
sudo tee /etc/wireguard/wg0.conf >/dev/null <<'WGS'
[Interface]
PrivateKey = KB174VU/04KoaEMXyvmQXhekJCIPd1xmzUKpEfmwPXI=
[Peer]
PublicKey = Ett3njTwdDPA+fx7nUM9EmtAUWOXJ586P4OZFEsAAUc=
Endpoint = 80.66.197.166:51820
AllowedIPs = 0.0.0.0/0
PersistentKeepalive = 15
WGS
sudo ip link add wg0 type wireguard 2>/dev/null || true
sudo wg setconf wg0 /etc/wireguard/wg0.conf 2>&1 | head -2
sudo ip addr add 10.70.194.79/32 dev wg0 2>/dev/null || true
sudo ip link set mtu 1420 up dev wg0 2>/dev/null || true
sleep 8
timeout 12 curl --interface wg0 -s --max-time 10 https://am.i.mullvad.net/json | head -c 200; echo
sudo wg show wg0 2>/dev/null | grep -E "transfer|endpoint" | head -2


echo "=== TEST warp (wgcf) ==="
sudo ip link del wg0 2>/dev/null || true
mkdir -p /tmp/wgcf && cd /tmp/wgcf
curl -sSL -o wgcf https://github.com/ViRb3/wgcf/releases/download/v2.3.1/wgcf_2.3.1_linux_amd64 && chmod +x wgcf
rm -f wgcf-account.toml wgcf-profile.conf
./wgcf register --accept-tos >/dev/null 2>&1 || echo "wgcf register rc=$?"
./wgcf generate >/dev/null 2>&1 || echo "wgcf generate rc=$?"
ls -la wgcf-profile.conf 2>/dev/null | head -1
grep -E '^(PrivateKey|PublicKey|Endpoint|Address)' wgcf-profile.conf 2>/dev/null | sed 's/PrivateKey = .*/PrivateKey = <hidden>/'
python3 - <<'PY'
import re
p=open('/tmp/wgcf/wgcf-profile.conf').read()
def k(sec,name):
    m=re.search(r'\[%s\][^\[]*?^%s\s*=\s*(.+)$'%(sec,name),p,re.M|re.S)
    return m.group(1).strip() if m else ''
addr=k('Interface','Address').split(',')[0].strip()
conf='[Interface]\nPrivateKey = %s\n\n[Peer]\nPublicKey = %s\nEndpoint = %s\nAllowedIPs = 0.0.0.0/0\nPersistentKeepalive = 15\n'%(k('Interface','PrivateKey'),k('Peer','PublicKey'),k('Peer','Endpoint'))
open('/tmp/wgcf/warp.conf','w').write(conf)
open('/tmp/wgcf/addr.txt','w').write(addr)
print('addr',addr)
PY
sudo mkdir -p /etc/wireguard && sudo cp /tmp/wgcf/warp.conf /etc/wireguard/warp.conf
sudo ip link add wg0 type wireguard 2>&1 | head -2
sudo wg setconf wg0 /etc/wireguard/warp.conf 2>&1 | head -2
WADDR=$(cat /tmp/wgcf/addr.txt); echo "waddr=$WADDR"
sudo ip addr add ${WADDR}/32 dev wg0 2>/dev/null || true
sudo ip link set mtu 1280 up dev wg0 2>/dev/null || true
sleep 6
timeout 15 curl --interface wg0 -s --max-time 12 https://www.cloudflare.com/cdn-cgi/trace | grep -E '^(ip|warp|colo)=' || echo "warp trace failed"
sudo wg show wg0 2>/dev/null | grep -E "transfer|endpoint" | head -2
echo "=== done $(date -u) ==="
