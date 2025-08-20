#!/bin/bash

# =================================================================
# Script to Start a Rogue Access Point for Network Monitoring
# Author: [wesam abdo seed altir]
# Professor: Dr. Bashir Amin
# =================================================================

# --- Configuration ---
# The interface for the internet connection (e.g., Ethernet)
INTERNET_IF="enp0s31f6"
# The Wi-Fi interface to be used as an Access Point
WIFI_IF="wlp0s20f3"
# The IP address for the Access Point gateway
AP_IP="10.10.10.1"
# The IP range for the DHCP clients
DHCP_RANGE="10.10.10.100,10.10.10.150,12h" # Allows multiple devices

echo "[*] Starting Rogue Access Point setup..."

# --- Step 1: Stop conflicting services ---
echo "[*] Stopping conflicting services: NetworkManager and systemd-resolved..."
sudo systemctl stop NetworkManager
sudo systemctl stop systemd-resolved
sudo systemctl stop hostapd
sudo systemctl stop dnsmasq

# --- Step 2: Configure Wi-Fi interface ---
echo "[*] Configuring Wi-Fi interface: $WIFI_IF"
sudo ip link set $WIFI_IF down
sudo ip addr flush dev $WIFI_IF
sudo ip addr add $AP_IP/24 dev $WIFI_IF
sudo ip link set $WIFI_IF up

# --- Step 3: Configure IP Forwarding and NAT (Firewall) ---
echo "[*] Enabling IP forwarding and setting up NAT rules..."
sudo sysctl -w net.ipv4.ip_forward=1
sudo iptables -t nat -A POSTROUTING -o $INTERNET_IF -j MASQUERADE
sudo iptables -A FORWARD -i $WIFI_IF -o $INTERNET_IF -j ACCEPT
sudo iptables -A FORWARD -i $INTERNET_IF -o $WIFI_IF -m state --state RELATED,ESTABLISHED -j ACCEPT

# --- Step 4: Start AP and DHCP services ---
echo "[*] Starting hostapd and dnsmasq services..."
sudo systemctl start dnsmasq
sudo systemctl start hostapd

echo "[+] Setup Complete. Access Point 'Brushka_Net' should be active."
echo "[+] Use 'sudo ./stop_ap.sh' to tear down the AP."

