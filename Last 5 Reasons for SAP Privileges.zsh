#!/bin/zsh --no-rcs

####################################################################################################
#
# Last 5 Reasons for SAP Privileges
#
####################################################################################################
#
# Description
#
#   Returns the last 5 admin elevation reasons logged by the SAP Privileges daemon. New reasons
#   are saved to a local log so they survive macOS unified log cleanup.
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

reasons_dir="/Library/Logs/ORG"
reasons_log="${reasons_dir}/SAP_Privileges_Reasons.log"

# Make sure the saved reasons log exists
/bin/mkdir -p "$reasons_dir"
/usr/bin/touch "$reasons_log"

log_output=$(/usr/bin/log show --style syslog --predicate 'process == "PrivilegesDaemon" && eventMessage CONTAINS "SAPCorp:"' --info | /usr/bin/grep -i "privileges for the following reason")

# Extract, tab-separate, filter blanks
new_reasons=$(echo "$log_output" | /usr/bin/sed -E \
  's/^([0-9-]+ [0-9]{2}:[0-9]{2}:[0-9]{2})\.[0-9]+[+-][0-9]+.*SAPCorp:[[:space:]]*User ([^ ]+) now has administrator privileges for the following reason: "(.*)"$/\1\t\2\t\3/' \
  | /usr/bin/grep -v '^$')

# Save any reasons not already in the saved reasons log
while IFS= read -r line; do
  [[ -z "$line" ]] && continue
  /usr/bin/grep -Fxq -- "$line" "$reasons_log" || echo "$line" >> "$reasons_log"
done <<< "$new_reasons"

# Take last 5 from the saved reasons log
result=$(/usr/bin/tail -n 5 "$reasons_log")

####################################################################################################
#
# Exit
#
####################################################################################################

echo "<result>${result}</result>"