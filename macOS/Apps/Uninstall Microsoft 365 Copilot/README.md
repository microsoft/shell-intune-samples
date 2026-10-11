# Uninstall Microsoft 365 Copilot
Here is example script that will uninstall following Copilot applications:

- Microsoft 365 Copilot
- Microsoft 365 Copilot Shim

It performs the following actions:
1. **Checks administrator privileges** – Ensures the script runs with root permissions.
2. **Creates log files** – Records execution details and results for troubleshooting.
3. **Checks device enrollment (optional)** – If `abmcheck=true`, verifies whether the Mac was enrolled through Automated Device Enrollment (ADE/DEP).
4. **Searches for Copilot applications** – Checks the system-wide `/Applications` folder and **all users' Applications folders** (`/Users/<username>/Applications`), ensuring that Copilot installations across different user accounts are detected.
5. **Removes applications** – Attempts to delete:
   - Microsoft 365 Copilot.app
   - Microsoft 365 Copilot Shim.app
6. **Reports results** – Logs successful removals or errors.

> [!IMPORTANT]  
> If you want to deploy this script only to Mac devices enrolled through Apple Business Manager (ABM) using Automated Device Enrollment (ADE, formerly known as DEP), make sure the following variable from line number 25 is set before deployment:<br>
> `abmcheck=true`<br>
> When enabled, the script checks whether the device was enrolled through ADE and skips the uninstallation if the check fails.

> [!NOTE]  
> The script does not remove Copilot features integrated into Word, Excel, Outlook, or other Microsoft 365 applications.

### Script Settings

- Run script as signed-in user : No
- Hide script notifications on devices : Yes
- Script frequency : Every 1 day
- Number of times to retry if script fails : 3

### Log File

The log file will output to ***/Library/Logs/Microsoft/IntuneScripts/UninstallMicrosoft365Copilot/UninstallMicrosoft365Copilot.log*** by default. Exit status is either 0 or 1. To gather this log with Intune remotely take a look at  [Troubleshoot macOS shell script policies using log collection](https://docs.microsoft.com/en-us/mem/intune/apps/macos-shell-scripts#troubleshoot-macos-shell-script-policies-using-log-collection)

```
##############################################################
# Sun Oct 11 17:22:00 EEST 2026 | Starting running of script UninstallMicrosoft365Copilot
##############################################################

Sun Oct 11 17:22:00 EEST 2026 | Uninstalling /Applications/Microsoft 365 Copilot.app...
Sun Oct 11 17:22:01 EEST 2026 | /Applications/Microsoft 365 Copilot.app has been uninstalled.
Sun Oct 11 17:22:01 EEST 2026 | Uninstalling /Applications/Microsoft 365 Copilot Shim.app...
Sun Oct 11 17:22:02 EEST 2026 | /Applications/Microsoft 365 Copilot Shim.app has been uninstalled.
Sun Oct 11 17:22:02 EEST 2026 | Done. Closing script...
```