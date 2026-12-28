# Certificate Manager - Self-Hosted Prerequisite Scripts

When installing or upgrading Trust Protection Foundation 25.x on a Windows Server 2016 - 2025 host it is useful to be able to verify all of the prerequisites are installed before proceeding. These scripts run those checks and optionally installs missing components. There are also optional checks for the SQL connection, that accounts used for the DB accounts are properly configured and to remove the 'Default' IIS Website.

**Value Highlights**

- **Ensure all prerequisites are present**: runs checks of all required prerequisites for the verion of TPF being installed.
- **Check database and local system account configuration**: Validates administrator and SQL accounts are properly configured on the host.
- **Install prerequisites if they are missing**: if prerequisites are missing can either install from the current directory or download and install.
- **Save time**: remove manual installations and downloads.

**How it Works**

There are two main scripts, one is interactive and the other designed to be run by an automation script. The script runs in PowerShell 5.1 and checks all components using local
Windows Server commands. It can install missing MSIs that have been obtained from Microsoft and validate that the SQL server is properly configured before the Trust Protection Foundation 25.x installer is run. Note use the UpgradeReadiness tool for 26.x and above (part of the 26.2 zip file).

**Solution Components**

- Certificate Manager, Self-Hosted
- The target system and the versions it supports

**Certificate Manager, Self-Hosted is the product formerly known as Venafi Trust Protection Platform**
