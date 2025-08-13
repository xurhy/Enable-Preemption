# GPU Preemption Manager
# Made by Kaisen :3

# Force black background for readability
[Console]::BackgroundColor = 'Black'
Clear-Host

# Check for administrative privileges
function Test-Admin {
    $currentUser = New-Object Security.Principal.WindowsPrincipal([Security.Principal.WindowsIdentity]::GetCurrent())
    $currentUser.IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)
}

if (-not (Test-Admin)) {
    Write-Host "Error: Please run this script as an Administrator to modify registry settings." -ForegroundColor Red
    Write-Host "Press Enter to exit..." -ForegroundColor Gray
    Read-Host | Out-Null
    exit
}

# Welcome message
Clear-Host
Write-Host "=====================================" -ForegroundColor Magenta
Write-Host "       GPU Preemption Manager        " -ForegroundColor Magenta
Write-Host "         Made by xury :D           " -ForegroundColor Magenta
Write-Host "=====================================" -ForegroundColor Magenta
Write-Host "Manage GPU and DPC preemption settings." -ForegroundColor White
Write-Host "Press Enter to continue..." -ForegroundColor Gray
Read-Host | Out-Null

# Comprehensive documentation function
function Show-Documentation {
    Clear-Host
    Write-Host "=====================================" -ForegroundColor Magenta
    Write-Host "      Preemption Documentation       " -ForegroundColor Magenta
    Write-Host "=====================================" -ForegroundColor Magenta
    Write-Host ""

    # What is Preemption?
    Write-Host "1. What is Preemption?" -ForegroundColor Cyan
    Write-Host "Preemption allows the OS to interrupt lower-priority tasks for higher-priority ones." -ForegroundColor White
    Write-Host "It ensures critical tasks (e.g., UI updates) run promptly but may add latency." -ForegroundColor White
    Write-Host ""

    # GPU Preemption
    Write-Host "2. GPU Preemption" -ForegroundColor Cyan
    Write-Host "Controls interruption of GPU tasks for urgent processes." -ForegroundColor White
    Write-Host "Key: HKLM\SYSTEM\CurrentControlSet\Control\GraphicsDrivers\Scheduler\EnablePreemption" -ForegroundColor White
    Write-Host " - 1: Enabled (default) - Balances multitasking, minimal impact as preemption is rare." -ForegroundColor White
    Write-Host " - 0: Disabled - May reduce latency for gaming, but risks UI lag." -ForegroundColor White
    Write-Host ""

    # DPC Preemption
    Write-Host "3. DPC Preemption" -ForegroundColor Cyan
    Write-Host "DPCs (Deferred Procedure Calls) handle hardware interrupts outside the main thread." -ForegroundColor White
    Write-Host "Threaded DPCs can be preempted, adding latency to real-time tasks." -ForegroundColor White
    Write-Host "Key: HKLM\System\CurrentControlSet\Control\Session Manager\Kernel\ThreadDpcEnable" -ForegroundColor White
    Write-Host " - 1: Enabled (default) - Allows preemption, increases flexibility." -ForegroundColor White
    Write-Host " - 0: Disabled - Reduces latency for critical tasks like audio or gaming." -ForegroundColor White
    Write-Host ""

    # NVIDIA-Specific Preemption Settings
    Write-Host "4. NVIDIA-Specific Settings" -ForegroundColor Cyan
    Write-Host "Located in HKLM\SYSTEM\CurrentControlSet\Services\nvlddmkm:" -ForegroundColor White
    Write-Host " - DisablePreemption: 1 disables GPU preemption entirely." -ForegroundColor White
    Write-Host " - EnableMidGfxPreemption: 1 enables mid-graphics task preemption." -ForegroundColor White
    Write-Host " - PreferSystemMemoryContiguous: 1 prioritizes contiguous memory." -ForegroundColor White
    Write-Host " - DisableWriteCombining: 1 prevents write combining, may affect performance." -ForegroundColor White
    Write-Host "Note: These apply only to NVIDIA GPUs. Use with caution." -ForegroundColor Yellow
    Write-Host ""

    # Recommendations
    Write-Host "5. Recommendations" -ForegroundColor Cyan
    Write-Host " - General Use: Keep GPU preemption enabled (HKLM\SYSTEM\CurrentControlSet\Control\GraphicsDrivers\Scheduler\EnablePreemption = 1, default). GPU preemption is rare, so enabling it ensures system responsiveness for multitasking or critical UI updates with negligible performance impact." -ForegroundColor White
    Write-Host " - Gaming or Latency-Sensitive Tasks: Optionally disable GPU preemption (EnablePreemption = 0) to minimize potential micro-latency in GPU-intensive applications. Benefits are often small due to infrequent preemption. Test carefully, as disabling may cause UI lag." -ForegroundColor White
    Write-Host " - DPC Preemption: Disable (HKLM\System\CurrentControlSet\Control\Session Manager\Kernel\ThreadDpcEnable = 0) only for low-latency tasks like audio or competitive gaming, as it reduces interrupt latency but may reduce system flexibility." -ForegroundColor White
    Write-Host " - NVIDIA-Specific Settings: For NVIDIA GPUs, set DisablePreemption = 1 in HKLM\SYSTEM\CurrentControlSet\Services\nvlddmkm to align with disabled GPU preemption, but test for stability." -ForegroundColor White
    Write-Host "Always benchmark changes (e.g., frame times, latency) and reboot to apply. Effects vary by GPU, driver, and workload." -ForegroundColor White
    Write-Host ""

    Pause
}

# Helper function to get registry value
function Get-RegistryValue {
    param ($Path, $Name)
    if (Test-Path $Path) {
        $value = Get-ItemProperty -Path $Path -Name $Name -ErrorAction SilentlyContinue
        if ($value) { return $value.$Name }
        return "Not set"
    }
    return "Key not found"
}

# Helper function to set registry value
function Set-RegistryValue {
    param ($Path, $Name, $Value, $Type = "DWORD")
    try {
        if (-not (Test-Path $Path)) {
            New-Item -Path $Path -Force | Out-Null
        }
        Set-ItemProperty -Path $Path -Name $Name -Value $Value -Type $Type -Force
        return $true
    } catch {
        Write-Host "Error: $_" -ForegroundColor Red
        return $false
    }
}

# View GPU Preemption status
function View-GPUPreemption {
    Clear-Host
    Write-Host "=====================================" -ForegroundColor Magenta
    Write-Host "       GPU Preemption Status         " -ForegroundColor Magenta
    Write-Host "=====================================" -ForegroundColor Magenta
    $value = Get-RegistryValue -Path "HKLM:\SYSTEM\CurrentControlSet\Control\GraphicsDrivers\Scheduler" -Name "EnablePreemption"
    Write-Host "EnablePreemption: $value" -ForegroundColor White
    if ($value -eq 1) { Write-Host "Status: Enabled" -ForegroundColor Green } elseif ($value -eq 0) { Write-Host "Status: Disabled" -ForegroundColor Red } else { Write-Host "Status: $value" -ForegroundColor Yellow }
    Write-Host ""
    Pause
}

# View DPC Preemption status
function View-DPCPreemption {
    Clear-Host
    Write-Host "=====================================" -ForegroundColor Magenta
    Write-Host "       DPC Preemption Status         " -ForegroundColor Magenta
    Write-Host "=====================================" -ForegroundColor Magenta
    $value = Get-RegistryValue -Path "HKLM:\System\CurrentControlSet\Control\Session Manager\Kernel" -Name "ThreadDpcEnable"
    Write-Host "ThreadDpcEnable: $value" -ForegroundColor White
    if ($value -eq 1) { Write-Host "Status: Enabled" -ForegroundColor Green } elseif ($value -eq 0) { Write-Host "Status: Disabled" -ForegroundColor Red } else { Write-Host "Status: $value" -ForegroundColor Yellow }
    Write-Host ""
    Pause
}

# View NVIDIA settings
function View-NvidiaSettings {
    Clear-Host
    Write-Host "=====================================" -ForegroundColor Magenta
    Write-Host "    NVIDIA Preemption Settings       " -ForegroundColor Magenta
    Write-Host "=====================================" -ForegroundColor Magenta
    $path = "HKLM:\SYSTEM\CurrentControlSet\Services\nvlddmkm"
    $keys = @("DisablePreemption", "EnableMidGfxPreemption", "PreferSystemMemoryContiguous", "DisableWriteCombining")
    foreach ($key in $keys) {
        $value = Get-RegistryValue -Path $path -Name $key
        Write-Host "${key}: ${value}" -ForegroundColor White
    }
    Write-Host ""
    Pause
}

# Modify registry setting with confirmation
function Modify-Setting {
    param ($Path, $Name, $Value, $Description)
    Clear-Host
    Write-Host "=====================================" -ForegroundColor Magenta
    Write-Host "       Modify $Description           " -ForegroundColor Magenta
    Write-Host "=====================================" -ForegroundColor Magenta
    Write-Host "Set $Name to $Value? (Y/N)" -ForegroundColor Yellow
    $confirm = Read-Host
    if ($confirm -eq "Y" -or $confirm -eq "y") {
        if (Set-RegistryValue -Path $Path -Name $Name -Value $Value) {
            Write-Host "Success: Setting updated. Reboot to apply changes." -ForegroundColor Green
        } else {
            Write-Host "Failed to update setting." -ForegroundColor Red
        }
    } else {
        Write-Host "Operation cancelled." -ForegroundColor Yellow
    }
    Write-Host ""
    Pause
}

# Pause function for consistent navigation
function Pause {
    Write-Host "Press Enter to continue..." -ForegroundColor Gray
    Read-Host | Out-Null
}

# Main menu
while ($true) {
    Clear-Host
    Write-Host "=====================================" -ForegroundColor Magenta
    Write-Host "       GPU Preemption Manager        " -ForegroundColor Magenta
    Write-Host "         Made by Kaisen :3           " -ForegroundColor Magenta
    Write-Host "=====================================" -ForegroundColor Magenta
    Write-Host ""
    Write-Host "View Status:" -ForegroundColor Cyan
    Write-Host "  1. GPU Preemption Status" -ForegroundColor White
    Write-Host "  2. DPC Preemption Status" -ForegroundColor White
    Write-Host "  3. NVIDIA Preemption Settings" -ForegroundColor White
    Write-Host ""
    Write-Host "Modify Settings:" -ForegroundColor Cyan
    Write-Host "  4. Enable GPU Preemption" -ForegroundColor White
    Write-Host "  5. Disable GPU Preemption" -ForegroundColor White
    Write-Host "  6. Enable DPC Preemption" -ForegroundColor White
    Write-Host "  7. Disable DPC Preemption" -ForegroundColor White
    Write-Host "  8. NVIDIA DisablePreemption (1)" -ForegroundColor White
    Write-Host "  9. NVIDIA EnableMidGfxPreemption (1)" -ForegroundColor White
    Write-Host " 10. NVIDIA PreferSystemMemoryContiguous (1)" -ForegroundColor White
    Write-Host " 11. NVIDIA DisableWriteCombining (1)" -ForegroundColor White
    Write-Host ""
    Write-Host "Other:" -ForegroundColor Cyan
    Write-Host " 12. View Documentation" -ForegroundColor White
    Write-Host " 13. Exit" -ForegroundColor White
    Write-Host ""
    $choice = Read-Host "Enter option (1-13)"
    switch ($choice) {
        "1"  { View-GPUPreemption }
        "2"  { View-DPCPreemption }
        "3"  { View-NvidiaSettings }
        "4"  { Modify-Setting -Path "HKLM:\SYSTEM\CurrentControlSet\Control\GraphicsDrivers\Scheduler" -Name "EnablePreemption" -Value 1 -Description "GPU Preemption" }
        "5"  { Modify-Setting -Path "HKLM:\SYSTEM\CurrentControlSet\Control\GraphicsDrivers\Scheduler" -Name "EnablePreemption" -Value 0 -Description "GPU Preemption" }
        "6"  { Modify-Setting -Path "HKLM:\System\CurrentControlSet\Control\Session Manager\Kernel" -Name "ThreadDpcEnable" -Value 1 -Description "DPC Preemption" }
        "7"  { Modify-Setting -Path "HKLM:\System\CurrentControlSet\Control\Session Manager\Kernel" -Name "ThreadDpcEnable" -Value 0 -Description "DPC Preemption" }
        "8"  { Modify-Setting -Path "HKLM:\SYSTEM\CurrentControlSet\Services\nvlddmkm" -Name "DisablePreemption" -Value 1 -Description "NVIDIA DisablePreemption" }
        "9"  { Modify-Setting -Path "HKLM:\SYSTEM\CurrentControlSet\Services\nvlddmkm" -Name "EnableMidGfxPreemption" -Value 1 -Description "NVIDIA EnableMidGfxPreemption" }
        "10" { Modify-Setting -Path "HKLM:\SYSTEM\CurrentControlSet\Services\nvlddmkm" -Name "PreferSystemMemoryContiguous" -Value 1 -Description "NVIDIA PreferSystemMemoryContiguous" }
        "11" { Modify-Setting -Path "HKLM:\SYSTEM\CurrentControlSet\Services\nvlddmkm" -Name "DisableWriteCombining" -Value 1 -Description "NVIDIA DisableWriteCombining" }
        "12" { Show-Documentation }
        "13" { exit }
        default { 
            Write-Host "Invalid option. Please select 1-13." -ForegroundColor Red
            Pause 
        }
    }
}