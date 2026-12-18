<img src="Jamf%20EA%20Scripts%20Icon.png" alt="Jamf EA Scripts" width="128">

# SAP Privileges Extension Attributes
![platform][platform-Jamf-shield] ![language][language-zshell-shield]

**macOS** extension attributes for use in **Jamf** that report the **SAP Privileges** system extension status and the last 5 reasons users gave when elevating to admin.

---

## Overview

| Extension Attribute | Uses PrivilegesCLI | Reports Extension Status | Reads Unified Log | Reports Elevation Reasons | Saves Reasons Locally |
|---------------------|--------------------|--------------------------|-------------------|---------------------------|-----------------------|
| [Privileges Status EA](Privileges%20Status%20EA.zsh) | ✅ | ✅ | ❌ | ❌ | ❌ |
| [Last 5 Reasons for SAP Privileges](Last%205%20Reasons%20for%20SAP%20Privileges.zsh) | ❌ | ❌ | ✅ | ✅ | ✅ |

---

## Table of Contents

- [What It Does](#what-it-does)
- [Where It Looks](#where-it-looks)
- [How It Works](#how-it-works)
- [Usage](#usage)
- [Notes for Developers](#notes-for-developers)

---

## What It Does

**Privileges Status EA:**
- Checks whether SAP Privileges is installed
- Gets the Privileges system extension status from `PrivilegesCLI -e status`
- Returns `Enabled`, `Enabled (Managed)`, `Disabled`, or `Not Installed` to Jamf Pro

**Last 5 Reasons for SAP Privileges:**
- Pulls SAP Privileges elevation reasons from the macOS unified log
- Parses each reason into a tab-separated date/time, user, and reason
- Saves new reasons to a local log so they aren't lost when macOS trims the unified log
- Skips reasons that are already saved
- Returns the last 5 saved reasons to Jamf Pro

---

## Where It Looks

**PrivilegesCLI:**
```
/Applications/Privileges.app/Contents/MacOS/PrivilegesCLI
```

**Unified log predicate:**
```
process == "PrivilegesDaemon" && eventMessage CONTAINS "SAPCorp:"
```

**Saved reasons log:**
```
/Library/Logs/ORG/SAP_Privileges_Reasons.log
```

---

## How It Works

### Privileges Status EA

1. **Check for Privileges**
   - Confirms `PrivilegesCLI` exists and is executable
   - Returns `Not Installed` and exits early if it isn't

2. **Get Extension Status**
   - Runs `PrivilegesCLI -e status`
   - Matches the output against the exact status strings, checking the managed string first

| PrivilegesCLI Output | Result |
|----------------------|--------|
| `System extension is enabled (managed)` | `Enabled (Managed)` |
| `System extension is enabled` | `Enabled` |
| `System extension is disabled`, or anything else | `Disabled` |
| PrivilegesCLI not found | `Not Installed` |

3. **Exit**
   - Returns the status as the extension attribute result

### Last 5 Reasons for SAP Privileges

1. **Prepare Saved Reasons Log**
   - Creates `/Library/Logs/ORG/` if it doesn't exist
   - Creates the saved reasons log if it doesn't exist

2. **Read Unified Log**
   - Runs `log show` against the `PrivilegesDaemon` process
   - Keeps only lines containing `privileges for the following reason`

3. **Parse Reasons**
   - Strips the fractional seconds, timezone offset, and process prefix via `sed`
   - Reformats each entry into a tab-separated line:
```
2026-12-03 10:15:22	jdoe	Installing printer driver
```

4. **Save New Reasons**
   - Checks each parsed reason against the saved reasons log
   - Appends only reasons that aren't already saved

5. **Exit**
   - Returns the last 5 lines of the saved reasons log as the extension attribute result
   - Output format matches the Last 5 Reasons for Jamf Self Service Plus extension attribute

---

## Usage

Intended to be deployed as Jamf Pro extension attributes:

- **Data Type:** String, **Input Type:** Script
- Runs as `root` during inventory update, results appear after each Mac computer's next inventory update
- No Jamf script parameters required
- **Privileges Status EA:** the system extension is system-wide, so the result is the same whether a user is logged in or the Mac computer is at the login window
- **Last 5 Reasons for SAP Privileges:** reasons are only saved if they're still in the unified log the first time the extension attribute runs, anything macOS already removed can't be recovered

---

## Notes for Developers

**Privileges Status EA:**
- Uses exact string matching, not a contains match, so `Enabled (Managed)` and `Enabled` stay separate results
- Anything that isn't an exact enabled string, including errors or no output, returns `Disabled`

**Last 5 Reasons for SAP Privileges:**
- `log show` has no `--last` limit on purpose so the extension attribute captures every reason still in the unified log
- Reading the full unified log can take a few seconds on a Mac computer with a lot of log history
- Duplicate checking uses `grep -Fxq` for an exact whole-line match
- The saved reasons log grows by one line per elevation and never trims itself

[platform-Jamf-shield]: https://img.shields.io/badge/platform-Jamf-blue
[language-zshell-shield]: https://img.shields.io/badge/language-zshell-green
