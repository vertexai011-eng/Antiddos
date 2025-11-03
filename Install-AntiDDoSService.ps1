# Anti-DDoS Service Installation Script
# Installs the Anti-DDoS protection as a Windows service

#Requires -RunAsAdministrator

param(
    [string]$InstallationPath = "C:\Program Files\AntiDDoS",
    [switch]$Uninstall
)

function Write-Log {
    param([string]$Message)
    $Timestamp = Get-Date -Format "yyyy-MM-dd HH:mm:ss"
    Write-Host "[$Timestamp] $Message"
}

function Install-Service {
    Write-Log "Installing Anti-DDoS service..."
    
    # Create installation directory
    if (!(Test-Path $InstallationPath)) {
        New-Item -ItemType Directory -Path $InstallationPath -Force | Out-Null
        Write-Log "Created installation directory: $InstallationPath"
    }
    
    # Copy files to installation directory
    $ScriptFiles = @(
        "AntiDDoS.ps1",
        "AntiDDoS.config",
        "AntiDDoS.psm1",
        "AntiDDoS.psd1"
    )
    
    foreach ($file in $ScriptFiles) {
        $source = Join-Path $PSScriptRoot $file
        $destination = Join-Path $InstallationPath $file
        
        if (Test-Path $source) {
            Copy-Item -Path $source -Destination $destination -Force
            Write-Log "Copied $file to $InstallationPath"
        } else {
            Write-Log "Warning: $file not found in source directory"
        }
    }
    
    # Create service executable wrapper
    $serviceScript = @"
# Anti-DDoS Service Wrapper
# This script is executed by the Windows service

`$ErrorActionPreference = "Stop"

# Change to installation directory
Set-Location "$InstallationPath"

# Import the module
Import-Module "$InstallationPath\AntiDDoS.psd1" -Force

# Start the Anti-DDoS protection
try {
    Start-AntiDDoS -ConfigFile "$InstallationPath\AntiDDoS.config" -EnableLogging
} catch {
    Write-EventLog -LogName "Application" -Source "AntiDDoS" -EventID 1001 -EntryType Error -Message "Failed to start Anti-DDoS service: `$_.Exception.Message"
}
"@
    
    $serviceScript | Out-File -FilePath "$InstallationPath\AntiDDoSService.ps1" -Encoding UTF8
    Write-Log "Created service wrapper script"
    
    # Create the service using sc.exe
    $serviceName = "AntiDDoSProtection"
    $serviceDisplayName = "Anti-DDoS Protection Service"
    $serviceDescription = "Provides real-time detection and mitigation of DDoS attacks"
    
    try {
        # Delete existing service if it exists
        sc.exe delete $serviceName 2>$null
        
        # Create new service
        $binaryPath = "C:\Windows\System32\WindowsPowerShell\v1.0\powershell.exe -ExecutionPolicy Bypass -WindowStyle Hidden -File `"$InstallationPath\AntiDDoSService.ps1`""
        sc.exe create $serviceName binPath= $binaryPath DisplayName= $serviceDisplayName start= auto | Out-Null
        sc.exe description $serviceName $serviceDescription | Out-Null
        
        Write-Log "Service '$serviceName' created successfully"
        
        # Configure service recovery options
        sc.exe failure $serviceName reset= 86400 actions= restart/60000/restart/60000/restart/60000 | Out-Null
        Write-Log "Service recovery options configured"
        
        # Start the service
        Start-Service $serviceName
        Write-Log "Service started successfully"
        
        Write-Log "Installation completed successfully!"
        Write-Log "Service is now running and will start automatically on boot"
    }
    catch {
        Write-Log "Error creating service: $_"
        return $false
    }
    
    return $true
}

function Uninstall-Service {
    Write-Log "Uninstalling Anti-DDoS service..."
    
    $serviceName = "AntiDDoSProtection"
    
    try {
        # Stop the service if running
        if (Get-Service $serviceName -ErrorAction SilentlyContinue) {
            Stop-Service $serviceName -Force -ErrorAction SilentlyContinue
            Write-Log "Stopped service '$serviceName'"
        }
        
        # Remove the service
        sc.exe delete $serviceName 2>$null
        Write-Log "Removed service '$serviceName'"
        
        # Remove installation directory
        if (Test-Path $InstallationPath) {
            Remove-Item -Path $InstallationPath -Recurse -Force
            Write-Log "Removed installation directory: $InstallationPath"
        }
        
        Write-Log "Uninstallation completed successfully!"
    }
    catch {
        Write-Log "Error uninstalling service: $_"
        return $false
    }
    
    return $true
}

# Main execution
if ($Uninstall) {
    Uninstall-Service
} else {
    Install-Service
}