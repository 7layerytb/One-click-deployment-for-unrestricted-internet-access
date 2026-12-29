#!/bin/bash
sed -i 's/^#\?DNSStubListener=yes/DNSStubListener=no/'  /etc/systemd/resolved.conf
sed -i 's/^#\?LLMNR=yes/LLMNR=no/'  /etc/systemd/resolved.conf
sudo systemctl restart systemd-resolved
echo -e  "\n++++++dns++++++\n"


echo -n "net.core.rmem_max = 26214400 
net.core.wmem_max = 26214400 
net.core.rmem_default = 8388608 
net.core.wmem_default = 8388608 
net.ipv4.udp_mem = 26214400 52428800 104857600 
net.core.optmem_max = 2097152   
net.core.default_qdisc = fq_codel
net.core.somaxconn = 65535
net.ipv4.tcp_moderate_rcvbuf = 1
net.ipv4.tcp_window_scaling = 1
net.ipv4.tcp_congestion_control = bbr">/etc/sysctl.d/proxynet.conf &&  sysctl  -p  /etc/sysctl.d/proxynet.conf 

echo -n "net.ipv4.ip_forward = 1
net.ipv4.tcp_syncookies = 1
net.ipv6.conf.all.forwarding = 1">/etc/sysctl.d/forward46.conf &&  sysctl  -p  /etc/sysctl.d/forward46.conf
echo -e  "\n++++++core++++++\n"


sudo apt remove -y docker.io docker-doc docker-compose podman-docker containerd runc
sudo apt update
sudo apt install -y ca-certificates curl
sudo install -m 0755 -d /etc/apt/keyrings
sudo curl -fsSL https://download.docker.com/linux/debian/gpg -o /etc/apt/keyrings/docker.asc
sudo chmod a+r /etc/apt/keyrings/docker.asc


sudo tee /etc/apt/sources.list.d/docker.sources <<EOF
Types: deb
URIs: https://download.docker.com/linux/debian
Suites: $(. /etc/os-release && echo "$VERSION_CODENAME")
Components: stable
Architectures: $(dpkg --print-architecture)
Signed-By: /etc/apt/keyrings/docker.asc
EOF

sudo apt update
sudo apt install -y  docker-ce docker-ce-cli containerd.io docker-buildx-plugin docker-compose-plugin  && systemctl start docker
mkdir -p /data && mkdir -p /data/db && mkdir -p /data/cert
docker load -i ./sui.tar
docker rm -f mysui
docker run -itd \
            -p 2095:2095 -p 2096:2096 -p 32201:32201/tcp -p 32301:32301/udp -p 32401:32401/tcp -p 32501:32501/udp \
            -v /data/db/:/app/db/ \
            -v /data/cert/:/root/cert/ \
            --name mysui  --cap-add=NET_ADMIN  --restart=unless-stopped sui:v2
cp my.db /data/db/s-ui.db
echo -e  "\n++++++docker++++++\n"
echo "请按照以下地址访问"
myip=$(wget -qO- https://api.ipify.org; echo)
echo "url:   http://$myip:2095/app"
echo "username:    admin"
echo "password:    admin"
