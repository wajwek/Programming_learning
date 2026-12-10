# Lab - Lecture 6: Advanced PowerShell and Event Analysis

## Task 1

Write a PowerShell function named **`Find-ProcessByName`**. It accepts a process name or name pattern and:

1. Finds all running processes whose names match the pattern, for example with `*pattern*`. If no process matches, suppress the system error with `-ErrorAction SilentlyContinue` and print a clear informational message.
2. Displays the following details for every matching process:
   - process name (`Name`),
   - process identifier (`PID` or `Id`),
   - current physical RAM usage in megabytes (`WorkingSet`), rounded to two decimal places.
3. Displays a summary containing:
   - the total number of matching processes,
   - their total RAM usage in MB,
   - the average RAM usage per process in MB.
4. Include example calls for patterns such as `powershell`, `msedge`, `svchost`, and a missing process such as `missing_process`.

## Task 2

Write a PowerShell script that audits the current session's environment variables and the digital signatures of PowerShell scripts in a directory supplied through `-ScriptsPath`. The default path is `$PSScriptRoot`.

1. **Audit the `PATH` variable:**
   - split `$env:PATH` using `;`;
   - use `Test-Path` to list directory entries that do not exist on disk;
   - read the system (`Machine`) and user (`User`) `PATH` values with `[Environment]` and print the number of entries in each scope.
2. **Find potentially sensitive environment variables:**
   - search the virtual `Env:` drive for names containing patterns such as `KEY`, `TOKEN`, `SECRET`, or `PASS`;
   - print only the variable names, never their values.
3. **Check PowerShell script signatures:**
   - find all `*.ps1` files in `-ScriptsPath`;
   - check each signature with `Get-AuthenticodeSignature`;
   - display a table containing the filename, signature status, and signer subject, or `(not signed)` when no certificate is present.

## Task 3

Write a PowerShell script that analyzes and anonymizes a text log. The `-LogPath` parameter points to the input file. For testing, use `data/security/app_security_sample.log`.

1. **Find incidents with `Select-String`:**
   - search for lines containing `ERROR`, `FAILED`, or `UNAUTHORIZED`;
   - display a table with the match filename, line number, and matching line.
2. **Extract IPv4 addresses with `[regex]::Matches`:**
   - read the full log and extract every IPv4 address, including lines containing two addresses;
   - count unique addresses and sort them by frequency in descending order.
3. **Anonymize sensitive data with `-replace`:**
   - create an anonymized copy in the output directory;
   - replace all IPv4 addresses with `[REDACTED_IP]` and email addresses with `[REDACTED_EMAIL]`.

## Task 4

Write a PowerShell script containing a documented **`Get-SystemHealth`** function. The function must include Comment-Based Help blocks: `.SYNOPSIS`, `.DESCRIPTION`, `.PARAMETER`, and `.EXAMPLE`.

The function collects current Windows resource, service, and session-security metrics:

1. **CPU:** use `Get-CimInstance` with `Win32_Processor` and average `LoadPercentage` when multiple CPU sockets are present.
2. **RAM:** use `Get-CimInstance` with `Win32_OperatingSystem` and convert values from KB to GB, rounded to two decimal places:
   - total RAM,
   - free RAM,
   - used RAM,
   - RAM usage percentage.
3. **System drive:** accept `-DriveLetter`, defaulting to `C`, and use `Get-PSDrive` to calculate:
   - used disk space in GB,
   - free disk space in GB,
   - free disk percentage.
4. **Services:** use `Get-Service` to count services whose status is `Running`.
5. **Execution policy:** use `Get-ExecutionPolicy` to read the effective policy:
   - include the policy as the `ExecutionPolicy` property in the returned object;
   - use `Write-Warning` when the policy is `Bypass` or `Unrestricted`.
6. **Result and demonstration:**
   - return one `[PSCustomObject]` containing all metrics and a `Timestamp` property;
   - display the metrics in the console;
   - append the measurement to a CSV file with `Export-Csv -Append`;
   - save the current state to JSON with `ConvertTo-Json`.

## Task 5

Write a PowerShell script that analyzes errors and warnings in the `Application` event log without parsing its XML structure directly. Accept the lookback period through `-Days`, defaulting to `7`, and accept an output CSV path.

1. Retrieve `Application` events from the selected period with these levels:
   - **`2`** - Error,
   - **`3`** - Warning.
2. Build a report with these columns:

   | Report column | Description |
   | :--- | :--- |
   | **`TimeCreated`** | Date and time of the event |
   | **`ProviderName`** | Event provider or source |
   | **`EventID`** | Event identifier |
   | **`Level`** | Readable level name: Error or Warning |
   | **`RelatedFile`** | First `*.exe` or `*.dll` filename found in `Message` with `-match` |
   | **`Message`** | Event text with newline characters replaced by spaces |

   For `RelatedFile`, use `-match` and `$Matches` to find the first executable or library name. Use `-` when no related file is present.
3. Display the report and save it as CSV.
4. Display event counts grouped by `ProviderName`, sorted in descending order.
5. Display event counts grouped by `Level`.

## Task 6

Write a PowerShell script that analyzes failed Windows authentication attempts from the `Security` event log.

1. Accept a lookback period through `-Days`, defaulting to `14`, and retrieve event **`4625`**.
   - Reading the `Security` log may require an elevated PowerShell session.
   - For a test network event, you can use `net use \\127.0.0.1\IPC$ /user:test_intruder "WrongPassword123!"`.
2. Parse each event's XML `EventData`, map the numeric `LogonType` through a `Hashtable` or `switch`, and build a report with these columns:

   | Report column | Description |
   | :--- | :--- |
   | **`TimeCreated`** | Date and time of the event |
   | **`TargetUserName`** | Account that attempted to log in |
   | **`TargetDomainName`** | Domain or computer targeted by the attempt |
   | **`IpAddress`** | Source IP address, when available |
   | **`WorkstationName`** | Computer that made the attempt |
   | **`LogonType`** | Raw logon type code, such as `2`, `3`, or `10` |
   | **`LogonTypeDesc`** | Readable description from the map, such as Interactive, Network, Service, Unlock, or RDP |
   | **`FailureReason`** | Failure reason code, such as `%%2313` |
   | **`SubStatus`** | NTSTATUS error code |

3. Display the report and save it to a timestamped CSV file, or to the path supplied through `-OutputPath`.
4. Protect both event retrieval and CSV export with `try/catch` and `-ErrorAction Stop`. Show a clear diagnostic message for missing permissions, missing events, or write failures.
5. Find the IP address with the most failed attempts and display the time of its latest attempt.
6. Display failed-logon counts grouped by IP address, sorted in descending order.

## General requirements

- Use full cmdlet and parameter names instead of console aliases such as `?`, `%`, `gci`, `ft`, or `sls`.
- Use typed `param(...)` blocks with defaults where appropriate.
- Build output paths with `Join-Path` and `$PSScriptRoot`.
- Save CSV files without type information and with UTF-8 encoding.
