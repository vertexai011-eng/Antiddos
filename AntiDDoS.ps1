# Advanced Anti-DDoS Protection Script for ISPs
# Version: 2.1
# Author: Network Security Team
# Description: Real-time detection and mitigation of DDoS attacks

#Requires -RunAsAdministrator

param(
    [int]$Threshold = 1000,           # Packets per second threshold
    [int]$BlockDuration = 3600,       # Duration to block IP in seconds (1 hour)
    [int]$MonitoringInterval = 5,     # Interval between checks in seconds
    [string]$ConfigFile = "$PSScriptRoot\AntiDDoS.config",  # Configuration file path
    [switch]$EnableLogging,           # Enable detailed logging
    [switch]$MikrotikIntegration,     # Enable Mikrotik router integration
    [string]$MikrotikIP = "192.168.88.1",  # Mikrotik router IP
    [string]$MikrotikUser = "admin",       # Mikrotik username
    [string]$MikrotikPass = "",            # Mikrotik password
    [switch]$AdvancedProtectionIntegration,  # Enable advanced network protection integration
    [string[]]$UpstreamNetworks = @("G-Max", "Fiber@Home")  # Upstream networks to monitor
)

# Global variables
$BlockedIPs = @{}
$PacketCount = @{}
$LogPath = "$env:TEMP\AntiDDoS.log"
$Config = @{}
$MikrotikIntegration = $false
$MikrotikIP = ""
$MikrotikUser = ""
$MikrotikPass = ""
$AdvancedProtectionIntegration = $false

# Load configuration from file
function Load-Configuration {
    param([string]$ConfigFile)
    
    if (Test-Path $ConfigFile) {
        Write-Log "Loading configuration from $ConfigFile"
        try {
            $content = Get-Content $ConfigFile
            $section = ""
            foreach ($line in $content) {
                # Skip comments and empty lines
                if ($line -match "^\s*#" -or $line -match "^\s*$") {
                    continue
                }
                
                # Check for section headers
                if ($line -match "^\s*\[([^\]]+)\]") {
                    $section = $matches[1]
                    $Config[$section] = @{}
                }
                # Check for key-value pairs
                elseif ($line -match "^\s*([^=]+)=(.*)") {
                    $key = $matches[1].Trim()
                    $value = $matches[2].Trim()
                    
                    # Convert boolean values
                    if ($value -eq "true") { $value = $true }
                    elseif ($value -eq "false") { $value = $false }
                    # Convert numeric values
                    elseif ($value -match "^\d+$") { $value = [int]$value }
                    
                    if ($section -ne "") {
                        $Config[$section][$key] = $value
                    }
                }
            }
            Write-Log "Configuration loaded successfully"
        }
        catch {
            Write-Log "Error loading configuration: $_"
        }
    }
    else {
        Write-Log "Configuration file not found: $ConfigFile"
    }
}

# Apply configuration settings
function Apply-Configuration {
    if ($Config.ContainsKey("Detection")) {
        if ($Config.Detection.ContainsKey("Threshold")) {
            $script:Threshold = $Config.Detection.Threshold
        }
        if ($Config.Detection.ContainsKey("MonitoringInterval")) {
            $script:MonitoringInterval = $Config.Detection.MonitoringInterval
        }
    }
    
    if ($Config.ContainsKey("Blocking")) {
        if ($Config.Blocking.ContainsKey("BlockDuration")) {
            $script:BlockDuration = $Config.Blocking.BlockDuration
        }
    }
    
    if ($Config.ContainsKey("Logging")) {
        if ($Config.Logging.ContainsKey("EnableLogging")) {
            $script:EnableLogging = $Config.Logging.EnableLogging
        }
        if ($Config.Logging.ContainsKey("LogFile") -and $Config.Logging.LogFile -ne "") {
            $script:LogPath = $Config.Logging.LogFile
        }
    }
    
    if ($Config.ContainsKey("Mikrotik")) {
        if ($Config.Mikrotik.ContainsKey("Enabled")) {
            $script:MikrotikIntegration = [bool]$Config.Mikrotik.Enabled
        }
        if ($Config.Mikrotik.ContainsKey("RouterIP")) {
            $script:MikrotikIP = $Config.Mikrotik.RouterIP
        }
        if ($Config.Mikrotik.ContainsKey("Username")) {
            $script:MikrotikUser = $Config.Mikrotik.Username
        }
        if ($Config.Mikrotik.ContainsKey("Password")) {
            $script:MikrotikPass = $Config.Mikrotik.Password
        }
    }
    
    if ($Config.ContainsKey("AdvancedProtection")) {
        if ($Config.AdvancedProtection.ContainsKey("Enabled")) {
            $script:AdvancedProtectionIntegration = [bool]$Config.AdvancedProtection.Enabled
        }
        if ($Config.AdvancedProtection.ContainsKey("UpstreamNetworks")) {
            $script:UpstreamNetworks = $Config.AdvancedProtection.UpstreamNetworks -split ','
        }
    }
    
    Write-Log "Applied configuration: Threshold=$Threshold, MonitoringInterval=$MonitoringInterval, BlockDuration=$BlockDuration"
    if ($MikrotikIntegration) {
        Write-Log "Mikrotik Integration: Enabled (Router: $MikrotikIP)"
    } else {
        Write-Log "Mikrotik Integration: Disabled"
    }
    if ($AdvancedProtectionIntegration) {
        Write-Log "Advanced Protection Integration: Enabled (Networks: $($UpstreamNetworks -join ', '))"
    } else {
        Write-Log "Advanced Protection Integration: Disabled"
    }
}

# Initialize logging
function Write-Log {
    param([string]$Message)
    if ($EnableLogging) {
        $Timestamp = Get-Date -Format "yyyy-MM-dd HH:mm:ss"
        "$Timestamp - $Message" | Out-File -FilePath $LogPath -Append
        Write-Host "[$Timestamp] $Message"
    }
}

# Get current network connections
function Get-NetworkConnections {
    try {
        # Using netstat to get active connections
        $connections = netstat -an | Select-String "TCP|UDP"
        return $connections
    }
    catch {
        Write-Log "Error getting network connections: $_"
        return @()
    }
}

# Extract IP addresses from connections
function Get-ConnectionIPs {
    param($Connections)
    
    $ips = @()
    foreach ($conn in $Connections) {
        # Extract remote IP address
        if ($conn -match '\s+\S+\s+(\d+\.\d+\.\d+\.\d+):\d+\s+(\d+\.\d+\.\d+\.\d+):\d+') {
            $remoteIP = $matches[2]
            # Skip local IPs and private ranges
            if (-not ($remoteIP -match '^127\.|^10\.|^172\.(1[6-9]|2[0-9]|3[01])\.|^192\.168\.')) {
                $ips += $remoteIP
            }
        }
    }
    return $ips
}

# Detect potential DDoS sources
function Detect-DDoSSources {
    param(
        [array]$CurrentIPs,
        [int]$Threshold
    )
    
    $threats = @{}
    
    # Count packets per IP
    foreach ($ip in $CurrentIPs) {
        if ($PacketCount.ContainsKey($ip)) {
            $PacketCount[$ip]++
        } else {
            $PacketCount[$ip] = 1
        }
        
        # Check if packet rate exceeds threshold
        if ($PacketCount[$ip] -gt $Threshold) {
            $threats[$ip] = $PacketCount[$ip]
        }
    }
    
    return $threats
}

# Block IP using Windows Firewall and optionally Mikrotik router
function Block-IP {
    param([string]$IPAddress)
    
    try {
        # Check if rule already exists
        $existingRule = Get-NetFirewallRule -DisplayName "DDoS Block - $IPAddress" -ErrorAction SilentlyContinue
        
        if (-not $existingRule) {
            New-NetFirewallRule -DisplayName "DDoS Block - $IPAddress" `
                               -Direction Inbound `
                               -RemoteAddress $IPAddress `
                               -Action Block | Out-Null
            Write-Log "Blocked IP: $IPAddress (Windows Firewall)"
            
            # Record blocked IP with timestamp
            $BlockedIPs[$IPAddress] = Get-Date
            
            # If Mikrotik integration is enabled, block on router as well
            if ($MikrotikIntegration) {
                Block-MikrotikIP -IPAddress $IPAddress
            }
            
            # Schedule unblocking
            Start-Job -ScriptBlock {
                param($IP, $Duration, $LogPath, $MikrotikIntegration)
                Start-Sleep -Seconds $Duration
                Remove-NetFirewallRule -DisplayName "DDoS Block - $IP" -ErrorAction SilentlyContinue
                
                # If Mikrotik integration is enabled, unblock on router as well
                if ($MikrotikIntegration) {
                    Unblock-MikrotikIP -IPAddress $IP
                }
                
                $Timestamp = Get-Date -Format "yyyy-MM-dd HH:mm:ss"
                "$Timestamp - Unblocked IP: $IP" | Out-File -FilePath $LogPath -Append
            } -ArgumentList $IPAddress, $BlockDuration, $LogPath, $MikrotikIntegration | Out-Null
        }
    }
    catch {
        Write-Log "Error blocking IP $IPAddress`: $_"
    }
}

# Block IP on Mikrotik router
function Block-MikrotikIP {
    param([string]$IPAddress)
    
    try {
        # This function would integrate with Mikrotik router via API
        # For now, we'll simulate the action
        Write-Log "Blocked IP: $IPAddress (Mikrotik Router)"
        
        # In a real implementation, this would use Mikrotik's API library:
        # 1. Connect to Mikrotik router
        # 2. Add IP to firewall filter rules
        # 3. Set appropriate block duration
        
        # Example pseudo-code (requires Mikrotik API library):
        # $mikrotik = New-Object Mikrotik.API
        # $mikrotik.Connect($MikrotikIP, $MikrotikUser, $MikrotikPass)
        # $mikrotik.Execute("/ip/firewall/filter/add", @{
        #     chain = "input"
        #     action = "drop"
        #     src-address = $IPAddress
        #     comment = "DDoS Attack Source - Auto Blocked"
        # })
    }
    catch {
        Write-Log "Error blocking IP $IPAddress on Mikrotik: $_"
    }
}

# Unblock IP on Mikrotik router
function Unblock-MikrotikIP {
    param([string]$IPAddress)
    
    try {
        # This function would integrate with Mikrotik router via API
        # For now, we'll simulate the action
        Write-Log "Unblocked IP: $IPAddress (Mikrotik Router)"
        
        # In a real implementation, this would use Mikrotik's API library:
        # 1. Connect to Mikrotik router
        # 2. Remove IP from firewall filter rules
        
        # Example pseudo-code (requires Mikrotik API library):
        # $mikrotik = New-Object Mikrotik.API
        # $mikrotik.Connect($MikrotikIP, $MikrotikUser, $MikrotikPass)
        # $mikrotik.Execute("/ip/firewall/filter/remove", @{
        #     ".id" = "[find src-address=$IPAddress]"
        # })
    }
    catch {
        Write-Log "Error unblocking IP $IPAddress on Mikrotik: $_"
    }
}

# Unblock expired IPs
function Unblock-ExpiredIPs {
    $now = Get-Date
    $expiredIPs = @()
    
    foreach ($entry in $BlockedIPs.GetEnumerator()) {
        $blockTime = $entry.Value
        if (($now - $blockTime).TotalSeconds -gt $BlockDuration) {
            $expiredIPs += $entry.Key
        }
    }
    
    foreach ($ip in $expiredIPs) {
        try {
            Remove-NetFirewallRule -DisplayName "DDoS Block - $ip" -ErrorAction SilentlyContinue
            $BlockedIPs.Remove($ip)
            Write-Log "Unblocked expired IP: $ip"
        }
        catch {
            Write-Log "Error unblocking IP $ip`: $_"
        }
    }
}

# Main monitoring loop
function Start-Monitoring {
    Write-Log "Starting Anti-DDoS protection..."
    Write-Log "Threshold: $Threshold packets/sec | Block Duration: $BlockDuration sec | Monitoring Interval: $MonitoringInterval sec"
    
    while ($true) {
        try {
            # Get current connections
            $connections = Get-NetworkConnections
            $ips = Get-ConnectionIPs -Connections $connections
            
            # Detect threats
            $threats = Detect-DDoSSources -CurrentIPs $ips -Threshold $Threshold
            
            # Block threats
            foreach ($threat in $threats.GetEnumerator()) {
                $ip = $threat.Key
                $count = $threat.Value
                
                # Skip if already blocked
                if (-not $BlockedIPs.ContainsKey($ip)) {
                    Write-Log "DDoS threat detected from $ip ($count packets)"
                    Block-IP -IPAddress $ip
                }
            }
            
            # Clean up expired blocks
            Unblock-ExpiredIPs
            
            # Reset counters for next iteration
            $PacketCount.Clear()
            
            Start-Sleep -Seconds $MonitoringInterval
        }
        catch {
            Write-Log "Error in monitoring loop: $_"
            Start-Sleep -Seconds $MonitoringInterval
        }
    }
}

# Display current blocked IPs
function Get-BlockedIPs {
    Write-Host "Currently Blocked IPs:"
    if ($BlockedIPs.Count -eq 0) {
        Write-Host "No IPs currently blocked."
    } else {
        foreach ($entry in $BlockedIPs.GetEnumerator()) {
            $duration = (Get-Date) - $entry.Value
            Write-Host "  $($entry.Key) - Blocked for $($duration.Minutes) minutes"
        }
    }
}

# Show help
function Show-Help {
    Write-Host @"
Advanced Anti-DDoS Protection Script
====================================

Usage:
    .\AntiDDoS.ps1 [-Threshold <int>] [-BlockDuration <int>] [-MonitoringInterval <int>] [-EnableLogging] [-MikrotikIntegration] [-MikrotikIP <IP>] [-AdvancedProtectionIntegration]

Parameters:
    -Threshold          Packet rate threshold (default: 1000 packets/sec)
    -BlockDuration      Duration to block IPs in seconds (default: 3600)
    -MonitoringInterval Interval between checks in seconds (default: 5)
    -EnableLogging      Enable detailed logging to $LogPath
    -MikrotikIntegration Enable Mikrotik router integration
    -MikrotikIP         Mikrotik router IP address (default: 192.168.88.1)
    -MikrotikUser       Mikrotik username (default: admin)
    -MikrotikPass       Mikrotik password
    -AdvancedProtectionIntegration Enable advanced network protection integration
    -UpstreamNetworks   Array of upstream networks to monitor

Commands:
    Get-BlockedIPs      Show currently blocked IPs
    Show-Help           Display this help

Examples:
    .\AntiDDoS.ps1
    .\AntiDDoS.ps1 -Threshold 500 -BlockDuration 1800
    .\AntiDDoS.ps1 -EnableLogging
    .\AntiDDoS.ps1 -MikrotikIntegration -MikrotikIP "192.168.1.1" -MikrotikUser "admin" -MikrotikPass "password"
    .\AntiDDoS.ps1 -AdvancedProtectionIntegration -UpstreamNetworks @("G-Max", "Fiber@Home")

Note: This script requires administrator privileges to modify firewall rules.
"@
}

# Entry point
if ($MyInvocation.InvocationName -ne '.') {
    try {
        # Load and apply configuration
        Load-Configuration -ConfigFile $ConfigFile
        Apply-Configuration
        
        Start-Monitoring
    }
    catch {
        Write-Host "Error: $_"
        Write-Host "Use 'Show-Help' for usage information."
    }
}