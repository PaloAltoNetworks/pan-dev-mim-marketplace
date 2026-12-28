# Certificate Manager - Self-Hosted Prerequisite Scripts

## Included Files

| FileName | Type | Description |
| --- | --- | --- |
| `Venafi-PreReq-Check.ps1` | PowerShell Script | Interactive check and installation of prerequisites |
| `Venafi-PreReq-Auto.ps1` | PowerShell Script | Scripted check and installation of prerequisites |
| `UserRights.psm1` | PowerShell Module | Module used to check user settings on Windows (created byTony Pombo) |

## Venafi PreReq Check

This script is designed to check for the following prerequisites before installing the Cyberark Trust Protection Foundation;

1. Microsoft Windows Server 2016, 2019, 2022, or 2025
1. The .NET Framework 4.8 or 4.8.1 (Required with and after TPP version 23.3)
1. Universal C Runtime Update only on 2012R2 (Upgrades only)
1. TPP Required Server Roles & Features
1. Microsoft URL Rewrite Module 2.1
1. Powershell version is = 5.1
1. Connect to SQL server with DBO Account to gather infomation about Cyberark Trust Protection Foundation DB, roles and availability groups
1. If server requires a reboot
1. If DB Owner and Operational accounts are configured for Log on as a Service or Batch Job and Operational account is a local administrator
1. Visual Studio C++ Redistributable 2015-2022 (x64 & x86) - Required for TPP version 24.1 or later
1. Microsoft Edge WebView2 Runtime - Required for TPP version 25.3 or later

***NOTE*** The 'Version' parameter is now required to run the script. Example `-Version 25.3`

There is an optional parameter `Install` that will install  the following;

1. All missing Roles and Features.
1. If .NET is an insufficient version, .NET Framework 4.8. Offline installs will look for the files in the current directory location.
1. Visual Studio C++ Redistributable 2015-2022 (x64 & x86). Offline installs will look for the files in the current directory location.
1. URL Rewrite Module for IIS v2.1. Offline installs will look for the files in the current directory location.
1. Microsoft Edge WebView2 Runtime. Offline installs will look for the files in the current directory location.
1. If used with `Rights` parameter set, installs **RSAT-AD-PowerShell** to check for local administrators.

There is an optional parameter `RemoveDefaultIIS` that will check for and remove the IIS *Default Web Site*.

Checking the SQL connection:
This uses the PS module **dbatools** which will be downloaded from the PS Gallery if not installed.
If there is no internet connection to the PS Gallery, the script will stop. To avoid this, preinstall DBA Tools manually.

1. When not using any of the `SQL` or `SQLOnly` parameter set, the script will not check the SQL server connection.
2. The parameter `SQLOnly` only runs SQL checks and no other prerequisite tests.
3. Alternatively, using any other `SQL` parameter set parameters adds SQL Checks to the other checks.
4. SQL Checks do ***NOT*** require the *sysadmin* role on SQL, only the *db_owner* role. The script will automatically check the connection and SQL credential.
5. The parameters `SQLFQDN` (SQL server name) and `Database` (database name) are mandatory if using the `SQL` or `SQLOnly` parameter sets.
6. The SQL authentication account must use the `username@domain.com` format for Winauth or `username` format for SQLauth.
7. The SQL port and/or instance information will be automatically discovered by scanning the SQL server in the same way that SSMS does.

Checking local system rights:
This uses the PS Module **UserRights** which must exist in the same directory as this script (*UserRights.psm1*).
There must be two account names supplied as an array. For example `-Accounts 'DBOAcct','OpAcct'`

1. The parameter `Accounts` is mandatory for the `Rights` parameter set.
2. Checks for the ActiveDirectory module and if used with the `Install` parameter will install **RSAT-AD-PowerShell**.
3. Checks the local **Administrators** group and AD for each account supplied with the `Accounts` parameter.
4. Prompts as to which of the two accounts is the *DB Owner* or *Operational* account
5. Matches each account supplied with the `Accounts` parameter to *Log on as a Service* or *Log on as a Batch Job*.
6. When used with optional parameter `AddAccounts`, adds each account to either *Log on as a Service* or *Log on as a Batch Job*.

See the [Windows permissions for database service accounts](https://docs.venafi.com/Docs/current/TopNav/Content/Install/r-install-windows-auth-requirements-tpp.php) page for details on these accounts.

### Venafi PreReq Check Parameters

**PARAMETER SQLOnly**
  (Required) SQLOnly parameter set
  Only run SQL checks. Installs DBA tools if missing.

**PARAMETER SQLFQDN**
  (Required) SQL & SQLOnly parameter set
  FQDN of the SQL server.

**PARAMETER Database**
  (Required) SQL & SQLOnly parameter set
  Database name on the SQL server.

**PARAMETER Install**
  (Optional) If feature is not installed, install it and all applicable management tools.
  Will also download & install items if missing. Also installs AD tools for Rights parameter set.

**PARAMETER NonIIS**
  (Optional) Only install non-IIS features required by the Cyberark Trust Protection Foundation installer. Allows for a box without IIS.
  Can be combined with the install switch. If used 'Default Web Site' is not removed.

**PARAMETER Accounts**
  (Required) Rights parameter set
  Name(s) of accounts to check for *Log on as a Service* and *Log on as a Batch Job*.
  This must be two accounts (e.g. 'DBOAcct','OpAcct') and can be `Accountname` or `DOMAIN\AccountName` or `AccountName@domain.com`.
  The domain will be stripped by the script.

**PARAMETER AddAccounts**
  (Optional) Rights parameter set
  Adds each of the above accounts to *Log on as a Service* and *Log on as a Batch Job*.
  Will prompt as to if the account is DB Owner, or Operational Account. Adds Operational to local Administrators if missing.

**PARAMETER Version**
  (Required) The version number of TPP that is to be installed. Used for checking packages and .NET Framework version.

**PARAMETER RemoveDefaultIIS**
  (Optional) Remove IIS "Default Web Site" as recommended by Cyberark best practices.
  Can be combined with the install switch.

### Venafi PreReq Check Parameter Sets

Venafi-PreReq-Check.ps1 `-Version <version>` `[-Install]` `[-RemoveDefaultIIS]` `[<CommonParameters>]`

Venafi-PreReq-Check.ps1 `-Version <version>` `[-Install]` `[-NonIIS]` `[<CommonParameters>]`

Venafi-PreReq-Check.ps1 `-Version <version>` `-SQLOnly` `-SQLFQDN <string>` `-Database <string>` `[<CommonParameters>]`

Venafi-PreReq-Check.ps1 `-Version <version>` `-SQLFQDN <string>` `-Database <string>` `[-Install]` `[-NonIIS]` `[-RemoveDefaultIIS]` `[<CommonParameters>]`

Venafi-PreReq-Check.ps1 `-Version <version>` `-Accounts <string[]>` `[-Install]` `[-NonIIS]` `[-AddAccounts]` `[-RemoveDefaultIIS]` `[<CommonParameters>]`

## Venafi PreReq Auto

The auto version of the script included here is built to be used by another script and so does not require any interaction with the end user to run.
It does not include any SQL checks and is slimmed down to only gather information about the prerequisties and send them back as a PSCustomObject.

This script is designed to check for the following prerequisites before installing the Cyberark Trust Protection Foundation;

1. Microsoft Windows Server 2016, 2019, 2022, or 2025
2. .NET Framework 4.8 or 4.8.1 (Required with and after TPP version 23.3)
3. Universal C Runtime Update only on 2012R2 (Upgrades only)
4. TPP Required Server Roles & Features
5. Microsoft URL Rewrite Module 2.1
6. Powershell version is <= 5.1
7. If IIS Default Web Site has been removed
8. If server requires a reboot
9. Visual Studio C++ Redistributable 2015-2022 (x64 & x86) - Required for TPP version 24.1 or later
10. Microsoft Edge WebView2 Runtime - Required for TPP version 25.3 or later

***NOTE*** The 'Version' parameter is now required to run the script. Example `-Version 25.3`

There is an optional parameter `Install` that will install  the following;

1. All missing Roles and Features.
2. If .NET is an insufficient version, .NET Framework 4.8. Offline installs will look for the files in the current directory location.
3. Visual Studio C++ Redistributable 2015-2022 (x64 & x86). Offline installs will look for the files in the current directory location.
4. URL Rewrite Module for IIS v2.1. Offline installs will look for the files in the current directory location.
5. Microsoft Edge WebView2 Runtime. Offline installs will look for the files in the current directory location.

There is an optional parameter `RemoveDefaultIIS` that will check for and remove the IIS *Default Web Site*.

### Venafi PreReq Auto Parameters

**PARAMETER Version**
  (Required) The version number of TPP that is to be installed. Used for checking packages and .NET Framework version.

**PARAMETER Install**
  (Optional) If feature is not installed, install it and all applicable management tools.
  Will also download & install items if missing. Also installs AD tools for Rights parameter set.

**PARAMETER NonIIS**
  (Optional) Only install non-IIS features required by the Cyberark Trust Protection Foundation installer. Allows for a box without IIS.
  Can be combined with the install switch. If used 'Default Web Site' is not removed.

**PARAMETER RemoveDefaultIIS**
  (Optional) Remove IIS "Default Web Site" as recommended by Cyberark best practices.
  Can be combined with the install switch.

### Venafi PreReq Auto Parameter Sets

Venafi-PreReq-Auto.ps1 `-Version <version>` `[-Install]` `[-RemoveDefaultIIS]` `[<CommonParameters>]`

Venafi-PreReq-Auto.ps1 `-Version <version>` `[-Install]` `[-NonIIS]` `[<CommonParameters>]`
