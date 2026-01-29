#!/bin/bash

#############################################################
# REVERT UBUNTU VPN SECURITY SETUP
# Undoes all changes from vpn-security-setup.sh
# Author: Revert script
# Date: January 2026
#############################################################

echo "=========================================="
echo "  UBUNTU VPN SECURITY REVERT SCRIPT"
echo "=========================================="
echo ""
echo "This script will UNDO:"
echo "  • IPv6 disabling (restore IPv6)"
echo "  • Timezone changes"
echo "  • Firewall rules"
echo "  • Firefox privacy settings"
echo "  • System telemetry disabling"
echo ""
echo "⚠️  WARNING: This will restore your system to"
echo "   its previous configuration."
echo ""
read -p "Press Enter to continue or Ctrl+C to cancel..."
echo ""

#############################################################
# PART 1: RE-ENABLE IPv6
#############################################################

echo "=========================================="
echo "  PART 1: RE-ENABLING IPv6"
echo "=========================================="
echo ""

# Method 1: Remove from GRUB (Kernel Level)
echo "1. Re-enabling IPv6 in GRUB..."
if grep -q "ipv6.disable=1" /etc/default/grub; then
    sudo sed -i 's/ ipv6.disable=1//g' /etc/default/grub
    sudo update-grub
    echo "   ✓ IPv6 re-enabled in GRUB"
else
    echo "   ℹ️  IPv6 was not disabled in GRUB"
fi
echo ""

# Method 2: Re-enable in sysctl
echo "2. Re-enabling IPv6 in sysctl..."
sudo sysctl -w net.ipv6.conf.all.disable_ipv6=0 > /dev/null 2>&1
sudo sysctl -w net.ipv6.conf.default.disable_ipv6=0 > /dev/null 2>&1
sudo sysctl -w net.ipv6.conf.lo.disable_ipv6=0 > /dev/null 2>&1

# Remove from sysctl.conf
if grep -q "net.ipv6.conf.all.disable_ipv6" /etc/sysctl.conf; then
    sudo sed -i '/net.ipv6.conf.all.disable_ipv6/d' /etc/sysctl.conf
    sudo sed -i '/net.ipv6.conf.default.disable_ipv6/d' /etc/sysctl.conf
    sudo sed -i '/net.ipv6.conf.lo.disable_ipv6/d' /etc/sysctl.conf
    echo "   ✓ Removed IPv6 disabling from sysctl.conf"
else
    echo "   ℹ️  IPv6 was not disabled in sysctl.conf"
fi
echo ""

# Method 3: NetworkManager
echo "3. Re-enabling IPv6 in NetworkManager..."
if grep -q "method=disabled" /etc/NetworkManager/NetworkManager.conf; then
    sudo sed -i '/\[ipv6\]/d' /etc/NetworkManager/NetworkManager.conf
    sudo sed -i '/method=disabled/d' /etc/NetworkManager/NetworkManager.conf
    # Remove empty lines that might have been added
    sudo sed -i '/^$/N;/^\n$/d' /etc/NetworkManager/NetworkManager.conf
    sudo systemctl restart NetworkManager
    echo "   ✓ IPv6 re-enabled in NetworkManager"
else
    echo "   ℹ️  IPv6 was not disabled in NetworkManager"
fi
echo ""

# Method 4: Re-enable on all network connections
echo "4. Re-enabling IPv6 on network interfaces..."
for conn in $(nmcli -t -f NAME connection show); do
    nmcli connection modify "$conn" ipv6.method "auto" 2>/dev/null
done
echo "   ✓ IPv6 re-enabled on all network interfaces"
echo ""

#############################################################
# PART 2: SYSTEM CONFIGURATION REVERT
#############################################################

echo "=========================================="
echo "  PART 2: SYSTEM CONFIGURATION REVERT"
echo "=========================================="
echo ""

# Restore timezone (you may want to change this to your actual timezone)
echo "5. Restoring timezone..."
echo ""
echo "   Current timezone: $(timedatectl | grep "Time zone" | awk '{print $3}')"
echo ""
echo "   Common timezones:"
echo "   - Auto (based on location)"
echo "   - Africa/Lagos (WAT - West Africa Time)"
echo "   - Europe/London (GMT/BST)"
echo "   - America/New_York (EST/EDT)"
echo ""
read -p "   Enter your timezone (or press Enter to keep current): " USER_TIMEZONE

if [ -n "$USER_TIMEZONE" ]; then
    sudo timedatectl set-timezone "$USER_TIMEZONE" 2>/dev/null
    if [ $? -eq 0 ]; then
        echo "   ✓ Timezone set to: $USER_TIMEZONE"
    else
        echo "   ⚠️  Invalid timezone. Keeping current setting."
    fi
else
    echo "   ℹ️  Keeping current timezone"
fi
echo ""

# Firewall configuration
echo "6. Firewall configuration..."
echo ""
echo "   What would you like to do with the firewall?"
echo "   1) Disable firewall completely"
echo "   2) Keep firewall enabled (recommended)"
echo ""
read -p "   Enter choice (1 or 2): " FIREWALL_CHOICE

if [ "$FIREWALL_CHOICE" = "1" ]; then
    sudo ufw disable > /dev/null 2>&1
    echo "   ✓ Firewall disabled"
else
    echo "   ℹ️  Firewall kept enabled (recommended for security)"
fi
echo ""

# Re-enable system telemetry
echo "7. Re-enabling system telemetry..."
sudo systemctl unmask apport.service 2>/dev/null
sudo systemctl enable apport.service 2>/dev/null
sudo systemctl start apport.service 2>/dev/null
echo "   ✓ System telemetry re-enabled"
echo ""

#############################################################
# PART 3: FIREFOX PRIVACY CONFIGURATION REVERT
#############################################################

echo "=========================================="
echo "  PART 3: FIREFOX SETTINGS REVERT"
echo "=========================================="
echo ""

# Find Firefox profile directory
FIREFOX_PROFILE=""
if [ -d "$HOME/.mozilla/firefox" ]; then
    FIREFOX_PROFILE=$(find "$HOME/.mozilla/firefox" -maxdepth 1 -type d -name "*.default*" | head -1)
fi

if [ -n "$FIREFOX_PROFILE" ] && [ -f "$FIREFOX_PROFILE/user.js" ]; then
    echo "8. Removing Firefox privacy settings..."
    
    # Backup the user.js file
    mv "$FIREFOX_PROFILE/user.js" "$FIREFOX_PROFILE/user.js.backup.$(date +%Y%m%d_%H%M%S)"
    
    echo "   ✓ Firefox user.js removed (backup created)"
    echo "   Location: $FIREFOX_PROFILE/"
    echo ""
    echo "   ℹ️  Note: Firefox will use default settings on next restart"
    echo "   Some settings may persist in prefs.js - you can reset Firefox"
    echo "   completely via: Help → More Troubleshooting Information → Refresh Firefox"
else
    echo "   ℹ️  No custom Firefox user.js found to remove"
fi
echo ""

#############################################################
# PART 4: PROTONVPN CONFIGURATION NOTES
#############################################################

echo "=========================================="
echo "  PART 4: PROTONVPN NOTES"
echo "=========================================="
echo ""
echo "ProtonVPN GUI settings (manual revert needed):"
echo ""
echo "  1. Open ProtonVPN app"
echo "  2. Go to Settings (gear icon)"
echo "  3. Adjust these as needed:"
echo "     • Auto-connect: Turn OFF (if desired)"
echo "     • Kill Switch: Turn OFF (if desired)"
echo "     • Start on Boot: Turn OFF (if desired)"
echo "  4. Disconnect from VPN if connected"
echo ""
echo "  Optional: Uninstall ProtonVPN"
echo "     sudo apt remove protonvpn* -y"
echo ""
read -p "Press Enter to continue..."
echo ""

#############################################################
# PART 5: FIREFOX EXTENSIONS NOTES
#############################################################

echo "=========================================="
echo "  PART 5: FIREFOX EXTENSIONS"
echo "=========================================="
echo ""
echo "To remove privacy extensions (manual):"
echo ""
echo "  1. Open Firefox"
echo "  2. Click menu (≡) → Add-ons and themes"
echo "  3. Remove these if installed:"
echo "     • uBlock Origin"
echo "     • Privacy Badger"
echo "     • Canvas Blocker"
echo "     • Cookie AutoDelete"
echo "  4. Click 'Remove' for each extension"
echo ""
read -p "Press Enter to continue..."
echo ""

#############################################################
# PART 6: VERIFICATION
#############################################################

echo "=========================================="
echo "  PART 6: VERIFICATION"
echo "=========================================="
echo ""

echo "Current system status:"
echo ""

# Check IPv6
echo "IPv6 Status:"
IPV6_COUNT=$(ip a | grep -c "inet6")
if [ "$IPV6_COUNT" -gt 1 ]; then
    echo "   ✓ IPv6 is enabled"
else
    echo "   ⚠️  IPv6 still disabled (reboot required)"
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
    echo "   ℹ️  Firewall is inactive"
fi
echo ""

# Check public IP
echo "Current Public IP:"
PUBLIC_IP=$(curl -s --max-time 5 ifconfig.me 2>/dev/null)
if [ -n "$PUBLIC_IP" ]; then
    echo "   $PUBLIC_IP"
else
    echo "   ⚠️  Could not fetch IP (check internet connection)"
fi
echo ""

#############################################################
# PART 7: FINAL INSTRUCTIONS
#############################################################

echo "=========================================="
echo "  REVERT COMPLETE!"
echo "=========================================="
echo ""
echo "⚠️  REBOOT REQUIRED for all changes to take effect"
echo ""
echo "After reboot, your system should be restored to:"
echo "  ✓ IPv6 enabled"
echo "  ✓ Original timezone (if changed)"
echo "  ✓ System telemetry enabled"
echo "  ✓ Firefox using default settings"
echo ""
echo "Still need to do manually:"
echo "  • ProtonVPN GUI settings (see above)"
echo "  • Firefox extensions removal (see above)"
echo ""
echo "To verify after reboot:"
echo "  • Check IPv6: ip a | grep inet6"
echo "  • Check IP: curl ifconfig.me"
echo "  • IPv6 test: curl -6 ifconfig.me"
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
# END OF REVERT SCRIPT
#############################################################
