# Server Performance Stats

A lightweight Bash script to collect and display a formatted snapshot of Linux server performance without requiring external monitoring agents or extra package installations.

## Metrics Reported

- **Header:** Hostname and report timestamp
- **CPU:** Total CPU utilization (%) over a 1-second sampling window via `/proc/stat`
- **Memory:** Total, used (with %), and free/available memory (MiB) via `/proc/meminfo`
- **Disk:** Total, used (with %), and available space (GiB) for a target mount point via `df -kP`
- **Top 5 CPU Processes:** Top 5 processes sorted by `%CPU` via `ps`
- **Top 5 Memory Processes:** Top 5 processes sorted by `%MEM` via `ps`

## Usage

Make the script executable:

```bash
chmod +x server-stats.sh
```

## Project URL
https://roadmap.sh/projects/server-stats