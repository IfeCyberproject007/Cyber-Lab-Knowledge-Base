#!/bin/bash

# ============================================================
# Linux Network Diagnostics
# ============================================================
#
# Purpose:
# Collects common Linux networking information and performs
# basic connectivity checks.
#
# Checks:
# - Network interfaces
# - IP addresses
# - Routing
# - Default gateway
# - DNS configuration
# - NetworkManager
# - Listening ports
# - Active connections
# - ARP/neighbour table
# - Gateway connectivity
# - Internet connectivity
# - DNS resolution
#
# Intended for defensive administration and troubleshooting.
# ============================================================

echo "========================================"
echo " Linux Network Diagnostics"
echo "========================================"
echo

# ------------------------------------------------------------
# System Information
# ------------------------------------------------------------

echo "---- System Information ----"

echo "Hostname:"
hostname

echo
echo "Current User:"
whoami

echo
echo "Date:"
date

echo
echo "Uptime:"
uptime

echo

# ------------------------------------------------------------
# Network Interfaces
# ------------------------------------------------------------

echo "---- Network Interfaces ----"

ip -brief link

echo

# ------------------------------------------------------------
# IP Addresses
# ------------------------------------------------------------

echo "---- IP Addresses ----"

ip -brief addr

echo

# ------------------------------------------------------------
# Detailed IPv4 Information
# ------------------------------------------------------------

echo "---- IPv4 Configuration ----"

ip -4 addr show

echo

# ------------------------------------------------------------
# Routing Table
# ------------------------------------------------------------

echo "---- Routing Table ----"

ip route

echo

# ------------------------------------------------------------
# Default Gateway
# ------------------------------------------------------------

echo "---- Default Gateway ----"

GATEWAY=$(ip route | awk '/default/ {print $3; exit}')

if [ -n "$GATEWAY" ]; then

    echo "Default gateway: $GATEWAY"

else

    echo "WARNING: No default gateway detected"

fi

echo

# ------------------------------------------------------------
# DNS Configuration
# ------------------------------------------------------------

echo "---- DNS Configuration ----"

if [ -f /etc/resolv.conf ]; then

    cat /etc/resolv.conf

else

    echo "/etc/resolv.conf not found"

fi

echo

# ------------------------------------------------------------
# NetworkManager
# ------------------------------------------------------------

echo "---- NetworkManager Status ----"

if command -v nmcli >/dev/null 2>&1; then

    nmcli device status

    echo
    echo "NetworkManager connections:"

    nmcli connection show

else

    echo "nmcli is not available on this system"

fi

echo

# ------------------------------------------------------------
# Listening TCP/UDP Ports
# ------------------------------------------------------------

echo "---- Listening Ports ----"

ss -tulpn 2>/dev/null

echo

# ------------------------------------------------------------
# Established TCP Connections
# ------------------------------------------------------------

echo "---- Established TCP Connections ----"

ss -tn state established 2>/dev/null

echo

# ------------------------------------------------------------
# Neighbour / ARP Table
# ------------------------------------------------------------

echo "---- Neighbour Table ----"

ip neigh

echo

# ------------------------------------------------------------
# Gateway Connectivity
# ------------------------------------------------------------

echo "---- Gateway Connectivity ----"

if [ -n "$GATEWAY" ]; then

    if ping -c 2 -W 2 "$GATEWAY" >/dev/null 2>&1; then

        echo "Gateway reachable: YES"

    else

        echo "Gateway reachable: NO"

    fi

else

    echo "Gateway test skipped because no gateway was detected"

fi

echo

# ------------------------------------------------------------
# Internet Connectivity
# ------------------------------------------------------------

echo "---- Internet IP Connectivity ----"

if ping -c 2 -W 2 8.8.8.8 >/dev/null 2>&1; then

    INTERNET_OK=true
    echo "Internet IP connectivity: OK"

else

    INTERNET_OK=false
    echo "Internet IP connectivity: FAILED"

fi

echo

# ------------------------------------------------------------
# DNS Resolution
# ------------------------------------------------------------

echo "---- DNS Resolution ----"

if getent hosts microsoft.com >/dev/null 2>&1; then

    DNS_OK=true
    echo "DNS resolution: OK"

    getent hosts microsoft.com | head -3

else

    DNS_OK=false
    echo "DNS resolution: FAILED"

fi

echo

# ------------------------------------------------------------
# HTTPS Connectivity
# ------------------------------------------------------------

echo "---- HTTPS Connectivity ----"

if command -v curl >/dev/null 2>&1; then

    HTTP_CODE=$(curl \
        -s \
        -o /dev/null \
        -w "%{http_code}" \
        --connect-timeout 5 \
        https://www.microsoft.com)

    echo "HTTP response code: $HTTP_CODE"

else

    echo "curl is not installed"

fi

echo

# ------------------------------------------------------------
# Syslog Port Check
# ------------------------------------------------------------

echo "---- Syslog Port 514 ----"

if ss -tuln 2>/dev/null | grep -q ':514'; then

    echo "A service is listening on port 514"

else

    echo "No listener detected on port 514"

fi

echo

# ------------------------------------------------------------
# firewalld
# ------------------------------------------------------------

echo "---- Firewall Status ----"

if command -v firewall-cmd >/dev/null 2>&1; then

    if systemctl is-active --quiet firewalld; then

        echo "firewalld is running"

        echo
        firewall-cmd --get-active-zones

    else

        echo "firewalld is installed but not running"

    fi

else

    echo "firewall-cmd is not installed"

fi

echo

# ------------------------------------------------------------
# Network Health Summary
# ------------------------------------------------------------

echo "---- Network Health Summary ----"

ISSUES=0

if [ -z "$GATEWAY" ]; then

    echo "- No default gateway detected"
    ((ISSUES++))

fi

if [ "$INTERNET_OK" = false ]; then

    echo "- Internet IP connectivity test failed"
    ((ISSUES++))

fi

if [ "$DNS_OK" = false ]; then

    echo "- DNS resolution test failed"
    ((ISSUES++))

fi

if [ "$ISSUES" -eq 0 ]; then

    echo "No obvious network connectivity issues detected."

else

    echo
    echo "$ISSUES potential network issue(s) identified."

fi

echo
echo "Linux network diagnostic check completed."