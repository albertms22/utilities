#!/bin/bash

echo "=========================================="
echo "  KILLING IPv6 PERMANENTLY - ALL METHODS"
echo "=========================================="
echo ""

# Method 1: GRUB (Kernel Level)
echo "1. Disabling IPv6 in GRUB..."
sudo sed -i 's/GRUB_CMDLINE_LINUX_DEFAULT="quiet splash"/GRUB_CMDLINE_LINUX_DEFAULT="quiet splash ipv6.disable=1"/' /etc/default/grub
sudo update-grub
echo "✓ GRUB updated"
echo ""

# Method 2: sysctl (System Level)
echo "2. Disabling IPv6 in sysctl..."
sudo sysctl -w net.ipv6.conf.all.disable_ipv6=1
sudo sysctl -w net.ipv6.conf.default.disable_ipv6=1
sudo sysctl -w net.ipv6.conf.lo.disable_ipv6=1

# Make permanent in sysctl.conf
if ! grep -q "net.ipv6.conf.all.disable_ipv6" /etc/sysctl.conf; then
    echo "net.ipv6.conf.all.disable_ipv6 = 1" | sudo tee -a /etc/sysctl.conf
    echo "net.ipv6.conf.default.disable_ipv6 = 1" | sudo tee -a /etc/sysctl.conf
    echo "net.ipv6.conf.lo.disable_ipv6 = 1" | sudo tee -a /etc/sysctl.conf
fi
echo "✓ sysctl configured"
echo ""

# Method 3: NetworkManager
echo "3. Disabling IPv6 in NetworkManager..."
if ! grep -q "\[ipv6\]" /etc/NetworkManager/NetworkManager.conf; then
    echo "" | sudo tee -a /etc/NetworkManager/NetworkManager.conf
    echo "[ipv6]" | sudo tee -a /etc/NetworkManager/NetworkManager.conf
    echo "method=ignore" | sudo tee -a /etc/NetworkManager/NetworkManager.conf
fi
sudo systemctl restart NetworkManager
echo "✓ NetworkManager configured"
echo ""

echo "=========================================="
echo "✅ IPv6 DISABLED AT ALL LEVELS!"
echo "=========================================="
echo ""
echo "REBOOT NOW:"
echo "  sudo reboot"
echo ""
echo "AFTER REBOOT, TEST:"
echo "  ip a | grep inet6"
echo "  curl ifconfig.me"
echo ""
echo "=========================================="
