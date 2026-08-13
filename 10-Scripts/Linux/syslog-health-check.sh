#!/bin/bash

# ============================================================
# Syslog Health Check
# ============================================================
#
# Purpose:
# Performs basic health checks for an rsyslog server.
#
# Checks:
# - rsyslog service status
# - listening Syslog ports
# - recent rsyslog messages
# - firewall configuration
# - network configuration
# - connectivity
#
# Designed for defensive administration and troubleshooting.
# ============================================================

echo "========================================"
echo " Syslog Server Health Check"
echo "========================================"
echo

# ------------------------------------------------------------
# System Information
# ------------------------------------------------------------

echo "---- System Information ----"

echo "Hostname:"
hostname

echo
echo "Kernel:"
uname -r

echo
echo "Uptime:"
uptime

echo

# ------------------------------------------------------------
# rsyslog Service
# ------------------------------------------------------------

echo "---- rsyslog Service Status ----"

if systemctl is-active --quiet rsyslog; then
    echo "rsyslog is RUNNING"
else
    echo "WARNING: rsyslog is NOT running"
fi

echo

systemctl status rsyslog --no-pager -l 2>/dev/null | head -20

echo

# ------------------------------------------------------------
# Syslog Listening Ports
# ------------------------------------------------------------

echo "---- Syslog Listening Ports ----"

SYSLOG_PORTS=$(ss -tulnp 2>/dev/null | grep ':514')

if [ -n "$SYSLOG_PORTS" ]; then

    echo "$SYSLOG_PORTS"

else

    echo "WARNING: No listener detected on port 514"

fi

echo

# ------------------------------------------------------------
# UDP 514
# ------------------------------------------------------------

echo "---- UDP 514 Check ----"

if ss -lun 2>/dev/null | grep -q ':514'; then

    echo "UDP port 514 is listening"

else

    echo "UDP port 514 is NOT listening"

fi

echo

# ------------------------------------------------------------
# TCP 514
# ------------------------------------------------------------

echo "---- TCP 514 Check ----"

if ss -ltn 2>/dev/null | grep -q ':514'; then

    echo "TCP port 514 is listening"

else

    echo "TCP port 514 is NOT listening"

fi

echo

# ------------------------------------------------------------
# Network Interfaces
# ------------------------------------------------------------

echo "---- Network Interfaces ----"

ip -brief addr

echo

# ------------------------------------------------------------
# Routing
# ------------------------------------------------------------

echo "---- Routing Table ----"

ip route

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
# firewalld
# ------------------------------------------------------------

echo "---- Firewall Status ----"

if command -v firewall-cmd >/dev/null 2>&1; then

    if systemctl is-active --quiet firewalld; then

        echo "firewalld is RUNNING"

        echo
        echo "Active zones:"
        firewall-cmd --get-active-zones

        echo
        echo "Configured services and ports:"
        firewall-cmd --list-all

    else

        echo "firewalld is installed but not running"

    fi

else

    echo "firewall-cmd is not installed"

fi

echo

# ------------------------------------------------------------
# Recent rsyslog Service Logs
# ------------------------------------------------------------

echo "---- Recent rsyslog Service Logs ----"

journalctl \
    -u rsyslog \
    --since "1 hour ago" \
    --no-pager \
    -n 30 2>/dev/null

echo

# ------------------------------------------------------------
# Common Log Files
# ------------------------------------------------------------

echo "---- Common Log Files ----"

for LOGFILE in \
    /var/log/messages \
    /var/log/syslog \
    /var/log/remote.log \
    /var/log/pfsense.log

do

    if [ -f "$LOGFILE" ]; then

        echo "$LOGFILE exists"

        SIZE=$(du -h "$LOGFILE" 2>/dev/null | awk '{print $1}')

        echo "Size: $SIZE"

    fi

done

echo

# ------------------------------------------------------------
# Recent pfSense Logs
# ------------------------------------------------------------

echo "---- Recent pfSense Logs ----"

if [ -f /var/log/pfsense.log ]; then

    tail -20 /var/log/pfsense.log

elif [ -f /var/log/remote.log ]; then

    echo "pfsense.log not found."
    echo "Showing recent remote.log entries instead:"

    tail -20 /var/log/remote.log

else

    echo "No configured remote Syslog file found."

fi

echo

# ------------------------------------------------------------
# Gateway Connectivity
# ------------------------------------------------------------

echo "---- Gateway Connectivity ----"

GATEWAY=$(ip route | awk '/default/ {print $3; exit}')

if [ -n "$GATEWAY" ]; then

    echo "Default gateway: $GATEWAY"

    if ping -c 2 -W 2 "$GATEWAY" >/dev/null 2>&1; then

        echo "Gateway reachable: YES"

    else

        echo "Gateway reachable: NO"

    fi

else

    echo "No default gateway detected"

fi

echo

# ------------------------------------------------------------
# Internet Connectivity
# ------------------------------------------------------------

echo "---- Internet Connectivity ----"

if ping -c 2 -W 2 8.8.8.8 >/dev/null 2>&1; then

    echo "Internet IP connectivity: OK"

else

    echo "Internet IP connectivity test failed"

fi

echo

# ------------------------------------------------------------
# DNS Resolution
# ------------------------------------------------------------

echo "---- DNS Resolution ----"

if getent hosts microsoft.com >/dev/null 2>&1; then

    echo "DNS resolution: OK"
    getent hosts microsoft.com | head -3

else

    echo "DNS resolution FAILED"

fi

echo

# ------------------------------------------------------------
# Health Summary
# ------------------------------------------------------------

echo "---- Health Summary ----"

ISSUES=0

if ! systemctl is-active --quiet rsyslog; then

    echo "- rsyslog service is not running"
    ((ISSUES++))

fi

if ! ss -lun 2>/dev/null | grep -q ':514'; then

    echo "- UDP 514 is not listening"
    ((ISSUES++))

fi

if [ -n "$GATEWAY" ] && ! ping -c 1 -W 2 "$GATEWAY" >/dev/null 2>&1; then

    echo "- Default gateway is unreachable"
    ((ISSUES++))

fi

if [ "$ISSUES" -eq 0 ]; then

    echo "No obvious Syslog server health issues detected."

else

    echo
    echo "$ISSUES potential issue(s) identified."

fi

echo
echo "Syslog health check completed."