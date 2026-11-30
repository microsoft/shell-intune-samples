#!/bin/zsh
# Copyright (c) Microsoft Corporation.
# Licensed under the MIT License.
#set -x

###############################################################################################
##
## Script to uninstall Microsoft 365 Copilot and Microsoft 365 Copilot Shim
##
###############################################################################################

## Scripts are not supported under any Microsoft standard support program or service. The scripts are provided AS IS without warranty of any kind.
## Microsoft disclaims all implied warranties including, without limitation, any implied warranties of merchantability or of fitness for a
## particular purpose. The entire risk arising out of the use or performance of the scripts and documentation remains with you. In no event shall
## Microsoft, its authors, or anyone else involved in the creation, production, or delivery of the scripts be liable for any damages whatsoever
## (including, without limitation, damages for loss of business profits, business interruption, loss of business information, or other pecuniary
## loss) arising out of the use of or inability to use the sample scripts or documentation, even if Microsoft has been advised of the possibility
## of such damages.
## Feedback: neiljohn@microsoft.com

# Define variables
appname="UninstallMicrosoft365Copilot"                          # The name of our script deployment as "app"
logandmetadir="/Library/Logs/Microsoft/IntuneScripts/$appname"  # The location of our logs and last updated data
microsoft365copilot="Microsoft 365 Copilot.app"                 # Installation location of Microsoft 365 Copilot -app
microsoft365copilotshim="Microsoft 365 Copilot Shim.app"        # Application name of Microsoft 365 Copilot Shim
log="$logandmetadir/$appname.log"                               # The location of the script log file
abmcheck=false                                                  # Run this script if this device is ABM managed

# Check if the script is running as root
if [[ $EUID -ne 0 ]]; then
    echo "$(date) | This script must run as root."
    exit 1
fi

# Check if the log directory has been created
if [ -d "$logandmetadir" ]; then
    # Already created
    echo "$(date) | Log directory already exists - $logandmetadir"
else
    # Creating Metadirectory
    echo "$(date) | Creating log directory - $logandmetadir"
    mkdir -p "$logandmetadir" || exit 1
fi

# Uninstall Microsoft 365 Copilot or Microsoft 365 Copilot Shim
UninstallMicrosoft365Copilot() {
    local apppath="$1"
    echo "$(date) | Uninstalling $apppath..."
    if /bin/rm -rf "$apppath" && [[ ! -e "$apppath" && ! -L "$apppath" ]]; then
        echo "$(date) | $apppath has been uninstalled."
        return 0
    else
        echo "$(date) | ERROR: Failed to uninstall $apppath."
        return 1
    fi
}

# Inform if there is no Microsoft 365 Copilot installation
NoMicrosoft365CopilotInstallation() {
    echo "$(date) | There is no Microsoft 365 Copilot or Microsoft 365 Copilot Shim installation in the checked locations."
}

# Start logging
exec &> >(tee -a "$log")

# Begin Script Body
echo ""
echo "##############################################################"
echo "# $(date) | Starting running of script $appname"
echo "############################################################"
echo ""

# Is this a ABM DEP device?
if [ "$abmcheck" = true ]; then
  echo "$(date) | Checking MDM Profile Type"
  profiles status -type enrollment | grep "Enrolled via DEP: Yes"
  if [[ ! $? == 0 ]]; then
    echo "$(date) | This device is not ABM managed"
    exit 0;
  else
    echo "$(date) | Device is ABM Managed"
  fi
fi

# Run functions

# Check system and user Applications folders
appdirs=("/Applications")
for userhome in /Users/*(N/); do
    if [[ -d "$userhome/Applications" ]]; then
        appdirs+=("$userhome/Applications")
    fi
done

# Uninstall both Microsoft 365 Copilot applications if they exist
found=0
failures=0
for appdir in "${appdirs[@]}"; do
    for appname_to_remove in "$microsoft365copilot" "$microsoft365copilotshim"; do
        apppath="$appdir/$appname_to_remove"
        if [[ -e "$apppath" || -L "$apppath" ]]; then
            found=$((found + 1))
            UninstallMicrosoft365Copilot "$apppath" || failures=$((failures + 1))
        fi
    done
done

# Inform if neither application was found
if [[ $found -eq 0 ]]; then
    NoMicrosoft365CopilotInstallation
fi

# Closing script
echo "$(date) | Done. Closing script..."
if [[ $failures -gt 0 ]]; then
    echo "$(date) | ERROR: $failures application removal(s) failed."
    exit 1
fi
exit 0