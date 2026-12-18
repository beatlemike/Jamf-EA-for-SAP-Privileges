#!/bin/zsh --no-rcs

####################################################################################################
#
# Privileges Status EA
#
####################################################################################################
#
# Description
#
#   Jamf Pro Extension Attribute that reports SAP Privileges system extension status using
#   PrivilegesCLI -e status. Returns Enabled, Enabled (Managed), Disabled, or Not Installed.
#
####################################################################################################
#
# HISTORY
#
#   Version 1.0.0, 12.17.2026, Mike Fredette (@beatlemike)
#
####################################################################################################

####################################################################################################
#
# Do The Thing
#
####################################################################################################

cli_path="/Applications/Privileges.app/Contents/MacOS/PrivilegesCLI"

# Bail out early if Privileges isn't installed
if [[ ! -x "$cli_path" ]]; then
    echo "<result>Not Installed</result>"
    exit 0
fi

# Checks PrivilegesCLI output and sets Enabled, Enabled (Managed), or Disabled
cli_output=$("$cli_path" -e status 2>&1)
if [[ "$cli_output" == "System extension is enabled (managed)" ]]; then
    result="Enabled (Managed)"
elif [[ "$cli_output" == "System extension is enabled" ]]; then
    result="Enabled"
else
    result="Disabled"
fi

####################################################################################################
#
# Exit
#
####################################################################################################

echo "<result>${result}</result>"
