\# Linux Networking Commands



\## Overview



This document contains the most common Linux networking commands used to troubleshoot connectivity, network interfaces, DNS resolution, routing, and listening services.



These commands were used extensively while configuring the RHEL 9 Syslog server, Azure Arc, Azure Monitor Agent, and Microsoft Sentinel integration.



\---



\# Display Network Interfaces



Display all network interfaces.



```bash

ip addr

```



Display a specific interface.



```bash

ip addr show ens192

```



\---



\# Display Routing Table



Show the current routing table.



```bash

ip route

```



\---



\# Display Network Interfaces



Show interface status.



```bash

ip link

```



\---



\# Test Network Connectivity



Ping another device.



```bash

ping 10.1.30.1

```



Ping an Internet address.



```bash

ping 8.8.8.8

```



Ping a website.



```bash

ping google.com

```



Stop pinging with:



```

Ctrl + C

```



\---



\# Display Hostname



Show hostname.



```bash

hostname

```



Detailed information.



```bash

hostnamectl

```



\---



\# DNS Lookup



Using dig.



```bash

dig microsoft.com

```



Using nslookup.



```bash

nslookup microsoft.com

```



Using host.



```bash

host microsoft.com

```



\---



\# Check Listening Ports



Show all listening TCP and UDP ports.



```bash

ss -tulpn

```



Check Syslog port.



```bash

ss -lunp | grep 514

```



Older alternative.



```bash

netstat -tulpn

```



\---



\# Packet Capture



Capture all traffic.



```bash

sudo tcpdump -i ens192

```



Capture Syslog traffic.



```bash

sudo tcpdump -ni ens192 port 514

```



Capture traffic from pfSense.



```bash

sudo tcpdump -ni ens192 host 10.1.30.1

```



Stop capture.



```

Ctrl + C

```



\---



\# NetworkManager



Show connections.



```bash

nmcli connection show

```



Show device status.



```bash

nmcli device status

```



Bring a connection down.



```bash

sudo nmcli connection down "ens192"

```



Bring a connection up.



```bash

sudo nmcli connection up "ens192"

```



\---



\# Display ARP Cache



```bash

ip neigh

```



\---



\# Display Active Connections



```bash

ss

```



\---



\# Test Internet Access



Retrieve HTTP headers.



```bash

curl -I https://www.microsoft.com

```



Download a webpage.



```bash

curl https://www.microsoft.com

```



\---



\# Validation



Confirm interface configuration.



```bash

ip addr show ens192

```



Confirm routing.



```bash

ip route

```



Confirm DNS.



```bash

nslookup microsoft.com

```



Confirm connectivity.



```bash

ping 10.1.30.1

```



Confirm Syslog port.



```bash

ss -lunp | grep 514

```



\---



\# Notes



These commands were used throughout the Enterprise Syslog and Microsoft Sentinel project to configure networking, troubleshoot connectivity, validate Syslog traffic, and confirm Azure connectivity.

