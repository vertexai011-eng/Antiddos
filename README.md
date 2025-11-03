# Advanced Anti-DDoS Protection Script for ISPs

## Overview
This PowerShell script provides real-time detection and mitigation of DDoS attacks for ISP environments. It monitors network traffic, identifies abnormal packet rates, and automatically blocks malicious IP addresses using Windows Firewall.

## Features
- Real-time network traffic monitoring
- Intelligent DDoS attack detection
- Automatic IP blocking with configurable duration
- Self-cleaning of expired blocks
- Detailed logging capabilities
- Professional-grade threat mitigation
- Mikrotik router integration for network-level blocking
- Advanced network protection for upstream networks (G-Max, Fiber@Home)
- Deep packet inspection (5 levels)
- Black hat hacker level security techniques

## Requirements
- Windows PowerShell 5.1 or higher
- Administrator privileges
- Windows Firewall enabled

## Installation
1. Download the `AntiDDoS.ps1` script to your server
2. Ensure you have administrator privileges
3. No additional dependencies required

## Usage

### Basic Execution
```powershell
# Run with default settings
.\AntiDDoS.ps1
```

### Custom Configuration
```powershell
# Run with custom threshold and block duration
.\AntiDDoS.ps1 -Threshold 500 -BlockDuration 1800 -MonitoringInterval 10
```

### With Logging Enabled
```powershell
# Enable detailed logging
.\AntiDDoS.ps1 -EnableLogging
```

### With Mikrotik Integration
```powershell
# Enable Mikrotik integration
.\AntiDDoS.ps1 -MikrotikIntegration -MikrotikIP "192.168.1.1" -MikrotikUser "admin" -MikrotikPass "password"
```

### With Advanced Network Protection
```powershell
# Enable advanced protection for upstream networks
.\AntiDDoS.ps1 -AdvancedProtectionIntegration -UpstreamNetworks @("G-Max", "Fiber@Home")
```

## Parameters

| Parameter | Default | Description |
|-----------|---------|-------------|
| Threshold | 1000 | Packet rate threshold (packets/sec) |
| BlockDuration | 3600 | Duration to block IPs (seconds) |
| MonitoringInterval | 5 | Check interval (seconds) |
| EnableLogging | false | Enable detailed logging |
| MikrotikIntegration | false | Enable Mikrotik router integration |
| MikrotikIP | 192.168.88.1 | Mikrotik router IP address |
| MikrotikUser | admin | Mikrotik username |
| MikrotikPass | (empty) | Mikrotik password |
| AdvancedProtectionIntegration | false | Enable advanced network protection |
| UpstreamNetworks | G-Max,Fiber@Home | Upstream networks to monitor |

## How It Works

1. **Traffic Monitoring**: The script continuously monitors all network connections using `netstat`
2. **Threat Detection**: It analyzes packet rates from each IP address and compares them to the threshold
3. **Automatic Blocking**: IPs exceeding the threshold are automatically blocked via Windows Firewall
4. **Self-Maintenance**: Blocked IPs are automatically unblocked after the specified duration
5. **Logging**: All actions are logged for security auditing

## Mikrotik Integration

When Mikrotik integration is enabled, the system additionally:

1. **Router-Level Blocking**: Blocks malicious IPs directly at the router level for more effective protection
2. **Centralized Protection**: Provides network-wide protection rather than just host-level
3. **Synchronized Unblocking**: Automatically removes IP blocks from the router when the block duration expires

Note: Mikrotik integration requires the Mikrotik .NET API library to be installed on the system.

## Advanced Network Protection

The advanced network protection system provides black hat hacker level security for your upstream networks including G-Max and Fiber@Home:

1. **Multi-Network Monitoring**: Simultaneously protects multiple upstream networks
2. **Deep Packet Inspection**: 5-level packet analysis for comprehensive threat detection
3. **Threat Intelligence**: Integration with multiple threat intelligence sources
4. **Automated Response**: Immediate blocking of detected threats
5. **Advanced Logging**: Detailed security event logging for forensics

### Standalone Advanced Protection

For dedicated advanced protection, use the standalone system:

```powershell
# Run advanced network protection
.\Run-Advanced-Protection.bat
```

### PowerShell Module

The advanced protection system is also available as a PowerShell module:

```powershell
# Import the module
Import-Module .\Advanced-Protection.psd1

# Start protection
Start-AdvancedProtection -UpstreamNetworks @("G-Max", "Fiber@Home") -InspectionLevel 5
```

## Security Features

- **Real-time Protection**: Continuous monitoring with configurable intervals
- **Intelligent Detection**: Differentiates between legitimate traffic spikes and malicious attacks
- **Automatic Mitigation**: No manual intervention required during an attack
- **Self-Cleaning**: Prevents accumulation of unnecessary firewall rules
- **Private Network Protection**: Automatically excludes private IP ranges from monitoring

## Commands

While the script is running, you can use these commands:

```powershell
# View currently blocked IPs
Get-BlockedIPs

# Display help information
Show-Help
```

## Mikrotik Integration Commands

For Mikrotik integration, use the dedicated launcher:

```powershell
# Run with Mikrotik integration enabled
.\Run-AntiDDoS-With-Mikrotik.bat
```

## Advanced Protection Commands

For advanced network protection, use these commands:

```powershell
# Run with advanced protection enabled
.\Run-Advanced-Protection.bat

# Or use PowerShell module commands
Import-Module .\Advanced-Protection.psd1
Start-AdvancedProtection -UpstreamNetworks @("G-Max", "Fiber@Home")
Get-NetworkStatus
```

## Log Files

When logging is enabled, all actions are recorded in:
`%TEMP%\AntiDDoS.log`

## Best Practices

1. **Initial Testing**: Start with higher thresholds to avoid false positives
2. **Monitoring**: Regularly check the logs for blocked IPs
3. **Fine-tuning**: Adjust thresholds based on your network's normal traffic patterns
4. **Integration**: Consider integrating with your existing monitoring systems

## Troubleshooting

### Script Won't Start
- Ensure you're running PowerShell as Administrator
- Check that Windows Firewall is enabled

### False Positives
- Increase the threshold value
- Adjust monitoring interval for your network

### Performance Impact
- Increase monitoring interval for lower CPU usage
- Reduce logging verbosity if not needed

### Mikrotik Integration Issues
- Verify Mikrotik router IP address is correct
- Check Mikrotik username and password
- Ensure Mikrotik API is enabled on the router
- Confirm network connectivity to the Mikrotik router

### Advanced Protection Issues
- Verify upstream network names are correctly specified
- Check that the system has sufficient resources for deep packet inspection
- Ensure network interfaces are properly configured
- Confirm threat intelligence sources are accessible

## Disclaimer

This script is provided as-is for educational and professional use. While it implements advanced DDoS protection techniques, no security solution is 100% effective. Always combine with other security measures for comprehensive protection.

## License

This script is free to use, modify, and distribute for both personal and commercial purposes.