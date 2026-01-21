#!/bin/bash

#############################################################
# COMPLETE UBUNTU VPN SECURITY SETUP
# For ProtonVPN GUI + Maximum Privacy Protection
# Author: Your setup guide
# Date: January 2025
#############################################################

echo "=========================================="
echo "  UBUNTU VPN SECURITY COMPLETE SETUP"
echo "=========================================="
echo ""
echo "This script will:"
echo "  ✓ Kill IPv6 permanently (all methods)"
echo "  ✓ Set US timezone"
echo "  ✓ Configure Firefox privacy settings"
echo "  ✓ Enable firewall"
echo "  ✓ Install privacy extensions"
echo "  ✓ Harden system security"
echo ""
read -p "Press Enter to continue..."
echo ""

#############################################################
# PART 1: KILL IPv6 PERMANENTLY
#############################################################

echo "=========================================="
echo "  PART 1: DISABLING IPv6 (ALL METHODS)"
echo "=========================================="
echo ""

# Method 1: GRUB (Kernel Level - Most Effective)
echo "1. Disabling IPv6 at kernel level (GRUB)..."
if grep -q "ipv6.disable=1" /etc/default/grub; then
    echo "   Already configured in GRUB"
else
    sudo sed -i 's/GRUB_CMDLINE_LINUX_DEFAULT="[^"]*/& ipv6.disable=1/' /etc/default/grub
    sudo update-grub
    echo "   ✓ GRUB updated"
fi
echo ""

# Method 2: sysctl (System Level)
echo "2. Disabling IPv6 in sysctl..."
sudo sysctl -w net.ipv6.conf.all.disable_ipv6=1 > /dev/null 2>&1
sudo sysctl -w net.ipv6.conf.default.disable_ipv6=1 > /dev/null 2>&1
sudo sysctl -w net.ipv6.conf.lo.disable_ipv6=1 > /dev/null 2>&1

# Make permanent in sysctl.conf
if ! grep -q "net.ipv6.conf.all.disable_ipv6" /etc/sysctl.conf; then
    echo "net.ipv6.conf.all.disable_ipv6 = 1" | sudo tee -a /etc/sysctl.conf > /dev/null
    echo "net.ipv6.conf.default.disable_ipv6 = 1" | sudo tee -a /etc/sysctl.conf > /dev/null
    echo "net.ipv6.conf.lo.disable_ipv6 = 1" | sudo tee -a /etc/sysctl.conf > /dev/null
    echo "   ✓ sysctl.conf configured"
else
    echo "   Already configured in sysctl.conf"
fi
echo ""

# Method 3: NetworkManager
echo "3. Disabling IPv6 in NetworkManager..."
if ! grep -q "method=disabled" /etc/NetworkManager/NetworkManager.conf; then
    echo "" | sudo tee -a /etc/NetworkManager/NetworkManager.conf > /dev/null
    echo "[ipv6]" | sudo tee -a /etc/NetworkManager/NetworkManager.conf > /dev/null
    echo "method=disabled" | sudo tee -a /etc/NetworkManager/NetworkManager.conf > /dev/null
    sudo systemctl restart NetworkManager
    echo "   ✓ NetworkManager configured"
else
    echo "   Already configured in NetworkManager"
fi
echo ""

# Method 4: Disable on all network connections
echo "4. Disabling IPv6 on network interfaces..."
for conn in $(nmcli -t -f NAME connection show); do
    nmcli connection modify "$conn" ipv6.method "disabled" 2>/dev/null
done
echo "   ✓ All network interfaces configured"
echo ""

#############################################################
# PART 2: SYSTEM CONFIGURATION
#############################################################

echo "=========================================="
echo "  PART 2: SYSTEM CONFIGURATION"
echo "=========================================="
echo ""

# Set US Timezone
echo "5. Setting timezone to US (America/New_York)..."
sudo timedatectl set-timezone America/New_York
echo "   ✓ Timezone set to: $(timedatectl | grep "Time zone" | awk '{print $3}')"
echo ""

# Enable Firewall
echo "6. Enabling firewall (UFW)..."
sudo ufw --force enable > /dev/null 2>&1
sudo ufw default deny incoming > /dev/null 2>&1
sudo ufw default allow outgoing > /dev/null 2>&1
echo "   ✓ Firewall enabled"
echo ""

# Disable system telemetry
echo "7. Disabling system telemetry..."
sudo systemctl stop apport.service 2>/dev/null
sudo systemctl disable apport.service 2>/dev/null
sudo systemctl mask apport.service 2>/dev/null
echo "   ✓ Telemetry disabled"
echo ""

#############################################################
# PART 3: FIREFOX PRIVACY CONFIGURATION
#############################################################

echo "=========================================="
echo "  PART 3: FIREFOX PRIVACY SETTINGS"
echo "=========================================="
echo ""

# Find Firefox profile directory
FIREFOX_PROFILE=""
if [ -d "$HOME/.mozilla/firefox" ]; then
    FIREFOX_PROFILE=$(find "$HOME/.mozilla/firefox" -maxdepth 1 -type d -name "*.default*" | head -1)
fi

if [ -n "$FIREFOX_PROFILE" ]; then
    echo "8. Configuring Firefox privacy settings..."
    
    # Create user.js with privacy settings
    cat > "$FIREFOX_PROFILE/user.js" << 'EOF'
// WebRTC IP Leak Prevention
user_pref("media.peerconnection.enabled", false);

// Disable Geolocation
user_pref("geo.enabled", false);
user_pref("geo.wifi.uri", "");

// Enable Fingerprinting Protection
user_pref("privacy.resistFingerprinting", true);
user_pref("privacy.firstparty.isolate", true);

// Disable WebGL (fingerprinting)
user_pref("webgl.disabled", true);

// DNS over HTTPS
user_pref("network.trr.mode", 3);
user_pref("network.trr.uri", "https://dns.quad9.net/dns-query");

// Disable telemetry
user_pref("toolkit.telemetry.enabled", false);
user_pref("datareporting.healthreport.uploadEnabled", false);
user_pref("datareporting.policy.dataSubmissionEnabled", false);

// Disable battery API
user_pref("dom.battery.enabled", false);

// Disable clipboard events
user_pref("dom.event.clipboardevents.enabled", false);

// Enable tracking protection
user_pref("privacy.trackingprotection.enabled", true);
user_pref("privacy.trackingprotection.fingerprinting.enabled", true);
user_pref("privacy.trackingprotection.cryptomining.enabled", true);

// Disable prefetching
user_pref("network.prefetch-next", false);
user_pref("network.dns.disablePrefetch", true);
user_pref("network.predictor.enabled", false);

// Strict referer policy
user_pref("network.http.referer.XOriginPolicy", 2);
user_pref("network.http.referer.XOriginTrimmingPolicy", 2);
EOF

    echo "   ✓ Firefox user.js created with privacy settings"
    echo "   Location: $FIREFOX_PROFILE/user.js"
else
    echo "   ⚠ Firefox profile not found. Settings will apply on first Firefox run."
fi
echo ""

#############################################################
# PART 4: EXTENSION INSTALLATION GUIDE
#############################################################

echo "=========================================="
echo "  PART 4: FIREFOX EXTENSIONS (MANUAL)"
echo "=========================================="
echo ""
echo "Install these extensions in Firefox:"
echo ""
echo "  1. uBlock Origin"
echo "     https://addons.mozilla.org/firefox/addon/ublock-origin/"
echo ""
echo "  2. Privacy Badger"
echo "     https://addons.mozilla.org/firefox/addon/privacy-badger17/"
echo ""
echo "  3. Canvas Blocker"
echo "     https://addons.mozilla.org/firefox/addon/canvasblocker/"
echo ""
echo "  4. Cookie AutoDelete (Optional)"
echo "     https://addons.mozilla.org/firefox/addon/cookie-autodelete/"
echo ""
read -p "Press Enter when extensions are installed (or to skip)..."
echo ""

#############################################################
# PART 5: PROTONVPN GUI CONFIGURATION
#############################################################

echo "=========================================="
echo "  PART 5: PROTONVPN GUI SETUP"
echo "=========================================="
echo ""

# Check if ProtonVPN GUI is installed
if command -v protonvpn-app &> /dev/null || command -v protonvpn &> /dev/null; then
    echo "✓ ProtonVPN GUI detected"
    echo ""
    echo "IMPORTANT: Configure ProtonVPN GUI manually:"
    echo ""
    echo "  1. Open ProtonVPN app"
    echo "  2. Login with your credentials"
    echo "  3. Go to Settings (gear icon)"
    echo "  4. Enable these options:"
    echo "     ✓ Auto-connect: ON (choose US server)"
    echo "     ✓ Kill Switch: ON (CRITICAL!)"
    echo "     ✓ Start on Boot: ON"
    echo "     ✓ Use custom DNS: ON (if available)"
    echo "  5. Connect to a US server"
    echo ""
else
    echo "⚠ ProtonVPN GUI not detected"
    echo ""
    echo "Install ProtonVPN GUI:"
    echo "  1. Download from: https://protonvpn.com/download"
    echo "  2. Install the .deb package"
    echo "  3. Run this script again after installation"
    echo ""
fi

read -p "Press Enter after configuring ProtonVPN GUI..."
echo ""

#############################################################
# PART 6: VERIFICATION
#############################################################

echo "=========================================="
echo "  PART 6: VERIFICATION & TESTING"
echo "=========================================="
echo ""

echo "Current system status:"
echo ""

# Check IPv6
echo "IPv6 Status:"
IPV6_COUNT=$(ip a | grep -c "inet6" | grep -v "::1")
if [ "$IPV6_COUNT" -le 1 ]; then
    echo "   ✓ IPv6 disabled (only loopback present)"
else
    echo "   ⚠ IPv6 still showing (reboot required)"
fi
echo ""

# Check timezone
echo "Timezone:"
echo "   $(timedatectl | grep "Time zone" | awk '{print $3, $4, $5}')"
echo ""

# Check firewall
echo "Firewall Status:"
if sudo ufw status | grep -q "active"; then
    echo "   ✓ Firewall is active"
else
    echo "   ⚠ Firewall not active"
fi
echo ""

# Check public IP (if VPN connected)
echo "Current Public IP:"
PUBLIC_IP=$(curl -s --max-time 5 ifconfig.me 2>/dev/null)
if [ -n "$PUBLIC_IP" ]; then
    echo "   $PUBLIC_IP"
    echo ""
    echo "   Verify this is a US IP address!"
else
    echo "   ⚠ Could not fetch IP (check internet connection)"
fi
echo ""

#############################################################
# PART 7: FINAL INSTRUCTIONS
#############################################################

echo "=========================================="
echo "  SETUP COMPLETE!"
echo "=========================================="
echo ""
echo "⚠️  REBOOT REQUIRED for all changes to take effect"
echo ""
echo "After reboot, verify setup:"
echo ""
echo "  1. Check VPN auto-connected in ProtonVPN GUI"
echo "  2. Test IP: curl ifconfig.me"
echo "  3. Should show US IPv4 address ONLY (no IPv6)"
echo "  4. Test leaks: https://browserleaks.com/webrtc"
echo "  5. DNS test: https://dnsleaktest.com"
echo ""
echo "=========================================="
echo "  DAILY USAGE GUIDE"
echo "=========================================="
echo ""
echo "For TikTok / Dating Sites / Account-based:"
echo "  → Press Ctrl+Shift+P (Firefox private window)"
echo "  → Use site in private window"
echo "  → Close window when done"
echo ""
echo "For Streaming / News / Regular Browsing:"
echo "  → Use regular Firefox normally"
echo "  → VPN protects everything automatically"
echo ""
echo "Quick Commands:"
echo "  • Check IP: curl ifconfig.me"
echo "  • Check IPv6: ip a | grep inet6"
echo "  • Check VPN: Look at ProtonVPN GUI status"
echo ""
echo "=========================================="
echo ""
read -p "Reboot now? (y/n): " REBOOT_CHOICE

if [[ "$REBOOT_CHOICE" =~ ^[Yy]$ ]]; then
    echo ""
    echo "Rebooting in 5 seconds..."
    sleep 5
    sudo reboot
else
    echo ""
    echo "Remember to reboot manually: sudo reboot"
    echo ""
fi

#############################################################
# END OF SCRIPT
#############################################################
