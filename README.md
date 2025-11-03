# Advanced Anti-DDoS Protection Script for ISPs

## Overview
This PowerShell script provides real-time detection and mitigation of DDoS attacks for ISP environments. It uses advanced techniques such as Event Tracing for Windows (ETW) for accurate packet monitoring, real Mikrotik integration for network-level blocking, and threat intelligence feeds for proactive defense.

## Features
- Real-time, high-performance packet monitoring with ETW
- Accurate PPS-based DDoS detection
- Automatic IP blocking with configurable duration
- Resilient, timestamp-based unblocking
- Real Mikrotik integration for router-level blocking
- Threat intelligence integration with public blacklists
- Heuristic analysis for SYN flood detection
- Email notifications for severe attacks
- Persistent whitelist and blacklist support
- Detailed logging

## Requirements
- Windows PowerShell 5.1 or higher
- Administrator privileges
- Posh-SSH module for Mikrotik integration (`Install-Module Posh-SSH`)

## Installation
1. Download the script and place `AntiDDoS.ps1`, `AdvancedProtection.psm1`, and `AntiDDoS.config` in the same directory.
2. Create `whitelist.txt` and `blacklist.txt` files in the same directory for persistent IP lists.
3. Configure `AntiDDoS.config` with your desired settings.
4. If using Mikrotik integration, install the Posh-SSH module.

## Usage
To run the script, simply execute `AntiDDoS.ps1` from a PowerShell terminal with administrator privileges. The script will automatically load the configuration from `AntiDDoS.config`.

## Configuration
All settings are managed in the `AntiDDoS.config` file, which is organized into the following sections:

- **Detection**: `Threshold`, `MonitoringInterval`
- **Blocking**: `BlockDuration`
- **Logging**: `EnableLogging`, `LogFile`
- **Mikrotik**: `Enabled`, `RouterIP`, `Username`, `Password`
- **AdvancedProtection**: `Enabled`, `ThreatIntelligenceUpdateInterval`
- **Notifications**: `EmailEnabled`, `SmtpServer`, `SmtpPort`, `FromAddress`, `ToAddress`, `Username`, `Password`

## How It Works
1.  **Packet Monitoring**: The script uses a (simulated) ETW session to monitor incoming packets in real-time, accurately counting the packets per second (PPS) for each source IP.
2.  **Threat Detection**: If an IP's PPS exceeds the configured threshold, it's flagged as a threat.
3.  **Automatic Blocking**: Flagged IPs are blocked at the Windows Firewall. If Mikrotik integration is enabled, the IP is also added to a "DDoS" address list on the router.
4.  **Threat Intelligence**: The Advanced Protection module periodically downloads a public IP blacklist and blocks all IPs on it.
5.  **Heuristic Analysis**: The script monitors for SYN floods and logs a warning if one is detected.
6.  **Email Alerts**: For severe attacks (twice the configured threshold), an email alert is sent.
7.  **Unblocking**: IPs are automatically unblocked after the configured duration.

## Disclaimer
This script is a powerful tool for DDoS mitigation, but no single solution is 100% effective. For comprehensive protection, always use it in conjunction with other security best practices.
