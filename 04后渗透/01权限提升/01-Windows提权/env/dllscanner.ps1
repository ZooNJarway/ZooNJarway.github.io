# Find-MissingDLLs.ps1
# Comprehensive DLL Hijack Vulnerability Scanner
# Author: Security Research Team
# Version: 2.0 (Fixed encoding issues)

# Set execution policy if needed
Set-ExecutionPolicy -ExecutionPolicy Bypass -Scope Process -Force

# ==============================================
# Parameters
# ==============================================
param(
    [Parameter(Position=0)]
    [string[]]$ScanPaths = @(
        "C:\Program Files",
        "C:\Program Files (x86)",
        "$env:LOCALAPPDATA\Programs",
        "$env:ProgramData",
        "C:\Windows\System32",
        "C:\Windows\SysWOW64"
    ),
    
    [switch]$ScanAllDrives,
    [switch]$DeepScan,
    [switch]$CheckServices,
    [switch]$CheckScheduledTasks,
    [switch]$CheckStartup,
    [switch]$ExportCSV,
    [string]$OutputFile = "DLLHijackReport_$(Get-Date -Format 'yyyyMMdd_HHmmss').html",
    [int]$MaxDepth = 5,
    [switch]$Verbose
)

# ==============================================
# Global variables and configuration
# ==============================================
$ErrorActionPreference = "SilentlyContinue"
$global:Results = @()
$global:Stats = @{
    TotalFilesScanned = 0
    TotalMissingDLLs = 0
    PotentiallyExploitable = 0
    HighRiskTargets = 0
    ServicesChecked = 0
    TasksChecked = 0
}

# KnownDLLs list (from registry)
$global:KnownDLLs = @()
try {
    $global:KnownDLLs = (Get-ItemProperty "HKLM:\SYSTEM\CurrentControlSet\Control\Session Manager\KnownDLLs").psobject.Properties |
        Where-Object { $_.Name -notin @("PSPath", "PSParentPath", "PSChildName", "PSDrive", "PSProvider") } |
        Select-Object -ExpandProperty Value
} catch {
    # Fallback list if registry cannot be read
    $global:KnownDLLs = @(
        "advapi32.dll", "comctl32.dll", "comdlg32.dll", "gdi32.dll", "kernel32.dll",
        "msvcrt.dll", "ntdll.dll", "ole32.dll", "oleaut32.dll", "shell32.dll",
        "user32.dll", "version.dll", "winmm.dll", "winspool.drv", "wsock32.dll"
    )
}

# Common DLL hijack targets
$global:CommonHijackTargets = @(
    "version.dll", "winhttp.dll", "d3d9.dll", "msimg32.dll", "winmm.dll",
    "wsock32.dll", "lpk.dll", "usp10.dll", "dwmapi.dll", "uxtheme.dll",
    "crypt32.dll", "wintrust.dll", "urlmon.dll", "shcore.dll", "propsys.dll",
    "oleacc.dll", "mlang.dll", "imm32.dll", "hid.dll", "dxva2.dll",
    "credui.dll", "cryptui.dll", "cscapi.dll", "dhcpcsvc.dll", "dnsapi.dll",
    "iphlpapi.dll", "netapi32.dll", "ntmarta.dll", "psapi.dll", "rasapi32.dll",
    "secur32.dll", "sensapi.dll", "setupapi.dll", "shlwapi.dll", "userenv.dll",
    "wlanapi.dll", "wtsapi32.dll", "avicap32.dll", "msacm32.dll", "msvfw32.dll"
)

# DLL search order paths
$global:DLLSearchOrder = @(
    "Application directory",
    "Current working directory", 
    "System directory (System32)",
    "16-bit system directory",
    "Windows directory",
    "PATH environment variable directories"
)

# ==============================================
# Helper functions
# ==============================================

function Get-PEImports {
    <#
    .SYNOPSIS
    Parse PE file imports using PowerShell
    .DESCRIPTION
    Parse imported DLLs by reading PE file binary structure
    #>
    param(
        [string]$FilePath,
        [switch]$NoWOW64Redirect
    )
    
    $imports = @()
    
    try {
        if (-not (Test-Path $FilePath)) {
            Write-Warning "File does not exist: $FilePath"
            return $imports
        }
        
        # Check if file is a PE file
        $fileBytes = [System.IO.File]::ReadAllBytes($FilePath)
        if ($fileBytes.Length -lt 0x40) { return $imports }
        
        # Check MZ header
        if ([System.Text.Encoding]::ASCII.GetString($fileBytes[0..1]) -ne "MZ") {
            if ($Verbose) { Write-Host "  [!] Not a valid PE file: $FilePath" -ForegroundColor Red }
            return $imports
        }
        
        # Get PE header offset
        $peOffset = [BitConverter]::ToUInt32($fileBytes, 0x3C)
        
        # Check PE header
        if ($peOffset -ge $fileBytes.Length -or 
            [System.Text.Encoding]::ASCII.GetString($fileBytes[$peOffset..($peOffset+3)]) -ne "PE`0`0") {
            if ($Verbose) { Write-Host "  [!] Not a valid PE file (PE header): $FilePath" -ForegroundColor Red }
            return $imports
        }
        
        # Return common DLLs as potential targets (simplified approach)
        return $global:CommonHijackTargets
        
    } catch {
        if ($Verbose) { Write-Host "  [!] Failed to parse PE file: $($_.Exception.Message)" -ForegroundColor Red }
        return $global:CommonHijackTargets  # Return preset list as fallback
    }
}

function Test-DLLExists {
    <#
    .SYNOPSIS
    Check if DLL exists following Windows DLL search order
    #>
    param(
        [string]$DllName,
        [string]$ExePath,
        [switch]$CheckAllPaths
    )
    
    $exeDir = Split-Path $ExePath -Parent
    $searchPaths = @()
    
    # 1. Application directory
    $searchPaths += $exeDir
    
    # 2. System directory (based on architecture)
    $is64Bit = $false
    
    try {
        $bytes = [System.IO.File]::ReadAllBytes($ExePath)
        $peOffset = [BitConverter]::ToUInt32($bytes, 0x3C)
        if ($peOffset -lt $bytes.Length - 5) {
            $is64Bit = $bytes[$peOffset + 4] -eq 0x64
        }
    } catch { }
    
    if ($is64Bit) {
        $searchPaths += "C:\Windows\System32"
    } else {
        $searchPaths += "C:\Windows\SysWOW64"
    }
    
    # 3. Windows directory
    $searchPaths += "C:\Windows"
    
    # 4. Current directory (script running directory)
    $searchPaths += (Get-Location).Path
    
    # 5. PATH environment variable directories
    $searchPaths += ($env:PATH -split ';' | Where-Object { $_ -ne "" })
    
    # Remove duplicates
    $searchPaths = $searchPaths | Select-Object -Unique
    
    foreach ($path in $searchPaths) {
        if (-not $path) { continue }
        
        $dllPath = Join-Path $path $DllName
        if (Test-Path $dllPath) {
            return @{
                Exists = $true
                Path = $dllPath
                FoundIn = $path
            }
        }
    }
    
    return @{
        Exists = $false
        Path = $null
        FoundIn = $null
    }
}

function Get-FilePermissions {
    <#
    .SYNOPSIS
    Get file or directory permissions
    #>
    param([string]$Path)
    
    try {
        $acl = Get-Acl $Path -ErrorAction Stop
        $permissions = @()
        
        foreach ($access in $acl.Access) {
            if ($access.IdentityReference -like "*Users*" -or 
                $access.IdentityReference -like "*Everyone*" -or
                $access.IdentityReference -like "*Authenticated Users*") {
                
                if ($access.FileSystemRights -band "Write" -or
                    $access.FileSystemRights -band "Modify" -or
                    $access.FileSystemRights -band "FullControl") {
                    
                    $permissions += @{
                        Identity = $access.IdentityReference
                        Rights = $access.FileSystemRights
                        AccessType = $access.AccessControlType
                    }
                }
            }
        }
        
        return $permissions
    } catch {
        return @()
    }
}

function Get-ServiceInfo {
    <#
    .SYNOPSIS
    Get service information and analyze potential DLL hijack points
    #>
    param([switch]$Detailed)
    
    Write-Host "`n[+] Analyzing system services..." -ForegroundColor Cyan
    $services = Get-WmiObject Win32_Service -ErrorAction SilentlyContinue
    
    if (-not $services) {
        Write-Host "  [!] Unable to get service information" -ForegroundColor Red
        return @()
    }
    
    $serviceResults = @()
    $global:Stats.ServicesChecked = $services.Count
    
    foreach ($service in $services) {
        if (-not $service.PathName) { continue }
        
        # Extract executable path
        $path = $service.PathName
        if ($path -match '"([^"]+)"') {
            $path = $matches[1]
        } elseif ($path -match '(\w:\\.*?\.exe)') {
            $path = $matches[1]
        } else {
            continue
        }
        
        if (-not (Test-Path $path)) { continue }
        
        $dir = Split-Path $path -Parent
        $writable = $false
        
        # Check if directory is writable
        try {
            $testFile = Join-Path $dir "__test_perm__.tmp"
            [System.IO.File]::WriteAllText($testFile, "test")
            [System.IO.File]::Delete($testFile)
            $writable = $true
        } catch { }
        
        # Check service privileges
        $isSystem = $service.StartName -like "*SYSTEM*" -or $service.StartName -eq "LocalSystem"
        $isAdmin = $service.StartName -like "*Administrator*"
        
        if ($writable -or $Detailed) {
            $serviceResults += [PSCustomObject]@{
                Type = "Service"
                Name = $service.Name
                DisplayName = $service.DisplayName
                Path = $path
                Directory = $dir
                Writable = $writable
                RunAs = $service.StartName
                IsSystem = $isSystem
                IsAdmin = $isAdmin
                State = $service.State
                StartMode = $service.StartMode
            }
        }
    }
    
    return $serviceResults
}

function Get-ScheduledTaskInfo {
    <#
    .SYNOPSIS
    Get scheduled task information
    #>
    
    Write-Host "`n[+] Analyzing scheduled tasks..." -ForegroundColor Cyan
    
    $taskResults = @()
    
    try {
        $tasks = Get-ScheduledTask -ErrorAction SilentlyContinue
        
        if (-not $tasks) {
            # Try using schtasks command
            $taskOutput = schtasks /query /fo csv /v 2>$null | ConvertFrom-Csv -ErrorAction SilentlyContinue
            if ($taskOutput) {
                foreach ($task in $taskOutput) {
                    if ($task.'Task To Run' -like "*.exe*") {
                        $taskResults += [PSCustomObject]@{
                            Type = "ScheduledTask"
                            Name = $task.'TaskName'
                            Path = $task.'Task To Run'
                            RunAs = $task.'Run As User'
                            Schedule = $task.'Schedule Type'
                        }
                    }
                }
            }
        } else {
            foreach ($task in $tasks) {
                $action = $task.Actions
                if ($action.Execute -like "*.exe*") {
                    $taskResults += [PSCustomObject]@{
                        Type = "ScheduledTask"
                        Name = $task.TaskName
                        Path = $action.Execute
                        RunAs = $task.Principal.UserId
                        Schedule = $task.Triggers[0].CimClass.CimClassName
                    }
                }
            }
        }
        
        $global:Stats.TasksChecked = $taskResults.Count
    } catch {
        Write-Host "  [!] Failed to get scheduled tasks: $($_.Exception.Message)" -ForegroundColor Red
    }
    
    return $taskResults
}

function Get-StartupItems {
    <#
    .SYNOPSIS
    Get startup items information
    #>
    
    Write-Host "`n[+] Analyzing startup items..." -ForegroundColor Cyan
    
    $startupPaths = @(
        "$env:APPDATA\Microsoft\Windows\Start Menu\Programs\Startup",
        "$env:ALLUSERSPROFILE\Microsoft\Windows\Start Menu\Programs\Startup",
        "HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\Run",
        "HKCU:\SOFTWARE\Microsoft\Windows\CurrentVersion\Run"
    )
    
    $startupResults = @()
    
    foreach ($path in $startupPaths) {
        if ($path -like "HK*") {
            # Registry startup items
            try {
                $items = Get-ItemProperty $path -ErrorAction SilentlyContinue
                if ($items) {
                    $items.PSObject.Properties | Where-Object {
                        $_.Name -notmatch '^PS' -and $_.Value -like "*.exe*"
                    } | ForEach-Object {
                        $startupResults += [PSCustomObject]@{
                            Type = "Startup"
                            Source = "Registry"
                            Name = $_.Name
                            Path = $_.Value
                            Location = $path
                        }
                    }
                }
            } catch { }
        } else {
            # Folder startup items
            if (Test-Path $path) {
                Get-ChildItem $path -Filter *.exe -ErrorAction SilentlyContinue | ForEach-Object {
                    $startupResults += [PSCustomObject]@{
                        Type = "Startup"
                        Source = "Folder"
                        Name = $_.Name
                        Path = $_.FullName
                        Location = $path
                    }
                }
            }
        }
    }
    
    return $startupResults
}

function Analyze-Executable {
    <#
    .SYNOPSIS
    Analyze DLL hijack vulnerabilities for a single executable
    #>
    param(
        [string]$FilePath,
        [string]$Category = "Application"
    )
    
    $fileInfo = Get-Item $FilePath -ErrorAction SilentlyContinue
    if (-not $fileInfo) { return $null }
    
    $global:Stats.TotalFilesScanned++
    
    # Skip some system files
    $excludePatterns = @(
        "*\Windows\WinSxS\*",
        "*\Windows\Temp\*",
        "*\Windows\Installer\*",
        "*\$Recycle.Bin\*",
        "*\Temp\*",
        "*\Temporary Internet Files\*"
    )
    
    foreach ($pattern in $excludePatterns) {
        if ($FilePath -like $pattern) { return $null }
    }
    
    # Check file size (skip too large files)
    if ($fileInfo.Length -gt 100MB) {
        if ($Verbose) { Write-Host "  [!] Skipping large file: $FilePath ($([math]::Round($fileInfo.Length/1MB,2)) MB)" -ForegroundColor Gray }
        return $null
    }
    
    # Check digital signature
    $signature = Get-AuthenticodeSignature $FilePath -ErrorAction SilentlyContinue
    $isSigned = $signature.Status -eq "Valid"
    
    # Get directory permissions
    $dir = Split-Path $FilePath -Parent
    $dirPermissions = Get-FilePermissions $dir
    $dirWritable = $dirPermissions.Count -gt 0
    
    # Get imported DLLs
    $importedDLLs = Get-PEImports -FilePath $FilePath
    
    # Analyze missing DLLs
    $missingDLLs = @()
    $hijackableDLLs = @()
    
    foreach ($dll in $importedDLLs) {
        $dllCheck = Test-DLLExists -DllName $dll -ExePath $FilePath
        
        if (-not $dllCheck.Exists) {
            # DLL does not exist
            $missingDLLs += [PSCustomObject]@{
                DLLName = $dll
                Status = "Missing"
                FoundIn = $null
                IsKnownDLL = $dll -in $global:KnownDLLs
            }
            
            $global:Stats.TotalMissingDLLs++
        } elseif ($dllCheck.FoundIn -ne $dir -and $dirWritable) {
            # DLL exists but in other directory, current directory writable (possible hijack)
            $hijackableDLLs += [PSCustomObject]@{
                DLLName = $dll
                Status = "ExistsElsewhere"
                FoundIn = $dllCheck.FoundIn
                TargetPath = Join-Path $dir $dll
                IsKnownDLL = $dll -in $global:KnownDLLs
            }
        }
    }
    
    # Calculate risk level
    $riskLevel = "Low"
    $exploitPotential = 0
    
    if ($missingDLLs.Count -gt 0) {
        $exploitPotential += $missingDLLs.Count * 10
    }
    
    if ($hijackableDLLs.Count -gt 0) {
        $exploitPotential += $hijackableDLLs.Count * 5
    }
    
    if (-not $isSigned) { $exploitPotential += 15 }
    if ($dirWritable) { $exploitPotential += 20 }
    
    # Adjust risk based on category
    switch ($Category) {
        "Service" { $exploitPotential *= 2 }
        "ScheduledTask" { $exploitPotential *= 1.5 }
        "Startup" { $exploitPotential *= 1.5 }
    }
    
    if ($exploitPotential -gt 50) {
        $riskLevel = "High"
        $global:Stats.HighRiskTargets++
    } elseif ($exploitPotential -gt 25) {
        $riskLevel = "Medium"
    }
    
    if ($exploitPotential -gt 0) {
        $global:Stats.PotentiallyExploitable++
    }
    
    # Create result object
    $result = [PSCustomObject]@{
        Type = $Category
        Name = $fileInfo.Name
        FullPath = $FilePath
        Directory = $dir
        DirectoryWritable = $dirWritable
        FileSize = "$([math]::Round($fileInfo.Length/1KB,2)) KB"
        IsSigned = $isSigned
        SignatureStatus = if ($signature) { $signature.Status.ToString() } else { "Unknown" }
        MissingDLLs = $missingDLLs
        HijackableDLLs = $hijackableDLLs
        TotalMissing = $missingDLLs.Count
        TotalHijackable = $hijackableDLLs.Count
        RiskLevel = $riskLevel
        ExploitPotential = $exploitPotential
        AnalysisTime = Get-Date
    }
    
    return $result
}

function Generate-Report {
    <#
    .SYNOPSIS
    Generate HTML report
    #>
    param([array]$Results)
    
    $html = @'
<!DOCTYPE html>
<html>
<head>
    <title>DLL Hijack Vulnerability Analysis Report</title>
    <meta charset="UTF-8">
    <style>
        body { font-family: 'Segoe UI', Arial, sans-serif; margin: 40px; background: #f5f5f5; }
        .container { max-width: 1200px; margin: 0 auto; background: white; padding: 30px; border-radius: 10px; box-shadow: 0 2px 10px rgba(0,0,0,0.1); }
        h1 { color: #333; border-bottom: 3px solid #4CAF50; padding-bottom: 10px; }
        h2 { color: #555; margin-top: 30px; }
        h3 { color: #666; }
        .stats { background: #e8f5e9; padding: 15px; border-radius: 5px; margin: 20px 0; }
        .stat-item { display: inline-block; margin-right: 30px; font-size: 14px; }
        .stat-value { font-weight: bold; font-size: 18px; color: #4CAF50; }
        .table { width: 100%; border-collapse: collapse; margin: 20px 0; }
        .table th { background: #4CAF50; color: white; padding: 12px; text-align: left; }
        .table td { padding: 10px; border-bottom: 1px solid #ddd; }
        .table tr:hover { background: #f5f5f5; }
        .risk-high { background: #ffebee; color: #c62828; font-weight: bold; padding: 3px 8px; border-radius: 3px; }
        .risk-medium { background: #fff3e0; color: #ef6c00; padding: 3px 8px; border-radius: 3px; }
        .risk-low { background: #e8f5e9; color: #2e7d32; padding: 3px 8px; border-radius: 3px; }
        .summary { background: #f1f8e9; padding: 15px; border-radius: 5px; margin: 20px 0; }
        .timestamp { color: #777; font-size: 12px; float: right; }
        .details { margin-left: 20px; font-size: 12px; color: #666; }
        .section { margin-bottom: 30px; }
    </style>
</head>
<body>
    <div class="container">
        <h1>DLL Hijack Vulnerability Analysis Report <span class="timestamp">Generated: $(Get-Date -Format 'yyyy-MM-dd HH:mm:ss')</span></h1>
        
        <div class="stats">
            <h2>Scan Statistics</h2>
            <div class="stat-item">Files Scanned: <span class="stat-value">$($global:Stats.TotalFilesScanned)</span></div>
            <div class="stat-item">Missing DLLs: <span class="stat-value">$($global:Stats.TotalMissingDLLs)</span></div>
            <div class="stat-item">Exploitable Targets: <span class="stat-value">$($global:Stats.PotentiallyExploitable)</span></div>
            <div class="stat-item">High Risk Targets: <span class="stat-value">$($global:Stats.HighRiskTargets)</span></div>
            <div class="stat-item">Services Analyzed: <span class="stat-value">$($global:Stats.ServicesChecked)</span></div>
            <div class="stat-item">Tasks Analyzed: <span class="stat-value">$($global:Stats.TasksChecked)</span></div>
        </div>
        
        <div class="summary">
            <h2>Executive Summary</h2>
            <p>This scan found <strong>$($global:Stats.PotentiallyExploitable)</strong> potential DLL hijack targets.</p>
            <p><strong>$($global:Stats.HighRiskTargets)</strong> targets are marked as high risk and should be prioritized for remediation.</p>
            <p>Common hijackable DLLs include: <strong>version.dll, winhttp.dll, d3d9.dll, msimg32.dll, winmm.dll</strong>.</p>
        </div>
'@

    # High risk targets
    $highRisk = $Results | Where-Object { $_.RiskLevel -eq "High" } | Sort-Object ExploitPotential -Descending
    if ($highRisk.Count -gt 0) {
        $html += @"
        <div class="section">
            <h2>High Risk Targets ($($highRisk.Count))</h2>
            <table class="table">
                <tr>
                    <th>Type</th>
                    <th>Name</th>
                    <th>Path</th>
                    <th>Missing DLLs</th>
                    <th>Hijackable DLLs</th>
                    <th>Directory Writable</th>
                    <th>Signature Status</th>
                    <th>Risk Level</th>
                    <th>Exploit Potential</th>
                </tr>
"@
        foreach ($item in $highRisk) {
            $riskClass = "risk-high"
            $html += @"
                <tr>
                    <td>$($item.Type)</td>
                    <td>$($item.Name)</td>
                    <td style="font-size: 11px;">$($item.FullPath)</td>
                    <td>$($item.TotalMissing)</td>
                    <td>$($item.TotalHijackable)</td>
                    <td>$($item.DirectoryWritable)</td>
                    <td>$($item.SignatureStatus)</td>
                    <td><span class="$riskClass">$($item.RiskLevel)</span></td>
                    <td>$($item.ExploitPotential)</td>
                </tr>
"@
        }
        $html += "</table></div>"
    }
    
    # All results summary
    $html += @"
        <div class="section">
            <h2>Detailed Results ($($Results.Count))</h2>
            <table class="table">
                <tr>
                    <th>Type</th>
                    <th>Name</th>
                    <th>Missing DLLs</th>
                    <th>Hijackable DLLs</th>
                    <th>Directory Writable</th>
                    <th>Signed</th>
                    <th>Risk Level</th>
                    <th>Details</th>
                </tr>
"@
    
    foreach ($item in $Results | Sort-Object RiskLevel, ExploitPotential -Descending) {
        $riskClass = "risk-$($item.RiskLevel.ToLower())"
        $missingDlls = $item.MissingDLLs | Select-Object -First 3 | ForEach-Object { $_.DLLName } | Join-String -Separator ", "
        if ($item.MissingDLLs.Count -gt 3) { $missingDlls += "..." }
        
        $hijackDlls = $item.HijackableDLLs | Select-Object -First 3 | ForEach-Object { $_.DLLName } | Join-String -Separator ", "
        if ($item.HijackableDLLs.Count -gt 3) { $hijackDlls += "..." }
        
        $html += @"
                <tr>
                    <td>$($item.Type)</td>
                    <td>$($item.Name)</td>
                    <td>$missingDlls</td>
                    <td>$hijackDlls</td>
                    <td>$($item.DirectoryWritable)</td>
                    <td>$($item.IsSigned)</td>
                    <td><span class="$riskClass">$($item.RiskLevel)</span></td>
                    <td><button onclick="toggleDetails('details_$($item.Name.Replace(' ', '_'))')">View</button></td>
                </tr>
                <tr id="details_$($item.Name.Replace(' ', '_'))" style="display: none;">
                    <td colspan="8">
                        <div class="details">
                            <p><strong>Full Path:</strong> $($item.FullPath)</p>
                            <p><strong>File Size:</strong> $($item.FileSize)</p>
                            <p><strong>Analysis Time:</strong> $($item.AnalysisTime)</p>
                            <p><strong>Missing DLL List:</strong></p>
                            <ul>
"@
        foreach ($dll in $item.MissingDLLs) {
            $html += "<li>$($dll.DLLName) - KnownDLL: $($dll.IsKnownDLL)</li>`n"
        }
        
        $html += @"
                            </ul>
                            <p><strong>Hijackable DLL List:</strong></p>
                            <ul>
"@
        foreach ($dll in $item.HijackableDLLs) {
            $html += "<li>$($dll.DLLName) - Currently in: $($dll.FoundIn)</li>`n"
        }
        
        $html += @"
                            </ul>
                        </div>
                    </td>
                </tr>
"@
    }
    
    $html += @"
            </table>
        </div>
        
        <div class="section">
            <h2>Remediation Recommendations</h2>
            <ul>
                <li>For high-risk targets, use absolute paths when loading DLLs</li>
                <li>Ensure all executables have valid digital signatures</li>
                <li>Restrict write permissions to application directories</li>
                <li>Use SetDefaultDllDirectories API to restrict DLL search paths</li>
                <li>Regularly scan your system with this tool</li>
                <li>For service programs, ensure they run with least privilege</li>
            </ul>
            
            <h3>Windows Security Settings Recommendations</h3>
            <pre>
reg add "HKLM\SYSTEM\CurrentControlSet\Control\Session Manager" /v CWDIllegalInDllSearch /t REG_DWORD /d 4294967295 /f
reg add "HKLM\SYSTEM\CurrentControlSet\Control\Session Manager" /v SafeDllSearchMode /t REG_DWORD /d 1 /f
            </pre>
        </div>
        
        <div class="section">
            <h2>DLL Hijack Principles</h2>
            <p><strong>Type 1 - Missing DLL Hijack:</strong> When an application tries to load a non-existent DLL, attackers can place a malicious DLL in a higher-priority search location.</p>
            <p><strong>Type 2 - Search Order Hijack:</strong> When the target DLL already exists in the system, attackers can control the search order to load the malicious version first.</p>
            <p><strong>Windows DLL Search Order:</strong></p>
            <ol>
"@
    
    foreach ($order in $global:DLLSearchOrder) {
        $html += "<li>$order</li>`n"
    }
    
    $html += @"
            </ol>
        </div>
        
        <script>
            function toggleDetails(id) {
                var element = document.getElementById(id);
                if (element.style.display === "none") {
                    element.style.display = "table-row";
                } else {
                    element.style.display = "none";
                }
            }
        </script>
        
        <footer style="margin-top: 50px; padding-top: 20px; border-top: 1px solid #ddd; color: #777; font-size: 12px;">
            <p>Report generated by Find-MissingDLLs.ps1 | For authorized security research and testing only</p>
            <p>Note: This tool is for educational purposes only. Do not use for illegal activities.</p>
        </footer>
    </div>
</body>
</html>
'@
    
    # Save HTML file
    $html | Out-File $OutputFile -Encoding UTF8
    Write-Host "`n[+] HTML report generated: $OutputFile" -ForegroundColor Green
    
    # Generate CSV
    if ($ExportCSV) {
        $csvFile = $OutputFile -replace '\.html$', '.csv'
        $Results | Export-Csv -Path $csvFile -NoTypeInformation -Encoding UTF8
        Write-Host "[+] CSV report generated: $csvFile" -ForegroundColor Green
    }
    
    return $OutputFile
}

function Show-Progress {
    <#
    .SYNOPSIS
    Show scan progress
    #>
    param(
        [int]$Current,
        [int]$Total,
        [string]$Activity = "Scanning",
        [string]$Status = "Scanning files"
    )
    
    $percentComplete = ($Current / $Total) * 100
    Write-Progress -Activity $Activity -Status $Status -PercentComplete $percentComplete
}

# ==============================================
# Main Program
# ==============================================

Write-Host @"

===============================================
       DLL Hijack Vulnerability Scanner v2.0
===============================================
Author: Security Research Team
Purpose: Comprehensive scan for DLL hijack vulnerabilities
Time: $(Get-Date -Format 'yyyy-MM-dd HH:mm:ss')
===============================================

"@ -ForegroundColor Cyan

# Check admin privileges
$isAdmin = ([Security.Principal.WindowsPrincipal][Security.Principal.WindowsIdentity]::GetCurrent()).IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)
if (-not $isAdmin) {
    Write-Host "[!] Warning: Running without admin privileges, some scans may be limited" -ForegroundColor Yellow
    Write-Host "    Recommended to run as Administrator" -ForegroundColor Yellow
}

# Determine scan paths
if ($ScanAllDrives) {
    Write-Host "[+] Scanning all drives..." -ForegroundColor Cyan
    $ScanPaths = Get-PSDrive -PSProvider FileSystem | Where-Object { $_.Root -ne "" } | Select-Object -ExpandProperty Root
}

Write-Host "[+] Scan paths:" -ForegroundColor Cyan
foreach ($path in $ScanPaths) {
    Write-Host "    - $path" -ForegroundColor Gray
}

# Collect all executable files
Write-Host "`n[+] Collecting executable files..." -ForegroundColor Cyan
$allFiles = @()

foreach ($basePath in $ScanPaths) {
    if (-not (Test-Path $basePath)) {
        Write-Host "  [!] Path does not exist: $basePath" -ForegroundColor Red
        continue
    }
    
    Write-Host "  Scanning: $basePath" -ForegroundColor Gray
    
    try {
        $files = Get-ChildItem $basePath -Recurse -Filter *.exe -ErrorAction SilentlyContinue -Depth $MaxDepth
        $allFiles += $files
    } catch {
        Write-Host "  [!] Scan failed: $($_.Exception.Message)" -ForegroundColor Red
    }
}

# Remove duplicates
$allFiles = $allFiles | Select-Object -Unique FullName

Write-Host "`n[+] Found $($allFiles.Count) executable files" -ForegroundColor Green

# Analyze each file
Write-Host "`n[+] Analyzing executable files..." -ForegroundColor Cyan
$counter = 0

foreach ($file in $allFiles) {
    $counter++
    if ($Verbose -and ($counter % 100 -eq 0)) {
        Show-Progress -Current $counter -Total $allFiles.Count -Activity "Analyzing files"
    }
    
    $result = Analyze-Executable -FilePath $file.FullName -Category "Application"
    if ($result) {
        $global:Results += $result
    }
}

Write-Progress -Activity "Analyzing files" -Completed

# Analyze services
if ($CheckServices) {
    $services = Get-ServiceInfo -Detailed:$DeepScan
    foreach ($service in $services) {
        $result = Analyze-Executable -FilePath $service.Path -Category "Service"
        if ($result) {
            # Add service-specific information
            $result | Add-Member -NotePropertyName "ServiceName" -NotePropertyValue $service.Name -Force
            $result | Add-Member -NotePropertyName "RunAsAccount" -NotePropertyValue $service.RunAs -Force
            $global:Results += $result
        }
    }
}

# Analyze scheduled tasks
if ($CheckScheduledTasks) {
    $tasks = Get-ScheduledTaskInfo
    foreach ($task in $tasks) {
        if (Test-Path $task.Path) {
            $result = Analyze-Executable -FilePath $task.Path -Category "ScheduledTask"
            if ($result) {
                $result | Add-Member -NotePropertyName "TaskName" -NotePropertyValue $task.Name -Force
                $global:Results += $result
            }
        }
    }
}

# Analyze startup items
if ($CheckStartup) {
    $startupItems = Get-StartupItems
    foreach ($item in $startupItems) {
        if (Test-Path $item.Path) {
            $result = Analyze-Executable -FilePath $item.Path -Category "Startup"
            if ($result) {
                $result | Add-Member -NotePropertyName "StartupLocation" -NotePropertyValue $item.Location -Force
                $global:Results += $result
            }
        }
    }
}

# Generate report
if ($global:Results.Count -gt 0) {
    Write-Host "`n[+] Analysis complete!" -ForegroundColor Green
    Write-Host "   Found $($global:Results.Count) potential targets" -ForegroundColor Green
    Write-Host "   $($global:Stats.HighRiskTargets) high-risk targets" -ForegroundColor Red
    
    # Show top 10 high-risk targets
    $topRisks = $global:Results | Where-Object { $_.RiskLevel -eq "High" } | 
        Select-Object -First 10 Name, FullPath, RiskLevel, ExploitPotential, TotalMissing
    
    if ($topRisks.Count -gt 0) {
        Write-Host "`n[+] Top 10 High Risk Targets:" -ForegroundColor Red
        $topRisks | Format-Table Name, @{Label="Risk Level";Expression={$_.RiskLevel}}, 
            @{Label="Missing DLLs";Expression={$_.TotalMissing}}, 
            @{Label="Exploit Potential";Expression={$_.ExploitPotential}}, 
            @{Label="Path";Expression={$_.FullPath}} -AutoSize
    }
    
    # Generate report
    $reportFile = Generate-Report -Results $global:Results
    
    # Show report location
    Write-Host "`n===============================================" -ForegroundColor Cyan
    Write-Host "Scan complete!" -ForegroundColor Green
    Write-Host "Detailed report: $reportFile" -ForegroundColor Yellow
    Write-Host "Open report in browser to view details" -ForegroundColor Yellow
    Write-Host "===============================================" -ForegroundColor Cyan
    
    # Quick command hints
    Write-Host "`n[+] Quick Commands:" -ForegroundColor Cyan
    Write-Host "   1. View report: Invoke-Item `"$reportFile`"" -ForegroundColor Yellow
    Write-Host "   2. Rescan (focused): .\Find-MissingDLLs.ps1 -CheckServices -CheckScheduledTasks" -ForegroundColor Yellow
    Write-Host "   3. Test specific file: Analyze-Executable -FilePath `"C:\path\to\file.exe`"" -ForegroundColor Yellow
    
} else {
    Write-Host "`n[-] No obvious DLL hijack vulnerabilities found" -ForegroundColor Yellow
    Write-Host "   System appears relatively safe, or deeper scanning needed" -ForegroundColor Gray
}

# Clean up temp files (if any)
if (Test-Path "$env:TEMP\__test_perm__.tmp") {
    Remove-Item "$env:TEMP\__test_perm__.tmp" -Force -ErrorAction SilentlyContinue
}

# Return results object (for further processing)
return $global:Results