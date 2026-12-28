<#
//
// Copyright (c) 2026 Venafi, Inc.  All rights reserved.
//
// Venafi, Inc. hereby grants you limited permission to use and modify this software during only the period in which you
// hold a valid license from Venafi, Inc. to use the Venafi Trust Protection Foundation, on condition that (a) such use or
// modification is for your sole internal business use, and (b) you hereby assign to Venafi, Inc. all rights in any
// modifications of this software that you may create (and agree to take all such actions as may be necessary and desirable
// to perfect such assignment), except that you (i) shall retain any Background Intellectual Property that you may
// incorporate into any such modifications and (ii) hereby agree to grant Venafi, Inc., a perpetual, worldwide, royalty
// free license to use, copy, modify, reproduce, distribute such modifications, including, without limitation, any
// Background Intellectual Property incorporated into such modifications. For the purposes of this paragraph, "Background
// Intellectual Property" means any intellectual property developed by you independently of this software (or any
// modifications thereof). You may not copy, reproduce or distribute this software (or any modifications thereof) without
// the prior written consent of Venafi, Inc. (which may be by email). Without limiting the foregoing, the above copyright
// notice, this paragraph and the following paragraph must appear in all copies, modifications, reproductions, and
// distributions of this software.
// IN NO EVENT SHALL VENAFI, INC., ITS DIRECTORS, OFFICERS, EMPLOYEES, AGENTS, OR AFFILIATES BE LIABLE TO ANY PARTY FOR
// DIRECT, INDIRECT, SPECIAL, INCIDENTAL, OR CONSEQUENTIAL DAMAGES, INCLUDING LOST PROFITS, ARISING OUT OF THE USE OF THIS
// SOFTWARE OR ITS DOCUMENTATION, IF ANY, EVEN IF VENAFI, INC. HAS BEEN ADVISED OF THE POSSIBILITY OF SUCH DAMAGES.
// VENAFI, INC. SPECIFICALLY DISCLAIMS ANY WARRANTIES, INCLUDING, BUT NOT LIMITED TO, ANY IMPLIED WARRANTIES OF
// MERCHANTABILITY OR FITNESS FOR A PARTICULAR PURPOSE. THIS SOFTWARE, ALONG WITH ITS DOCUMENTATION, IF ANY, IS PROVIDED
// "AS IS". VENAFI, INC. HAS NO OBLIGATION TO PROVIDE MAINTENANCE, SUPPORT, OR UPDATES FOR THE SOFTWARE OR ITS
// DOCUMENTATION, IF ANY.
//
Author: Chris Lyttle (clyttle@paloaltonetworks.com) and Nelson Buya (nbuya@paloaltonetworks.com)
Version 4.5-auto
#>

<#
.SYNOPSIS
  Script to check if the Venafi Platform Prerequisites are installed for use in automated system builds.
.DESCRIPTION
  This script is designed to check for the following prerequisites before installing
  the Venafi Trust Protection Foundation;
  a) Microsoft Windows Server 2016, 2019, 2022, or 2025
  b) .NET Framework 4.8 or 4.8.1 (Required with and after TPF version 23.3)
  c) Universal C Runtime Update only on 2012R2 (Upgrades only)
  d) TPF Required Server Roles & Features
  e) Microsoft URL Rewrite Module 2.1
  f) Powershell version is <= 5.1
  g) If IIS Default Web Site has been removed
  h) If server requires a reboot
  i) Visual Studio C++ Redistributable 2015-2022 (x64 & x86) - Required for TPF version 24.1 or later
  j) Microsoft Edge WebView2 Runtime - Required for TPF version 25.3 or later

  NOTE: The 'Version' parameter is now required to run the script. Example '-Version 25.3'

  There is an optional parameter 'Install' that will install the following (if not already present);
  a) All missing Roles and Features
  b) If .NET is an insufficient version, .NET Framework 4.8. Offline installs will look for the files in the current directory location.
  c) Visual Studio C++ Redistributable 2015-2022 (x64 & x86). Offline installs will look for the files in the current directory location.
  d) URL Rewrite Module for IIS v2.1. Offline installs will look for the files in the current directory location.
  e) Microsoft Edge WebView2 Runtime. Offline installs will look for the files in the current directory location.

  There is an optional parameter 'RemoveDefaultIIS' that will check for and remove the IIS 'Default Web Site'

.Inputs
  Major version number for TPF version being installed. Example '25.3'.

.Outputs
  PSCustomObject containing results of tests and installations.

.PARAMETER Version
  (Required)  The version number of TPF that is to be installed. Used for checking packages and .NET Framework version.
.PARAMETER Install
  (Optional) If feature is not installed, install it and all applicable management tools.
  Will also download & install items if missing.
.PARAMETER NonIIS
  (Optional) Only install non-IIS features required by the Venafi Trust Protection Foundation installer. Allows for a box without IIS.
  Can be combined with the install switch. If used 'Default Web Site' is not removed.
.PARAMETER RemoveDefaultIIS
  (Optional) Remove IIS "Default Web Site" as recommended by Venafi best practice.
  Can be combined with the install switch.

.Example
  PS C:\> .\Venafi-PreReq-Auto.ps1 -Version 25.3

  OSSupported   : @{Name=OS Support Check; Version=Supported; OSVersion=2019}
  FeatureCheck  : {@{ComputerName=WIN-VM632JL1TRV; Name=NET-Framework-45-Core; DisplayName=.NET Framework 4.7;
                  InstallState=Installed}, @{ComputerName=WIN-VM632JL1TRV; Name=NET-Framework-45-Features;
                  DisplayName=.NET Framework 4.7 Features; InstallState=Installed}, @{ComputerName=WIN-VM632JL1TRV;
                  Name=NET-WCF-TCP-PortSharing45; DisplayName=TCP Port Sharing; InstallState=Installed},
                  @{ComputerName=WIN-VM632JL1TRV; Name=NET-WCF-Services45; DisplayName=WCF Services;
                  InstallState=Installed}...}
  DotNetCheck   : @{ComputerName=WIN-VM632JL1TRV; Framework=4.8; Reboot=Not Needed}
  VCRedistCheck : @{ComputerName=; x86Install=Installed; x64Install=Installed; Reboot=Not Needed}
  UCRTCheck     : @{Name=WIN-VM632JL1TRV; Version=2019; Status=Not Needed}
  RewriteCheck  : @{Name=WIN-VM632JL1TRV; Version=; Status=No IIS Installed}
  WebView2Check : @{ComputerName=; MachineInstall=Not Installed; UserInstall=Not Installed}
  IISCheck      : @{Name=WIN-VM632JL1TRV; Status=No IIS Installed}
  Reboot        : Reboot check on WIN-VM632JL1TRV found reboot is not needed

.Example
  PS C:\> .\Venafi-PreReq-Auto.ps1 -Version 25.3 -Install -RemoveDefaultIIS

  OSSupported   : @{Name=OS Support Check; Version=Supported; OSVersion=2019}
  FeatureCheck  : {@{ComputerName=WIN-VM632JL1TRV; Name=Web-Net-Ext45; DisplayName=.NET Extensibility 4.7;
                  InstallState=Installed}, @{ComputerName=WIN-VM632JL1TRV; Name=NET-Framework-45-Core; DisplayName=.NET
                  Framework 4.7; InstallState=Installed}, @{ComputerName=WIN-VM632JL1TRV;
                  Name=NET-Framework-45-Features; DisplayName=.NET Framework 4.7 Features; InstallState=Installed},
                  @{ComputerName=WIN-VM632JL1TRV; Name=Web-App-Dev; DisplayName=Application Development;
                  InstallState=Installed}...}
  DotNetCheck   : @{ComputerName=WIN-VM632JL1TRV; Framework=4.8; Reboot=Required}
  VCRedistCheck : @{ComputerName=; x86Install=Installed; x64Install=Installed; Reboot=Not Needed}
  UCRTCheck     : @{Name=WIN-VM632JL1TRV; Version=2019; Status=Not Needed}
  RewriteCheck : @{Name=WIN-VM632JL1TRV; Version=7.1.1993.2351; Status=Installed}
  WebView2Check : @{ComputerName=; MachineInstall=Installed; UserInstall=Not Installed}
  IISCheck      : @{Name=WIN-VM632JL1TRV; Status=Default Web Site Removed}
  Reboot        : Reboot check on WIN-VM632JL1TRV found reboot is needed
#>

#These two handy statements check if using PS5.1 and running in an Administrative session
#requires -version 5.1
#requires -RunAsAdministrator
#########################################################################################
# Parameters for script
#########################################################################################
[CmdletBinding(DefaultParameterSetName = "IISCheck")]
	param(
    [Parameter(Mandatory, HelpMessage = "TPF Major and Minor Version, eg. 25.3")]
		[version]$Version,
		[Parameter(HelpMessage = "Install missing packages")]
		[switch]$Install,
		[Parameter(HelpMessage = "Non-IIS Server Role", ParameterSetName = "NoIIS")]
		[switch]$NonIIS,
		[Parameter(HelpMessage = "Remove Default Web Site", ParameterSetName = "IISCheck")]
		[switch]$RemoveDefaultIIS
  )

  [Net.ServicePointManager]::SecurityProtocol = [Net.SecurityProtocolType]::Tls12

#########################################################################################
# Functions used for script
#########################################################################################
function Get-OSSupported {
  [CmdletBinding()]
    Param(
      [CmdletBinding()]
      [Parameter(ValueFromPipeline=$true)]
      [string]$ServerOSVersion
    )

  Begin {
    $LocaleCheck = Get-WinUserLanguageList
  }
  Process {
    if (!$ServerOSVersion) {
      $script:ServerOS = Get-CimInstance -ClassName Win32_OperatingSystem -Filter "caption like '%Windows Server%'"
    } else {
      $script:ServerOS = New-Object psobject
      Add-Member -InputObject $script:ServerOS -MemberType NoteProperty -Name "Caption" -Value $ServerOSVersion
      Add-Member -InputObject $script:ServerOS -MemberType NoteProperty -Name "CSName" -Value $env:COMPUTERNAME
    }
    $OSResults = @()
		if ($ServerOS.Caption -match '2022') {
      $Version = 'Supported'
      $OSVersion = '2022'
    } elseif ($ServerOS.Caption -match '2025') {
      $Version = 'Supported'
      $OSVersion = '2025'
    } elseif ($ServerOS.Caption -match '2019') {
      $Version = 'Supported'
      $OSVersion = '2019'
		} elseif (($ServerOS.Caption -match "2012 R2") -and ([version]$Version -le [version]"24.1")) {
      $Version = 'Upgrades Only'
      $OSVersion = '2012R2'
		} elseif ($ServerOS.Caption -match "2016") {
      $Version = 'Supported'
      $OSVersion = '2016'
		} else {
      $Version = 'Unsupported'
      $OSVersion = 'Other'
    }
    if ($LocaleCheck.LanguageTag -match 'en') {
      $Locale = $LocaleCheck.LanguageTag
    } else {
      $Locale = 'Unsupported'
    }
    $OSResult = [PSCustomObject] @{
      Name = 'OS Support Check'
      Version = $Version
      OSVersion = $OSVersion
      Locale = $Locale
    }
    $OSResults = $OSResult
  }
  End {
    $script:OSSupport = $OSResults | Select-Object "Name", "Version", "OSVersion"
    Write-Output $script:OSSupport
  }
}
function Get-Features {
    [CmdletBinding()]
    Param (
      [Parameter(ValueFromPipeline=$true)]
      [string]$ComputerName = $env:COMPUTERNAME,
      [Parameter()]
      [switch] $Install
      )

  Begin {
    Import-Module ServerManager
    $InstallResult = @()
    $InstallObj = @()
    if ($NonIIS) {
      $RequiredFeature = @(
        'NET-Framework-45-Features', 'NET-Framework-45-Core', 'NET-WCF-Services45', 'NET-WCF-TCP-PortSharing45'
      )
    }
    else {
      if ($script:OSSupport.OSVersion -eq "2012R2") {
        $RequiredFeature = @(
          'Web-Server', 'Web-WebServer', 'Web-Common-Http', 'Web-Default-Doc', 'Web-Dir-Browsing', 'Web-Http-Errors',
          'Web-Static-Content', 'Web-Health', 'Web-Http-Logging', 'Web-Log-Libraries', 'Web-Request-Monitor',
          'Web-Http-Tracing', 'Web-Performance', 'Web-Stat-Compression', 'Web-Security', 'Web-Filtering', 'Web-App-Dev',
          'Web-Net-Ext45', 'Web-ASP', 'Web-Asp-Net45', 'Web-ISAPI-Ext', 'Web-ISAPI-Filter',
          'Web-Mgmt-Tools', 'Web-Mgmt-Console', 'NET-Framework-45-Features', 'NET-Framework-45-Core',
          'NET-Framework-45-ASPNET', 'NET-WCF-Services45', 'NET-WCF-TCP-PortSharing45'
        )
      }
      else {
        $RequiredFeature = @(
          'Web-Server', 'Web-WebServer', 'Web-Common-Http', 'Web-Default-Doc', 'Web-Dir-Browsing', 'Web-Http-Errors',
          'Web-Static-Content', 'Web-Health', 'Web-Http-Logging', 'Web-Log-Libraries', 'Web-Request-Monitor',
          'Web-Http-Tracing', 'Web-Performance', 'Web-Stat-Compression', 'Web-Security', 'Web-Filtering', 'Web-App-Dev',
          'Web-Net-Ext45', 'Web-Asp-Net45', 'Web-ISAPI-Ext', 'Web-ISAPI-Filter',
          'Web-Mgmt-Tools', 'Web-Mgmt-Console', 'NET-Framework-45-Features', 'NET-Framework-45-Core',
          'NET-Framework-45-ASPNET', 'NET-WCF-Services45', 'NET-WCF-TCP-PortSharing45'
      )
      }
    }
    if (!$script:connectcheck) {
      $global:ProgressPreference = "SilentlyContinue"
      $script:connectcheck = (Test-NetConnection -ComputerName "download.microsoft.com").PingSucceeded
      $global:ProgressPreference = "Continue"
    }
  }

  Process {
    try {
      if (($Install) -and ($ServerOS.Caption -notmatch "2012 R2")) {
        # check registry to make sure Windows update isn't disabled (not available in Windows 2012 R2)
        $AUProperties = Get-RegistryValue -RegKey 'Registry::HKEY_LOCAL_MACHINE\SOFTWARE\Policies\Microsoft\Windows\WindowsUpdate\AU'
        $WUProperties = Get-RegistryValue -RegKey 'Registry::HKEY_LOCAL_MACHINE\SOFTWARE\Policies\Microsoft\Windows\WindowsUpdate'
        if ($AUProperties.NoAutoUpdate) {
          $AUEnabled = $AUProperties.NoAutoUpdate
        } else {
          $AUEnabled = 0
        }
        switch ($AUEnabled) {
          1 {$AUEnabled = 'Disabled'}
          0 {$AUEnabled = 'Enabled'}
        }
        if ($AUProperties.UseWUServer) {
          $WUEnabled = $AUProperties.UseWUServer
        } else {
          $WUEnabled = 0
        }
        switch ($WUEnabled) {
          1 {$WUEnabled = 'WSUS'}
          0 {$WUEnabled = 'Windows Update'}
        }
        if ($WUProperties.DisableWindowsUpdateAccess) {
          $UAEnabled = $WUProperties.DisableWindowsUpdateAccess
        } else {
          $UAEnabled = 0
        }
        switch ($UAEnabled) {
          1 {$UAEnabled = 'Disabled'}
          0 {$UAEnabled = 'Enabled'}
        }
        if ($script:connectcheck -eq $true) {
          if (($WUEnabled -eq 'Windows Update') -and ($AUEnabled -eq 'Enabled') -and ($UAEnabled -eq 'Enabled')) {
            $RemovedPkg = $true
          } else {
            $RemovedPkg = $true
            Write-Warning "WSUS packages may not install correctly."
          }
        } else {
          $RemovedPkg = $false
          Write-Warning "No external connection to Microsoft, 'Removed' packages will NOT be installed."
        }
      }
      $Checked = Get-WindowsFeature -Name $RequiredFeature
      foreach ($Check in $Checked) {
        $CheckObj = [PSCustomObject] @{
          ComputerName = $ComputerName
          Name = $Check.Name
          DisplayName = $Check.DisplayName
          InstallState = $Check.InstallState
        }
        $InstallResult += $CheckObj
      }

      $InstallResult = ($InstallResult | Sort-Object -Property InstallState -Descending)

      foreach ($Feature in $InstallResult) {
        $FeatureName = $Feature.Name
        $CheckObj = [PSCustomObject] @{
          ComputerName = $Feature.ComputerName
          Name = $FeatureName
          DisplayName = $Feature.DisplayName
          InstallState = $null
        }
        if (($Install) -and ($RemovedPkg -eq $true) -and ($Feature.InstallState -ne "Installed")) {
          $Installed = Install-WindowsFeature $FeatureName -ErrorAction SilentlyContinue
          if ($Installed.Success -eq $true){
            $CheckObj.InstallState = "Installed"
            Write-Verbose "$($Feature.DisplayName) was installed"
          } else {
            $CheckObj.InstallState = $Feature.InstallState
            Write-Verbose "$($Feature.DisplayName) unable to be installed"
          }
        } elseif (($Install) -and ($RemovedPkg -eq $false) -and ($Feature.InstallState -eq "Removed")) {
            $CheckObj.InstallState = $Feature.InstallState
            Write-Verbose "$($Feature.DisplayName) unable to be installed"
        } elseif (($Install) -and ($RemovedPkg -eq $false) -and ($Feature.InstallState -eq "Available")) {
          $Installed = Install-WindowsFeature $FeatureName -ErrorAction SilentlyContinue
          if ($Installed.Success -eq $true){
            $CheckObj.InstallState = "Installed"
            Write-Verbose "$($Feature.DisplayName) was installed"
          } else {
            $CheckObj.InstallState = $Feature.InstallState
            Write-Verbose "$($Feature.DisplayName) unable to be installed"
          }
        } else {
            $CheckObj.InstallState = $Feature.InstallState
        }
        $InstallObj += $CheckObj
      }

      $FeatureStatus = ($InstallObj | Sort-Object -Property @{Expression="ComputerName";Descending=$false},
      @{Expression="InstallState";Descending=$true}, @{Expression="DisplayName";Descending=$false})

    } catch {
      $PSCmdlet.ThrowTerminatingError($_)
    }
  }

  End {
    $script:VenafiFeatureCheck = $FeatureStatus | Select-Object "ComputerName", "Name", "DisplayName", "InstallState"
    Write-Output $script:VenafiFeatureCheck
  }
}
function Get-Rewrite {
  [CmdletBinding()]
    Param (
      [Parameter(ValueFromPipeline=$true)]
      [string]$ComputerName = $env:COMPUTERNAME,
      [Parameter()]
      [switch]$Install
    )

  Begin {
    Import-Module ServerManager
    if (Get-Module -ListAvailable | Where-Object {$_.Name -eq 'webadministration'}) {
      Import-Module WebAdministration
      $WebAdminModule = $true
    } else {
      $WebAdminModule = $false
    }
    $Check = @()
    $RWcheck = @()
    $rewriteurl = 'https://download.microsoft.com/download/1/2/8/128E2E22-C1B9-44A4-BE2A-5859ED1D4592/rewrite_amd64_en-US.msi'
    $testhash = "8F41A67FA49110155969DCCFF265B8623A66448F"
    $msi = 'rewrite_amd64_en-US.msi'
  }

  Process {
    try {
      if ($script:VenafiFeatureCheck | Where-Object { $_.Name -eq 'Web-Server' -and $_.InstallState -eq 'Installed' }) {
        $InstCheck = [PSCustomObject] @{
          ComputerName = $ComputerName
          Installed = $true
        }
        $Check = $InstCheck
      } elseif ((Get-CimInstance -ClassName Win32_OperatingSystem).caption -match "Server") {
        $Check = [PSCustomObject] @{
          ComputerName = $ComputerName
          Installed = $false
        }
        $Check.installed = (Get-WindowsFeature -Name Web-Server).Installed
      } else {
        Write-Error "Not Supported" -ErrorAction Stop
      }
      if (($Check.Installed -eq $true) -and ($WebAdminModule -eq $true)) {
          $RWModule = (Get-WebGlobalModule "ReWriteModule" -ErrorAction SilentlyContinue)
          if ($null -ne $RWModule) {
            $RWfile = $RWModule.image | Select-Object -Unique
            $RWdll = ([System.Environment]::ExpandEnvironmentVariables($RWfile)).Replace('\','\\')
            $RWVersion = (Get-CimInstance -ClassName Cim_DataFile -Filter "Name='$RWdll'") |
              Select-Object -Unique 'CSName', 'Version', @{Name="Status";Expression={
                if ([version]$_.Version -ge [version]"7.1.1980.0") {
                  "Installed"
                } else {
                  "Wrong Version"
                }
              }
            }
          } else {
            $RWVersion = [PSCustomObject] @{
              CSName = $ComputerName
              Version = $null
              Status = "No RewriteModule"
            }
          }
        if (($Install) -and ($RWVersion.Status -ne "Installed") -and (!$NonIIS)) {
          Write-Verbose "Installing required Rewrite Module 2.1"
          $MsiCheck = Test-Path -Path $msi
          if ((!$script:connectcheck) -and ($MsiCheck -eq $false)) {
            $global:ProgressPreference = "SilentlyContinue"
            $script:connectcheck = (Test-NetConnection -ComputerName "download.microsoft.com").PingSucceeded
            $global:ProgressPreference = "Continue"
          }
          if ($MsiCheck -eq $true) {
            $rewritehash = (Get-FileHash $msi -Algorithm SHA1).Hash
            if ($testhash -eq $rewritehash) {
              Start-Process msiexec.exe -ArgumentList "/i $msi /quiet /norestart" -Wait -WorkingDirectory $pwd | Out-Null
              $RWVersion.Version = [version]"7.1.1993.2351"
              $RWVersion.Status = "Installed"
            } else {
              Write-Error "File hash is inconsistent! It's recommended to manually check file integrity of $($msi)." -ErrorAction Continue
              Write-Warning "IIS ReWrite Module 2.1 installation was aborted on $($script:ComputerName)`n"
            }
          } elseif ($script:connectcheck -eq $true) {
            Invoke-WebRequest -Uri $rewriteurl -OutFile $msi
            $rewritehash = (Get-FileHash $msi -Algorithm SHA1).Hash
            if ($testhash -eq $rewritehash) {
              Start-Process msiexec.exe -ArgumentList "/i $msi /quiet /norestart" -Wait -WorkingDirectory $pwd | Out-Null
              $RWVersion.Version = [version]"7.1.1993.2351"
              $RWVersion.Status = "Installed"
            } else {
              Write-Error "File hash is inconsistent! It's recommended to manually check file integrity of $($msi)." -ErrorAction Continue
              Write-Warning "IIS ReWrite Module 2.1 installation was aborted on $($script:ComputerName)`n"
            }
          } else {
            Write-Error "IIS ReWrite Module 2.1 was not installed." -ErrorAction Stop
          }
          $RWcheck = $RWVersion
        }
      } elseif (($Check.Installed -eq $false) -or ($WebAdminModule -eq $false)) {
        $RWcheck = [PSCustomObject] @{
          CSName = $ComputerName
          Version = $null
          Status = "No IIS Installed"
        }
      }
    }
    catch {
      $PSCmdlet.ThrowTerminatingError($_)
    }
  }

  End {
    $script:RWStatus = $RWCheck | Select-Object @{Name='Name'; Expression={$_.CSName}}, "Version", "Status"
    Write-Output $script:RWStatus
  }
}
function Get-UCRTUpdate {
  [CmdletBinding()]
    Param (
      [Parameter(ValueFromPipeline=$true)]
      [string]$ComputerName = $env:COMPUTERNAME
    )

  Begin {
    $KBStatus = @()
  }

  Process {
    if ($script:OSSupport) {
      $OS = $script:OSSupport
      if ($OS.OSVersion -match "2012R2") {
          $KBdll = ([System.Environment]::ExpandEnvironmentVariables("%SystemRoot%\System32\ucrtbase.dll")).Replace('\','\\')
          $KBVersion = (Get-CimInstance -ClassName Cim_DataFile -Filter "Name='$KBdll'") |
          Select-Object 'CSName', 'Version', @{Name="Status";Expression={
            if ([version]$_.Version -gt [version]"10.0.10240.16389") {
              "Installed"
            } else {
              "Not Installed"
            }
          }
        }
        $KBStatus = $KBVersion
      } elseif ($OS.OSVersion -notmatch "2012R2") {
        $KBVersion = [PSCustomObject] @{
          CSName = $ComputerName
          Version = $OS.OSVersion
          Status = "Not Needed"
        }
        $KBStatus = $KBVersion
      }
  } else {
      $OSenv = Get-CimInstance -ClassName Win32_OperatingSystem -Filter "caption like '%Windows Server%'"
      if ($OSenv.Caption -match "2012 R2") {
        $KBdll = ([System.Environment]::ExpandEnvironmentVariables("%SystemRoot%\System32\ucrtbase.dll")).Replace('\','\\')
        $KBVersion = (Get-CimInstance -ClassName Cim_DataFile -Filter "Name='$KBdll'") |
          Select-Object 'CSName', 'Version', @{Name="Status";Expression={
            if ([version]$_.Version -gt [version]"10.0.10240.16389") {
              "Installed"
            } else {
              "Not Installed"
            }
          }
        }
        $KBStatus = $KBVersion
      } elseif ($OSenv.Caption -notmatch "2012R2") {
        $KBVersion = [PSCustomObject] @{
          CSName = $ComputerName
          Version = $OSenv.Caption
          Status = "Not Needed"
        }
        $KBStatus = $KBVersion
      }
    }
  }

  End {
    $script:UCRTCheck = $KBStatus | Select-Object @{Name='Name'; Expression={$_.CSName}}, "Version", "Status"
    Write-Output $script:UCRTCheck
  }
}
function Get-IISSites {
  [CmdletBinding()]
    Param (
      [Parameter(ValueFromPipeline=$true)]
      [string]$ComputerName = $env:COMPUTERNAME,
      [Parameter()]
      [switch]$RemoveDefault
    )

  Begin {
    Import-Module ServerManager
    if (Get-Module -ListAvailable | Where-Object {$_.Name -eq 'iisadministration'}) {
      Import-Module IISAdministration
      $WebAdminModule = "IISAdministration"
    } elseif (Get-Module -ListAvailable | Where-Object {$_.Name -eq 'webadministration'}) {
      Import-Module WebAdministration
      $WebAdminModule = "WebAdministration"
    }
    $SiteCheck = @()
  }
  Process {
    try {
      if ($script:VenafiFeatureCheck | Where-Object { $_.Name -eq 'Web-Server' -and $_.InstallState -eq 'Installed' }) {
        $InstCheck = [PSCustomObject] @{
          ComputerName = $ComputerName
          Installed = $true
        }
        $IISCheck = $InstCheck
      } elseif ((Get-CimInstance -ClassName Win32_OperatingSystem).caption -match "Server") {
        $IISCheck = [PSCustomObject] @{
          ComputerName = $ComputerName
          Installed = $false
        }
        $IISCheck.installed = (Get-WindowsFeature -Name Web-Server).Installed
      } else {
        Write-Error "Not Supported" -ErrorAction Stop
      }

      if ($IISCheck.Installed -eq 'True') {
        if ($WebAdminModule -eq "IISAdministration") {
          $GetSite = Get-IISSite -ErrorAction SilentlyContinue |
            Select-Object @{Name='Name'; Expression={$ComputerName}}, @{Name='Status'; Expression={
              if ($_.Name -contains "Default Web Site") {
                "Default Web Site Present"
              } else {
                "Default Web Site Removed"
              }
            }
          }
        } elseif ($WebAdminModule -eq "WebAdministration") {
          $GetSite = Get-WebSite -ErrorAction SilentlyContinue |
            Select-Object @{Name='Name'; Expression={$ComputerName}}, @{Name='Status'; Expression={
              if ($_.Name -contains "Default Web Site") {
                "Default Web Site Present"
              } else {
                "Default Web Site Removed"
              }
            }
          }
        } else {
          Write-Error "No administration tools installed!" -ErrorAction Stop
        }
        if (($RemoveDefault) -and ($GetSite.Status -eq "Default Web Site Present") -and ($WebAdminModule -eq "IISAdministration") -and (!$NonIIS)) {
          Stop-IISSite -Name 'Default Web Site' -Confirm:$false -ErrorAction SilentlyContinue
          Write-Verbose "Removing Default Web Site"
          Remove-IISSite -Name 'Default Web Site' -Confirm:$false
          $GetSite.Status = "Default Web Site Removed"
        } elseif (($RemoveDefault) -and ($GetSite.Status -eq "Default Web Site Present") -and ($WebAdminModule -eq "WebAdministration") -and (!$NonIIS)) {
          Stop-WebSite -Name 'Default Web Site' -ErrorAction SilentlyContinue
          Write-Verbose "Removing Default Web Site"
          Remove-WebSite -Name 'Default Web Site' -Confirm:$false
          $GetSite.Status = "Default Web Site Removed"
        }
        if ($null -eq $GetSite) {
          $GetSite = [PSCustomObject] @{
            Name = $ComputerName
            Status = "Default Web Site Removed"
          }
        }
        $SiteCheck = $GetSite
      } else {
        $GetSite = [PSCustomObject] @{
          Name = $ComputerName
          Status = "No IIS Installed"
        }
        $SiteCheck = $GetSite
      }
    }
    catch {
      $PSCmdlet.ThrowTerminatingError($_)
    }
  }

  End {
    $script:SiteStatus = $SiteCheck | Select-Object "Name", "Status"
    Write-Output $script:SiteStatus
  }
}
function Get-dotNET {
  [CmdletBinding()]
    Param (
      [Parameter(ValueFromPipeline=$true)]
      [string]$ComputerName = $env:COMPUTERNAME,
      [Parameter(Mandatory=$false,ValueFromPipeline=$true)]
      [switch]$Install
  )

  Begin {
    $dotNet4 = @()
    $NetVersion = @()
    $ndp48Offline = 'ndp48-x86-x64-allos-enu.exe'
    $ndp48Web = 'ndp48-web.exe'
    $ndp48WebUrl = 'https://go.microsoft.com/fwlink/?LinkId=2085155'
    $testhash = '4181398AA1FD5190155AC3A388434E5F7EA0B667','CA87B70910F131B625D140FFBFD1C232EA27AB71'
    $dotNet4Registry = 'HKLM:\SOFTWARE\Microsoft\NET Framework Setup\NDP\v4\Full'
  }

  Process {
    try {
      if ($dotNet4Registry) {
        Get-RegistryValue -RegKey $dotNet4Registry -ValueName 'Release' | Out-Null
        foreach ($item in $script:RegKeys) {
          $Release = $item.Value
          Switch ($Release) {
            378389 { [version]$NetFrameworkVersion = "4.5" }
            378675 { [version]$NetFrameworkVersion = "4.5.1" }
            378758 { [version]$NetFrameworkVersion = "4.5.1" }
            379893 { [version]$NetFrameworkVersion = "4.5.2" }
            393295 { [version]$NetFrameworkVersion = "4.6" }
            393297 { [version]$NetFrameworkVersion = "4.6" }
            394254 { [version]$NetFrameworkVersion = "4.6.1" }
            394271 { [version]$NetFrameworkVersion = "4.6.1" }
            394802 { [version]$NetFrameworkVersion = "4.6.2" }
            394806 { [version]$NetFrameworkVersion = "4.6.2" }
            460798 { [version]$NetFrameworkVersion = "4.7" }
            460805 { [version]$NetFrameworkVersion = "4.7" }
            461308 { [version]$NetFrameworkVersion = "4.7.1" }
            461310 { [version]$NetFrameworkVersion = "4.7.1" }
            461808 { [version]$NetFrameworkVersion = "4.7.2" }
            461814 { [version]$NetFrameworkVersion = "4.7.2" }
            528040 { [version]$NetFrameworkVersion = "4.8" }
            528049 { [version]$NetFrameworkVersion = "4.8" }
            528372 { [version]$NetFrameworkVersion = "4.8" }
            528449 { [version]$NetFrameworkVersion = "4.8" }
            533320 { [version]$NetFrameworkVersion = "4.8.1" }
            533325 { [version]$NetFrameworkVersion = "4.8.1" }
            Default { [version]$NetFrameworkVersion = "1.0.0" }
          }
          $dotNet4check = [PSCustomObject] @{
            Name = $ComputerName
            Version = $NetFrameworkVersion
            Reboot = 'Not Needed'
            }
          $dotNet4 = $dotNet4check
        }
      }
      if ([version]$Version -lt [version]"24.1") {
        Write-Error "Venafi Trust Protection Platform Version $($Version) is no longer officially supported`n" -ErrorAction Stop
      }
      elseif ((!$Install) -and ([version]$NetFrameworkVersion -lt "4.8")) {
        Write-Error "You do not have the .NET Framework version 4.8 installed, rerun with the install switch" -ErrorAction Continue
      }
      elseif (($Install) -and ([version]$NetFrameworkVersion -lt "4.8")) {
        $ndp48OffCheck = Test-Path -Path $ndp48Offline
        if ((!$script:connectcheck) -and ($ndp48OffCheck -eq $false)) {
          $global:ProgressPreference = "SilentlyContinue"
          $script:connectcheck = (Test-NetConnection -ComputerName "go.microsoft.com").PingSucceeded
          $global:ProgressPreference = "Continue"
        }
        if ($ndp48OffCheck -eq $true) {
          $ndp48Offhash = (Get-FileHash $ndp48Offline -Algorithm SHA1).Hash
          if ($testhash -contains $ndp48Offhash) {
            Start-Process -FilePath $ndp48Offline -ArgumentList "/norestart","/q" -Wait -WorkingDirectory $pwd | Out-Null
            Write-Warning "This installation REQUIRES a reboot."
            $dotNet4.Version = [version]"4.8"
            $dotNet4.Reboot = 'Required'
          } else {
              Write-Error "File hash is inconsistent! It's recommended to manually check file integrity of $($ndp48Offline)." -ErrorAction Continue
              Write-Warning ".Net Framework version 4.8 Offline runtime installation was aborted on $($script:ComputerName)`n"
          }
        } elseif ($script:connectcheck -eq $true) {
          Invoke-WebRequest -Uri $ndp48WebUrl -OutFile $ndp48Web
          $ndp48Webhash = (Get-FileHash $ndp48Web -Algorithm SHA1).Hash
          if ($testhash -contains $ndp48Webhash) {
            Start-Process -FilePath $ndp48Web -ArgumentList "/norestart","/q" -Wait -WorkingDirectory $pwd | Out-Null
            Write-Warning "This installation REQUIRES a reboot."
            $dotNet4.Version = [version]"4.8"
            $dotNet4.Reboot = 'Required'
          } else {
              Write-Error "File hash is inconsistent! It's recommended to manually check file integrity of $($ndp48Web)." -ErrorAction Continue
              Write-Warning ".Net Framework version 4.8 Offline runtime installation was aborted on $($script:ComputerName)`n"
          }
        } else {
          Write-Error ".Net Framework version 4.8 was not installed on $($ComputerName)`n" -ErrorAction Stop
        }
      }
      foreach ($check in $dotNet4) {
        $versioncheck = [PSCustomObject] @{
          ComputerName = $check.Name
          Framework = $check.Version
          Reboot = $check.Reboot
        }
        $NetVersion += $versioncheck
      }
    } catch {
      $PSCmdlet.ThrowTerminatingError($_)
    }
  }

  End {
    $script:DotNetCheck = $NetVersion | Select-Object "ComputerName", "Framework", "Reboot"
    Write-Output $script:DotNetCheck
  }
}
function Get-RegistryValue {
  [CmdletBinding()]
    param(
      [Parameter(Mandatory=$true,ValueFromPipeline=$true)]
      [string]$RegKey,
      [Parameter(Mandatory=$false)]
      [string[]]$ValueName
    )

  Begin {
    $Hives = @{
      HKLM = [uint32]2147483650
      HKCR = [uint32]2147483648
      HKCU = [uint32]2147483649
    }
    $parms =  @{
      Namespace ="root\default"
      ClassName = 'StdRegProv'
      Verbose = $false
    }
  }

  Process {
    $Key = ($RegKey -split ":")[1] -replace '^\\'
    [uint32]$Hive = $Hives[ ($RegKey -split ":")[0] ]
    Write-Verbose "Querying $Hive':'$Key"
    $RegTypes = @{
      1 =  @{ method = 'GetStringValue'; result = "sValue" ; type = 'REG_SZ' }
      2 =  @{ method = 'GetExpandedStringValue'; result = "sValue" ; type = 'REG_EXPAND_SZ' }
      3 =  @{ method = 'GetBinaryValue' ; result = 'uValue' ; type = 'REG_BINARY' }
      4 =  @{ method = 'GetDWORDValue'; result = 'uValue' ; type = 'REG_DWORD' }
      7 =  @{ method = 'GetMultiStringValue'; result = 'sValue' ; type = 'REG_MULTI_SZ' }
      11 = @{ method = 'GetQWORDValue'; result = 'uValue' ; type = 'REG_QWORD' }
    }
    $result = (Invoke-CimMethod -MethodName "EnumValues" @parms -Arguments @{ hDefKey = $Hive;sSubKeyName = $Key })
    $resultParms = @()
    foreach ($r in $result) {
      if ($r.sNames.Count -gt 0) {
        0..($r.sNames.Count -1) | ForEach-Object  {
          if ($ValueName -and ($ValueName -notcontains $r.sNames[$PSItem])) {
            $script:NoValue = $true
            return
          }
          $obj = Invoke-CimMethod @parms -MethodName $RegTypes[$r.Types[$PSItem]].method -Arguments @{
            hDefKey = $Hive; sSubKeyName = $key; sValueName = $r.sNames[$PSItem]
          }
          $newresult = [PSCustomObject] @{
            Method = $RegTypes[$r.Types[$PSItem]].method
            Type = $RegTypes[$r.Types[$PSItem]].type
            Key = $r.sNames[$PSItem]
            Value = $obj.($RegTypes[$r.Types[$PSItem]].result)
          }
          $resultParms += $newresult
        }
        if (($NoValue) -and (!$obj)) {
          $newresult = [PSCustomObject] @{
            Method = $null
            Type = $null
            Key = $null
            Value = "Not Present"
          }
          $resultParms += $newresult
        }
    } else {
        $newresult = [PSCustomObject] @{
          Method = $null
          Type = $null
          Key = $null
          Value = "Not Present"
        }
        $resultParms += $newresult
      }
    }
  }

  End {
    $script:RegKeys = $resultParms | Select-Object "Method", "Type", "Key", "Value"
    Write-Output $script:RegKeys
  }
}
function Get-PendingReboot {
  Param (
    [Parameter(ValueFromPipeline=$true)]
    [string]$ComputerName = $env:COMPUTERNAME
  )

  Begin {
    $CBSRebootPendingKey = 'HKLM:Software\Microsoft\Windows\CurrentVersion\Component Based Servicing\RebootPending'
    $CBSRebootInProgressKey = 'HKLM:\Software\Microsoft\Windows\CurrentVersion\Component Based Servicing\RebootInProgress'
    $CBSPackagesPendingKey = 'HKLM:Software\Microsoft\Windows\CurrentVersion\Component Based Servicing\PackagesPending'
    $WindowsUpdateRebootRequiredKey = 'HKLM:SOFTWARE\Microsoft\Windows\CurrentVersion\WindowsUpdate\Auto Update\RebootRequired'
    $WindowsUpdatePostRebootReportingdKey =  'HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\WindowsUpdate\Auto Update\PostRebootReporting'
    $FileRenamePendingKey = 'HKLM:SYSTEM\CurrentControlSet\Control\Session Manager'
    $RebootPending = @()
  }

  Process {
    #CBSRebootPending - The Key will not exist unless there is a pending operation.
    if (Get-Item -Path $CBSRebootPendingKey -ErrorAction Ignore) {
      $CBSRUpdate = $true
    } else {
      $CBSRUpdate = $false
    }

    #CBSRebootInProgress - The Key will not exist unless there is a pending operation.
    if (Get-Item -Path $CBSRebootInProgressKey -ErrorAction Ignore) {
      $CBSIUpdate = $true
    } else {
      $CBSIUpdate = $false
    }

    #CBSPackagesPending - The Key will not exist unless there is a pending operation.
    if (Get-Item -Path $CBSPackagesPendingKey -ErrorAction Ignore) {
      $CBSPUpdate = $true
    } else {
      $CBSPUpdate = $false
    }

    #WindowsUpdateRebootRequired - The Key will not exist unless there is a pending operation.
    if (Get-Item -Path $WindowsUpdateRebootRequiredKey -ErrorAction Ignore) {
      $WinRUpdate = $true
    } else {
      $WinRUpdate = $false
    }

    #WindowsUpdatePostRebootReporting - The Key will not exist unless there is a pending operation.
    if (Get-Item -Path $WindowsUpdatePostRebootReportingdKey -ErrorAction Ignore) {
      $WinPUpdate = $true
    } else {
      $WinPUpdate = $false
    }

    #PendingFileRenameOperations - The Key will not exist unless there is a pending operation.
    Get-RegistryValue -RegKey $FileRenamePendingKey -ValueName 'PendingFileRenameOperations' | Out-Null
    $FileRenamecheck1 = @()
    $FileRenamecheck1 = $script:RegKeys
    if ($FileRenamecheck1.Value -ne "Not Present") {
      $FileUpdate1 = $true
    } else {
      $FileUpdate1 = $false
    }

    #PendingFileRenameOperations2 - The Key will not exist unless there is a pending operation.
    Get-RegistryValue -RegKey $FileRenamePendingKey -ValueName 'PendingFileRenameOperations2' | Out-Null
    $FileRenamecheck2 = @()
    $FileRenamecheck2 = $script:RegKeys
    if ($FileRenamecheck2.Value -ne "Not Present") {
      $FileUpdate2 = $true
    } else {
      $FileUpdate2 = $false
    }

    $RebootCheck = [PSCustomObject] @{
      CBSRebootPending = $CBSRUpdate
      CBSRebootInProgress = $CBSIUpdate
      CBSPackagesPending = $CBSPUpdate
      WindowsUpdateRebootRequired = $WinRUpdate
      WindowsUpdatePostRebootReporting = $WinPUpdate
      PendingFileRename1 = $FileUpdate1
      PendingFileRename2 = $FileUpdate2
    }
    $RebootPending = $RebootCheck
}

  End {
    if ($RebootPending | Where-Object { $_.CBSRebootPending -eq $true -or $_.CBSRebootInProgress -eq $true -or $_.CBSPackagesPending -eq $true -or
      $_.WindowsUpdateRebootRequired -eq $true -or $_.WindowsUpdatePostRebootReporting -eq $true -or
      $_.PendingFileRename1 -eq $true -or $_.PendingFileRename2 -eq $true }) {
        $script:Reboot = "Reboot check on $($ComputerName) found reboot is needed"
    } else {
      $script:Reboot = "Reboot check on $($ComputerName) found reboot is not needed"
    }
    Write-Output $script:Reboot
  }
}

function Get-VCRedist {
  [CmdletBinding()]
  param (
    [Parameter(Mandatory=$false)]
    [switch]$Install
  )

  begin {
    $x86Url = 'https://download.visualstudio.microsoft.com/download/pr/7ebf5fdb-36dc-4145-b0a0-90d3d5990a61/0C09F2611660441084CE0DF425C51C11E147E6447963C3690F97E0B25C55ED64/VC_redist.x86.exe'
    $x64Url = 'https://download.visualstudio.microsoft.com/download/pr/7ebf5fdb-36dc-4145-b0a0-90d3d5990a61/CC0FF0EB1DC3F5188AE6300FAEF32BF5BEEBA4BDD6E8E445A9184072096B713B/VC_redist.x64.exe'
    $regKey = 'HKLM:SOFTWARE\Wow6432Node\Microsoft\VisualStudio\14.0\VC\Runtimes'
    $testhash = 'E7267C1BDF9237C0B4A28CF027C382B97AA909934F84F1C92D3FB9F04173B33E','8995548DFFFCDE7C49987029C764355612BA6850EE09A7B6F0FDDC85BDC5C280'
  }

  process {
    # Check if the x86 and x64 redistributables are installed
    $x86Installed = Get-ItemProperty -Path $($regKey + "\x86") -ErrorAction SilentlyContinue
    $x64Installed = Get-ItemProperty $($regKey + "\x64") -ErrorAction SilentlyContinue
    $vcRedistCheck = [PSCustomObject]@{
      Name = $ComputerName
      x86Install = 'Not Installed'
      x64Install = 'Not Installed'
      Reboot = 'Not Needed'
    }

    if (($x86Installed.Major -eq 14 -and $x86Installed.Minor -ge 30) -and ($x64Installed.Major -eq 14 -and $x64Installed.Minor -ge 30)) {
      $vcRedistCheck.x86Install = 'Installed'
      $vcRedistCheck.x64Install = 'Installed'
    } elseif ($Install) {
      $x86File = 'vc_redist.x86.exe'
      $x86Check = Test-Path -Path $x86File
      $x64File = 'vc_redist.x64.exe'
      $x64Check = Test-Path -Path $x64File
      if ((!$script:connectcheck) -and (($x86Check -eq $false) -or ($x64Check -eq $false))) {
        $global:ProgressPreference = "SilentlyContinue"
        $script:connectcheck = (Test-NetConnection -ComputerName "aka.ms").PingSucceeded
        $global:ProgressPreference = "Continue"
      }
      if (($x86Check -eq $true) -or ($x64Check -eq $true)){
        if ($x86Check -eq $true) {
          $x86hash = (Get-FileHash $x86File -Algorithm SHA256).Hash
          if ($testhash -contains $x86hash) {
            Start-Process -FilePath $x86File -ArgumentList "/install","/quiet","/norestart" -Wait -WorkingDirectory $pwd | Out-Null
            $vcRedistCheck.x86Install = 'Installed'
            $vcRedistCheck.Reboot = 'Required'
          } else {
            Write-Error "File hash is inconsistent! It's recommended to manually check file integrity of $($x86File)." -ErrorAction Continue
            Write-Warning "Visual Studio C++ Redistributable x64 installation was aborted on $($script:ComputerName)`n"
          }
        }
        if ($x64Check -eq $true) {
          $x64hash = (Get-FileHash $x64File -Algorithm SHA256).Hash
          if ($testhash -contains $x64hash) {
            Start-Process -FilePath $x64File -ArgumentList "/install","/quiet","/norestart" -Wait -WorkingDirectory $pwd | Out-Null
            $vcRedistCheck.x64Install = 'Installed'
            $vcRedistCheck.Reboot = 'Required'
          } else {
            Write-Error "File hash is inconsistent! It's recommended to manually check file integrity of $($x64File)." -ErrorAction Continue
            Write-Warning "Visual Studio C++ Redistributable x64 installation was aborted on $($script:ComputerName)`n"
          }
        }
        Write-Warning "This installation REQUIRES a reboot"
      } elseif ($script:connectcheck -eq $true) {
        Invoke-WebRequest -Uri $x86Url -OutFile $x86File
        Invoke-WebRequest -Uri $x64Url -OutFile $x64File
        $x86hash = (Get-FileHash $x86File -Algorithm SHA256).Hash
        if ($testhash -contains $x86hash) {
          Start-Process $x86File -ArgumentList "/install","/quiet","/norestart" -Wait -WorkingDirectory $pwd | Out-Null
          $vcRedistCheck.x86Install = 'Installed'
          $vcRedistCheck.Reboot = 'Required'
        } else {
          Write-Error "File hash is inconsistent! It's recommended to manually check file integrity of $($x86File)." -ErrorAction Continue
          Write-Warning "Visual Studio C++ Redistributable x64 installation was aborted on $($script:ComputerName)`n"
        }
        $x64hash = (Get-FileHash $x64File -Algorithm SHA256).Hash
        if ($testhash -contains $x64hash) {
          Start-Process $x64File -ArgumentList "/install","/quiet","/norestart" -Wait -WorkingDirectory $pwd | Out-Null
          $vcRedistCheck.x64Install = 'Installed'
          $vcRedistCheck.Reboot = 'Required'
        } else {
          Write-Error "File hash is inconsistent! It's recommended to manually check file integrity of $($x64File)." -ErrorAction Continue
          Write-Warning "Visual Studio C++ Redistributable x64 installation was aborted on $($script:ComputerName)`n"
        }
        Write-Warning "This installation REQUIRES a reboot"
      } else {
        Write-Error "Visual Studio C++ Redistributable x86 and/or x64 are not installed on $($ComputerName)`n"
      }
    }
  }

  end {
    $Script:RedistCheck = $vcRedistCheck | Select-Object "ComputerName", "x86Install", "x64Install", "Reboot"
    Write-Output $Script:RedistCheck
  }
}

function Get-WebView2 {
  [CmdletBinding()]
  param (
    [Parameter(Mandatory=$false)]
    [switch]$Install
  )

  begin {
    $WebView2Url = 'https://go.microsoft.com/fwlink/p/?LinkId=2124703'
    $MachineRegKey = 'HKLM:SOFTWARE\WOW6432Node\Microsoft\EdgeUpdate\Clients\{F3017226-FE2A-4295-8BDF-00C3A9A7E4C5}'
    $UserRegKey = 'HKCU:Software\Microsoft\EdgeUpdate\Clients\{F3017226-FE2A-4295-8BDF-00C3A9A7E4C5}'
    $testhash = 'D75E4FB20D4E8AB50AB77D43C139AA0F654ECCA9C504552761EFB435917A01E5','B7C70940251D4DC7A58C831490733615F9A94D3AF923AC67E8E922995F76418F'
    $StandAlone = "MicrosoftEdgeWebView2RuntimeInstallerX64.exe"
    $Bootstrap = "MicrosoftEdgeWebview2Setup.exe"
  }

  process {
    # Check for Microsoft Edge WebView2. The Key will not exist unless it is installed
    Get-RegistryValue -RegKey $MachineRegKey -ValueName 'pv' | Out-Null
    $MachineCheck = @()
    $MachineCheck = $script:RegKeys
    if (($MachineCheck.Value -eq "0.0.0.0") -or ([string]::IsNullOrEmpty($MachineCheck.Value)) -or ($MachineCheck.Value -eq "Not Present")) {
      $MachineUpdate = $false
    } else {
      $MachineUpdate = $true
    }
    Get-RegistryValue -RegKey $UserRegKey -ValueName 'pv' | Out-Null
    $UserCheck = @()
    $UserCheck = $script:RegKeys
    if (($UserCheck.Value -eq "0.0.0.0") -or ([string]::IsNullOrEmpty($UserCheck.Value)) -or ($UserCheck.Value -eq "Not Present")) {
      $UserUpdate = $false
    } else {
      $UserUpdate = $true
    }
    $webView2Check = [PSCustomObject]@{
      Name = $ComputerName
      MachineInstall = 'Not Installed'
      UserInstall = 'Not Installed'
    }

    if ($MachineUpdate -eq $true) {
      $webView2Check.MachineInstall = 'Installed'
    } elseif ($UserUpdate -eq $true) {
      $webView2Check.UserInstall = 'Installed'
    } elseif ($Install) {
      $StandAloneCheck = Test-Path -Path $StandAlone
      if ((!$script:connectcheck) -and ($StandAloneCheck -eq $false)) {
        $global:ProgressPreference = "SilentlyContinue"
        $script:connectcheck = (Test-NetConnection -ComputerName "go.microsoft.com").PingSucceeded
        $global:ProgressPreference = "Continue"
      }
      if ($StandAloneCheck -eq $true) {
        $SAhash = (Get-FileHash $StandAlone -Algorithm SHA256).Hash
        if ($testhash -contains $SAhash) {
          Start-Process -FilePath $StandAlone -ArgumentList "/silent","/install" -Wait -WorkingDirectory $pwd | Out-Null
          $webView2Check.MachineInstall = 'Installed'
        } else {
            Write-Error "File hash is inconsistent! It's recommended to manually check file integrity of $($StandAlone)." -ErrorAction Continue
            Write-Warning "Microsoft Edge WebView2 Runtime installation was aborted on $($script:ComputerName)`n"
        }
      } elseif ($script:connectcheck -eq $true) {
        Invoke-WebRequest -Uri $WebView2Url -OutFile $Bootstrap
        $Boothash = (Get-FileHash $Bootstrap -Algorithm SHA256).Hash
        if ($testhash -contains $Boothash) {
          Start-Process -FilePath $Bootstrap -ArgumentList "/silent","/install" -Wait -WorkingDirectory $pwd | Out-Null
          $webView2Check.MachineInstall = 'Installed'
        } else {
            Write-Error "File hash is inconsistent! It's recommended to manually check file integrity of $($Bootstrap)." -ErrorAction Continue
            Write-Warning "Microsoft Edge WebView2 Runtime installation was aborted on $($script:ComputerName)`n"
        }
      } else {
        Write-Error "Microsoft Edge WebView2 Runtime was not installed on $($script:ComputerName)`n" -ErrorAction Stop
      }
    }
  }

  end {
    $Script:EdgeCheck = $webView2Check | Select-Object "ComputerName", "MachineInstall", "UserInstall"
    Write-Output $Script:EdgeCheck
  }

}

#########################################################################################
# Main code to run checks
#########################################################################################
try {
  $Supported = Get-OSSupported
  $UCRTUpdate = Get-UCRTUpdate
  if ([version]$Version -ge [version]"25.3") {
    $WebView2 = Get-WebView2 -Install:$Install
  }
  if (($NonIIS.IsPresent) -and ($Install.IsPresent)) {
    $Features = Get-Features -NonIIS -Install
    $Rewrite = "Non IIS install requested. Not installing URL Rewrite module."
  }
  elseif ($Install.IsPresent) {
    $Features = Get-Features -Install
    $Rewrite = Get-Rewrite -Install
  }
  elseif ($NonIIS.IsPresent) {
    $Features = Get-Features -NonIIS
    $Rewrite = "Non IIS install requested. Not installing URL Rewrite module."
  }
  else {
    $Features = Get-Features
    $Rewrite = Get-Rewrite
  }
  if (($NonIIS.IsPresent) -and ($RemoveDefaultIIS.IsPresent)) {
    $IISCheck = "Non IIS install requested. No IIS sites to remove."
    }
  elseif ($NonIIS.IsPresent) {
    $IISCheck = "Non IIS install requested. No IIS sites to remove."
  }
  elseif ($RemoveDefaultIIS.IsPresent) {
    $IISCheck = Get-IISSites -RemoveDefault
  }
  else {
    $IISCheck = Get-IISSites
  }
  $DotNet = Get-dotNET -Install:$Install
  if ([version]$Version -ge [version]"24.1") {
      $VCRedist = Get-VCRedist -Install:$Install
  }
  $RebootTest = Get-PendingReboot
  # ----------------------------------------
  #       END OF RUN TESTS
  # ----------------------------------------
  $Results = [PSCustomObject] @{
    OSSupported = $Supported
    FeatureCheck = $Features
    DotNetCheck = $DotNet
    VCRedistCheck = $VCRedist
    UCRTCheck = $UCRTUpdate
    RewriteCheck = $Rewrite
    WebView2Check = $WebView2
    IISCheck = $IISCheck
    Reboot = $RebootTest
  }
  return $Results
} catch {
  $PSCmdlet.ThrowTerminatingError($_)
} finally {
  Get-Module | Where-Object { $_.Name -in @('ActiveDirectory', 'WebAdministration', 'IISAdministration', 'ServerManager') } | Remove-Module -Force
}
