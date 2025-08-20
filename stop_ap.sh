#!/bin/bash

# =================================================================
# Script to Stop the Rogue Access Point and Clean Up
# =================================================================

echo "[*] Stopping AP and DHCP services..."
sudo systemctl stop hostapd
sudo systemctl stop dnsmasq

echo "[*] Flushing firewall rules and disabling IP forwarding..."
sudo iptables -F
sudo iptables -t nat -F
sudo sysctl -w net.ipv4.ip_forward=0

echo "[*] Restarting system services to restore normal operation..."
sudo systemctl start NetworkManager
sudo systemctl start systemd-resolved

echo "[+] Cleanup complete. System should be back to normal."

