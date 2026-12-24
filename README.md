# 🛡️ FIMGuard

### File Integrity Monitoring and Tamper Detection System

![Language](https://img.shields.io/badge/Language-Bash-blue)
![Algorithm](https://img.shields.io/badge/Algorithm-SHA--256-silver)
![Platform](https://img.shields.io/badge/Platform-Linux-orange)
![Status](https://img.shields.io/badge/Core_Application-Operational-brightgreen)

## Overview

FIMGuard is a lightweight, Bash-based cybersecurity tool designed
to monitor file integrity and identify changes in a selected
directory using SHA-256 cryptographic hashing.

The system creates a baseline manifest representing the original
state of files and compares it against subsequent scans to detect
potential unauthorized modifications, additions and deletions.

Developed as an engineering Project-Based Learning (PBL) project,
FIMGuard demonstrates practical applications of Linux shell
scripting, cryptographic hashing and cybersecurity principles.

## Features

- SHA-256 baseline manifest generation
- Added file detection
- Modified file detection
- Missing file detection
- Unchanged file identification
- Interactive terminal interface
- User-defined monitoring directories
- Baseline replacement confirmation
- Hidden file and nested directory support
- Support for filenames containing spaces
- Empty baseline support
- Directory and manifest validation
- Permission error handling
- Timestamped TXT and CSV reports
- Integrated report viewer
- Security recommendations

## Technologies Used

| Technology | Purpose |
|---|---|
| Bash | Core application logic |
| Linux | Execution environment |
| SHA-256 | Cryptographic file hashing |
| Standard Linux utilities | File processing and validation |
| TXT | Human-readable scan reports |
| CSV | Structured scan summaries |
| Git | Version control |

## System Architecture

    User
      |
      v
    Interactive FIMGuard Menu
      |
      +-- Baseline Generation
      |       |
      |       v
      |   SHA-256 Manifest
      |
      +-- Integrity Comparison
      |       |
      |       +-- Current File Hashes
      |       +-- Baseline File Hashes
      |       |
      |       v
      |   Change Classification
      |       |
      |       +-- Added
      |       +-- Modified
      |       +-- Missing
      |       +-- Unchanged
      |       |
      |       v
      |   TXT and CSV Reports
      |
      +-- Report Viewer
      |
      +-- Security Recommendations

## Project Structure

    FIMGuard/
    ├── fimguard.sh          # Main application
    ├── baseline.sh          # Baseline generation
    ├── compare.sh           # Integrity comparison
    ├── manifest_reader.sh   # Manifest parsing and validation
    ├── report.sh            # Report generation
    ├── report_viewer.sh     # Report viewing
    ├── security.sh          # Security recommendations
    ├── ui.sh                # Terminal interface
    ├── manifests/           # Generated baseline manifests
    ├── reports/             # Generated scan reports
    ├── docs/                # Documentation
    ├── website/             # Project website development
    ├── .gitignore
    └── README.md

## Requirements

- Linux or Windows Subsystem for Linux (WSL)
- Bash 4.3 or later
- sha256sum
- find
- realpath
- mktemp
- Standard compatible Linux utilities

## Installation

Once the repository is published:

    git clone https://github.com/saanika-12/FIMGuard.git
    cd FIMGuard
    chmod +x fimguard.sh
    ./fimguard.sh

## Application Menu

    [01] Create Baseline
    [02] Check File Integrity
    [03] View Reports
    [04] Security Recommendations
    [05] About FIMGuard
    [06] Exit

## How It Works

### Step 1: Create a Baseline

Select a directory to monitor. FIMGuard calculates the SHA-256
hash of each regular file and stores the results in a manifest.

### Step 2: Perform an Integrity Scan

Select the monitored directory and its corresponding baseline
manifest. FIMGuard calculates the current file hashes.

### Step 3: Detect Changes

The current file hashes are compared with the baseline.

| Classification | Description |
|---|---|
| Added | A new file exists that was not in the baseline |
| Modified | An existing file has a different SHA-256 hash |
| Missing | A baseline file is absent from the current scan |
| Unchanged | The file hash matches its baseline hash |

### Step 4: Generate Reports

FIMGuard generates uniquely named, timestamped TXT and CSV
summary reports for successful scans.

## Example Scan Results

    ========== FIMGuard Scan Results ==========

    MISSING: ./document.txt
    UNCHANGED: ./notes.txt
    UNCHANGED: ./student.txt
    MODIFIED: ./config.txt
    ADDED: ./unknown.txt

    ========== FIMGuard Scan Summary ==========
    Baseline files:  4
    Current files:   4
    Added files:     1
    Modified files:  1
    Missing files:   1
    Unchanged files: 2
    Errors:          0
    ===========================================

## Security Considerations

- Store baseline manifests outside monitored directories.
- Store generated reports outside monitored directories.
- Restrict access to baseline manifests.
- Investigate unexpected file changes.
- Replace baselines only after verifying authorized changes.
- Maintain regular backups.
- Use the principle of least privilege.

FIMGuard detects changes relative to a trusted baseline.
It does not prevent unauthorized modifications or replace
antivirus and intrusion prevention systems.

An attacker with access to both monitored files and their
baseline could potentially conceal changes.

## Testing

The core application has been tested for:

- File additions, modifications and deletions
- Unchanged files
- Hidden files
- Nested directories
- Filenames containing spaces
- Empty directories and baselines
- Invalid directory paths
- Missing manifests
- Unsafe manifest entries
- Permission errors
- Baseline replacement confirmation
- TXT and CSV report generation

## Current Limitations

- Integrity checking is initiated manually.
- Symbolic links are not followed during recursive scanning.
- Filenames containing newlines or backslashes are not supported
  by the comparison module.
- Reports currently contain category counts rather than
  individual affected filenames.
- Baseline manifests are not digitally signed.
- Concurrent filesystem changes may affect scan consistency.

## Future Enhancements

- Interactive web-based interface
- Automated scheduled integrity scans
- Detailed file-level reports
- Real-time monitoring
- Security alert notifications
- Historical scan dashboards
- Digitally signed baseline manifests

## Developers

### Saanika J
- Baseline generation
- SHA-256 hashing
- Manifest management
- Directory validation
- GitHub and website development

### Purvi
- File comparison
- Change detection
- Report generation

### Collaborative Contributions

- System integration
- Testing and debugging
- Documentation
- Security recommendations
- Project demonstration

---

**FIMGuard — Monitor. Detect. Protect.**

Developed as an academic cybersecurity project.
