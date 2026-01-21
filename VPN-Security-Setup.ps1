#############################################################
# WINDOWS 10 VPN SECURITY COMPLETE SETUP
# For ProtonVPN + Maximum Privacy Protection
# Run as Administrator
#############################################################

# Check if running as Administrator
if (-NOT ([Security.Principal.WindowsPrincipal][Security.Principal.WindowsIdentity]::GetCurrent()).IsInRole([Security.Principal.WindowsBuiltInRole] "Administrator")) {
    Write-Host "ERROR: Please run as Administrator!" -ForegroundColor Red
    Write-Host "Right-click script and select 'Run as Administrator'" -ForegroundColor Yellow
    Pause
    Exit
}

Write-Host "=========================================="
Write-Host "  WINDOWS 10 VPN SECURITY SETUP"
Write-Host "=========================================="
Write-Host ""

#############################################################
# PART 1: DISABLE IPv6
#############################################################

Write-Host "PART 1: Disabling IPv6..." -ForegroundColor Cyan
Write-Host ""

# Disable IPv6 on all network adapters
Write-Host "Disabling IPv6 on network adapters..."
Get-NetAdapterBinding -ComponentID ms_tcpip6 | ForEach-Object {
    Disable-NetAdapterBinding -Name $_.Name -ComponentID ms_tcpip6 -Confirm:$false
}
Write-Host "✓ IPv6 disabled on all adapters" -ForegroundColor Green
Write-Host ""

# Disable IPv6 via Registry (permanent)
Write-Host "Disabling IPv6 in registry..."
$regPath = "HKLM:\SYSTEM\CurrentControlSet\Services\Tcpip6\Parameters"
if (!(Test-Path $regPath)) {
    New-Item -Path $regPath -Force | Out-Null
}
Set-ItemProperty -Path $regPath -Name "DisabledComponents" -Value 0xff -Type DWord -Force
Write-Host "✓ IPv6 disabled in registry" -ForegroundColor Green
Write-Host ""

#############################################################
# PART 2: TIMEZONE CONFIGURATION
#############################################################

Write-Host "PART 2: Setting timezone to US Eastern..." -ForegroundColor Cyan
Write-Host ""

try {
    Set-TimeZone -Id "Eastern Standard Time"
    Write-Host "✓ Timezone set to US Eastern" -ForegroundColor Green
} catch {
    Write-Host "⚠ Could not set timezone automatically" -ForegroundColor Yellow
    Write-Host "  Set manually: Settings > Time & Language > Date & Time" -ForegroundColor Yellow
}
Write-Host ""

#############################################################
# PART 3: FIREWALL CONFIGURATION
#############################################################

Write-Host "PART 3: Enabling Windows Firewall..." -ForegroundColor Cyan
Write-Host ""

Set-NetFirewallProfile -Profile Domain,Public,Private -Enabled True
Write-Host "✓ Firewall enabled for all profiles" -ForegroundColor Green
Write-Host ""

#############################################################
# PART 4: DISABLE TELEMETRY
#############################################################

Write-Host "PART 4: Disabling telemetry services..." -ForegroundColor Cyan
Write-Host ""

# Disable telemetry services
$services = @(
    "DiagTrack",
    "dmwappushservice",
    "diagnosticshub.standardcollector.service"
)

foreach ($service in $services) {
    try {
        Stop-Service -Name $service -Force -ErrorAction SilentlyContinue
        Set-Service -Name $service -StartupType Disabled -ErrorAction SilentlyContinue
        Write-Host "✓ Disabled: $service" -ForegroundColor Green
    } catch {
        Write-Host "⚠ Could not disable: $service" -ForegroundColor Yellow
    }
}
Write-Host ""

# Disable telemetry via registry
Write-Host "Disabling telemetry in registry..."
$telemetryReg = "HKLM:\SOFTWARE\Policies\Microsoft\Windows\DataCollection"
if (!(Test-Path $telemetryReg)) {
    New-Item -Path $telemetryReg -Force | Out-Null
}
Set-ItemProperty -Path $telemetryReg -Name "AllowTelemetry" -Value 0 -Type DWord -Force
Write-Host "✓ Telemetry disabled" -ForegroundColor Green
Write-Host ""

#############################################################
# PART 5: FIREFOX CONFIGURATION
#############################################################

Write-Host "PART 5: Configuring Firefox privacy..." -ForegroundColor Cyan
Write-Host ""

# Find Firefox profile
$firefoxProfiles = Get-ChildItem "$env:APPDATA\Mozilla\Firefox\Profiles" -Directory -ErrorAction SilentlyContinue

if ($firefoxProfiles) {
    $defaultProfile = $firefoxProfiles | Where-Object { $_.Name -like "*default*" } | Select-Object -First 1
    
    if ($defaultProfile) {
        $userJsPath = Join-Path $defaultProfile.FullName "user.js"
        
        $userJsContent = @'
// WebRTC IP Leak Prevention
user_pref("media.peerconnection.enabled", false);

// Disable Geolocation
user_pref("geo.enabled", false);
user_pref("geo.wifi.uri", "");

// Enable Fingerprinting Protection
user_pref("privacy.resistFingerprinting", true);
user_pref("privacy.firstparty.isolate", true);

// Disable WebGL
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
'@
        
        Set-Content -Path $userJsPath -Value $userJsContent -Force
        Write-Host "✓ Firefox user.js created: $userJsPath" -ForegroundColor Green
    } else {
        Write-Host "⚠ Firefox default profile not found" -ForegroundColor Yellow
    }
} else {
    Write-Host "⚠ Firefox not installed or profile not found" -ForegroundColor Yellow
    Write-Host "  Install Firefox and run this script again" -ForegroundColor Yellow
}
Write-Host ""

#############################################################
# PART 6: VERIFICATION
#############################################################

Write-Host "=========================================="
Write-Host "  VERIFICATION"
Write-Host "=========================================="
Write-Host ""

# Check IPv6 status
Write-Host "IPv6 Status:" -ForegroundColor Cyan
$ipv6Adapters = Get-NetAdapterBinding -ComponentID ms_tcpip6 | Where-Object { $_.Enabled -eq $true }
if ($ipv6Adapters.Count -eq 0) {
    Write-Host "✓ IPv6 disabled on all adapters" -ForegroundColor Green
} else {
    Write-Host "⚠ IPv6 still enabled on some adapters" -ForegroundColor Yellow
}
Write-Host ""

# Check current IP
Write-Host "Current Public IP:" -ForegroundColor Cyan
try {
    $currentIP = (Invoke-WebRequest -Uri "https://ifconfig.me" -UseBasicParsing -TimeoutSec 5).Content
    Write-Host $currentIP -ForegroundColor White
    Write-Host "  Verify this is a US IP address!" -ForegroundColor Yellow
} catch {
    Write-Host "⚠ Could not fetch IP (check VPN connection)" -ForegroundColor Yellow
}
Write-Host ""

# Check firewall
Write-Host "Firewall Status:" -ForegroundColor Cyan
$firewallStatus = Get-NetFirewallProfile | Where-Object { $_.Enabled -eq $true }
if ($firewallStatus.Count -eq 3) {
    Write-Host "✓ Firewall enabled for all profiles" -ForegroundColor Green
} else {
    Write-Host "⚠ Firewall not fully enabled" -ForegroundColor Yellow
}
Write-Host ""

#############################################################
# PART 7: FINAL INSTRUCTIONS
#############################################################

Write-Host "=========================================="
Write-Host "  SETUP COMPLETE!"
Write-Host "=========================================="
Write-Host ""
Write-Host "⚠️  RESTART REQUIRED for all changes" -ForegroundColor Yellow
Write-Host ""
Write-Host "AFTER RESTART:" -ForegroundColor Cyan
Write-Host ""
Write-Host "1. ProtonVPN Configuration:" -ForegroundColor White
Write-Host "   • Open ProtonVPN app"
Write-Host "   • Go to Settings"
Write-Host "   • Enable: Auto-connect (US), Kill Switch, Start on Boot"
Write-Host "   • Connect to US server"
Write-Host ""
Write-Host "2. Install Firefox Extensions:" -ForegroundColor White
Write-Host "   • uBlock Origin"
Write-Host "   • Privacy Badger"
Write-Host "   • Canvas Blocker"
Write-Host ""
Write-Host "3. Verify Setup:" -ForegroundColor White
Write-Host "   • Open PowerShell: curl ifconfig.me"
Write-Host "   • Should show US IP only (no IPv6)"
Write-Host "   • Test: https://browserleaks.com/webrtc"
Write-Host "   • Test: https://dnsleaktest.com"
Write-Host ""
Write-Host "=========================================="
Write-Host "  DAILY USAGE"
Write-Host "=========================================="
Write-Host ""
Write-Host "For TikTok / Account Sites:" -ForegroundColor White
Write-Host "  → Press Ctrl+Shift+P (private window)"
Write-Host "  → Use site, then close window"
Write-Host ""
Write-Host "For Streaming / Regular Browsing:" -ForegroundColor White
Write-Host "  → Use Firefox normally"
Write-Host "  → VPN protects automatically"
Write-Host ""
Write-Host "=========================================="
Write-Host ""

$restart = Read-Host "Restart now? (Y/N)"
if ($restart -eq 'Y' -or $restart -eq 'y') {
    Write-Host ""
    Write-Host "Restarting in 10 seconds..." -ForegroundColor Yellow
    Start-Sleep -Seconds 10
    Restart-Computer -Force
} else {
    Write-Host ""
    Write-Host "Remember to restart manually!" -ForegroundColor Yellow
    Write-Host ""
}

#############################################################
# END OF SCRIPT
#############################################################
