<div align="center">

```
  ██████╗  ██████╗ ██████╗ ████████╗███╗   ███╗ █████╗ ███╗   ██╗
  ██╔══██╗██╔═══██╗██╔══██╗╚══██╔══╝████╗ ████║██╔══██╗████╗  ██║
  ██████╔╝██║   ██║██████╔╝   ██║   ██╔████╔██║███████║██╔██╗ ██║
  ██╔═══╝ ██║   ██║██╔══██╗   ██║   ██║╚██╔╝██║██╔══██║██║╚██╗██║
  ██║     ╚██████╔╝██║  ██║   ██║   ██║ ╚═╝ ██║██║  ██║██║ ╚████║
  ╚═╝      ╚═════╝ ╚═╝  ╚═╝   ╚═╝   ╚═╝     ╚═╝╚═╝  ╚═╝╚═╝  ╚═══╝
```

**Advanced Linux Port Manager**

![Version](https://img.shields.io/badge/version-3.0.0-blue?style=flat-square)
![Shell](https://img.shields.io/badge/shell-bash-green?style=flat-square&logo=gnubash)
![Platform](https://img.shields.io/badge/platform-Linux-orange?style=flat-square&logo=linux)
![License](https://img.shields.io/badge/license-MIT-purple?style=flat-square)

*Stop fighting "port already in use" errors. Find it, inspect it, kill it — in one command.*

</div>

---

## The Problem

You try to start your server and get:

```
Error: listen EADDRINUSE: address already in use :::8080
```

Now you're stuck running multiple commands just to figure out what's on that port and how to free it. **portman** solves this in a single command with a full interactive interface.

---

## Features

| # | Feature | Description |
|---|---------|-------------|
| 1 | **Color-coded output** | Red = critical system process, Yellow = normal, Green = free |
| 2 | **Process table** | PID, user, protocol, address, state — all at a glance |
| 3 | **Process tree** | Visualize parent→child process chains |
| 4 | **Connection stats** | ESTABLISHED / TIME_WAIT / CLOSE_WAIT counts |
| 5 | **Resource usage** | CPU%, RAM, open file descriptors, binary path |
| 6 | **Safe mode** | Refuses to kill critical system processes (`sshd`, `systemd`, etc.) |
| 7 | **Watchdog mode** | Polls a port and alerts (+ desktop notification) when it becomes free |
| 8 | **Port range scanner** | Scan hundreds of ports at once with a busy/free summary |
| 9 | **Port reservation** | Flag important ports — get a warning whenever they're occupied |
| 10 | **Kill history log** | Persistent log of every process you've killed |
| 11 | **Firewall check** | Automatically checks `ufw` / `firewalld` / `iptables` status |
| 12 | **Service restart** | Detects the systemd service and offers to restart it after killing |
| 13 | **Live dashboard** | `htop`-style auto-refreshing view of all listening ports |
| 14 | **JSON export** | Structured JSON output for scripting and automation |
| 15 | **CSV export** | Spreadsheet-ready output |
| 16 | **Protocol filter** | Inspect TCP and UDP separately |
| 17 | **Batch kill** | Kill all ports listed in a text file in one command |
| 18 | **Shell completion** | Full tab-completion for `bash` and `zsh` |
| 19 | **Dry-run mode** | Preview every kill before it happens — nothing executes |
| 20 | **Find free port** | Find the next available port from a starting number |
| 21 | **Remote host check** | Inspect & kill ports on a remote server via SSH |
| 22 | **SSL/TLS check** | Certificate validity, expiry, cipher, self-signed detection |
| 23 | **Connection Geo/Whois** | See who's connected, from which country, flag Tor/VPN/Cloud |

---

## Requirements

### Required (auto-installed by the installer)

| Tool | Purpose | Package |
|------|---------|---------|
| `lsof` | Process-to-port mapping | `lsof` |
| `ss` | Socket statistics | `iproute2` |
| `ps` | Process info | `procps` (usually pre-installed) |
| `grep`, `awk` | Text processing | `coreutils` (pre-installed) |

### Optional (recommended)

| Tool | Adds | Package |
|------|------|---------|
| `pstree` | Process tree visualization | `psmisc` |
| `notify-send` | Desktop notifications in watchdog mode | `libnotify-bin` |
| `jq` | Pretty-print JSON output | `jq` |

> The installer automatically detects your package manager and installs everything for you.

---

## Installation

### 1. Clone the repository

```bash
git clone https://github.com/YOUR_USERNAME/portman.git
cd portman
```

### 2. Run the installer

```bash
sudo bash install.sh
```

The installer will:
- Detect your package manager (`apt` / `dnf` / `yum` / `pacman` / `zypper` / `apk`)
- Install any missing required tools automatically
- Ask whether to install optional tools
- Copy `portman` to `/usr/local/bin/`
- Write a default config file to `~/.config/portman/portman.conf`
- Install shell tab-completion for bash and zsh

### 3. Enable tab-completion (if not done automatically)

**Bash:**
```bash
portman --completion bash >> ~/.bashrc && source ~/.bashrc
```

**Zsh:**
```bash
portman --completion zsh > ~/.zsh/completions/_portman
```

### Manual install (no root)

```bash
cp portman ~/.local/bin/portman
chmod +x ~/.local/bin/portman
```

Make sure `~/.local/bin` is in your `$PATH`.

---

## Quick Start

```bash
# Check what's on port 8080
portman 8080

# Kill it immediately
portman -k 8080

# Watch until it's free
portman -w 8080
```

---

## Usage & Examples

### Check a single port

```bash
portman 8080
```

Shows a full report: process details, resource usage, connection stats, firewall status, and an interactive menu to kill, watch, or reserve the port.

**Interactive menu options:**
```
  [k] Kill process(es)
  [w] Watch port until free
  [r] Reserve this port
  [f] Check firewall rules
  [e] Export info (JSON/CSV)
  [q] Quit
```

---

### Check multiple ports at once

```bash
portman 8080 3000 5432 6379
```

Runs a full check on each port sequentially.

---

### Scan a port range

```bash
portman 8000-9000
```

Scans all 1000 ports and prints a summary:

```
  PORT     STATUS         PID/CMD       SERVICE
  ──────────────────────────────────────────────
  8080     BUSY           1234/node     http-alt
  8443     BUSY           5678/nginx    pcsync-https
  ...

  Free: 997   Busy: 3
```

---

### Kill a port process

```bash
# Safe kill — shows info first, then kills
portman -k 8080

# Force kill — bypasses safe mode (use with caution!)
portman -fk 8080
```

**Safe mode** prevents accidentally killing critical system processes. If the process on that port is `sshd`, `systemd`, or another protected service, portman will block the kill and warn you.

After killing, portman detects if the process belonged to a systemd service and offers to restart it:

```
  Detected systemd service: nginx.service
  Restart nginx.service after kill? [y/N]:
```

---

### Watchdog mode — wait until a port is free

```bash
# Default 2-second polling interval
portman -w 8080

# Custom interval (5 seconds)
portman -w 8080 5
```

Displays a live counter and sends a desktop notification (`notify-send`) when the port becomes available. Also plays a terminal bell (`\a`).

---

### Live dashboard

```bash
# Default 3-second refresh
portman -m

# Custom refresh interval
portman -m 5
```

Displays a continuously auto-refreshing table of all listening ports with CPU%, RAM, and connection info — similar to `htop` but for ports.

```
  ┌─ portman dashboard ──────────────────────────────────────────────┐
  │  Refreshed: 2025-06-05 14:32:01                                  │
  └──────────────────────────────────────────────────────────────────┘

  PORT    ADDRESS                PROTO    PID/CMD        CPU%    MEM      SERVICE
  ──────────────────────────────────────────────────────────────────
  22      0.0.0.0:22             tcp      891/sshd        0.0    1.2M     ssh
  80      0.0.0.0:80             tcp      1203/nginx      0.1    4.8M     http
  3306    127.0.0.1:3306         tcp      2001/mysqld     1.2    312M     mysql
  8080    0.0.0.0:8080           tcp      9812/node      15.3    89.4M    http-alt
```

---

### Filter by protocol

```bash
# TCP only
portman -p tcp 8080

# UDP only
portman -p udp 53

# Scan range, TCP only
portman -p tcp 8000-9000

# List all listening, UDP only
portman -l -p udp
```

---

### JSON output (for scripting)

```bash
portman --json 8080
```

```json
{
  "port": 8080,
  "status": "busy",
  "service": "http-alt",
  "reserved": false,
  "processes": [
    {
      "pid": 9812,
      "cmd": "node",
      "user": "ubuntu",
      "proto": "TCP",
      "address": "*:8080",
      "cpu_pct": 15.3,
      "mem_mb": 89.4,
      "critical": false
    }
  ]
}
```

Pipe into `jq` for filtering:

```bash
# Get all PIDs on a port
portman --json 8080 | jq '[.processes[].pid]'

# Check if port is free in a script
STATUS=$(portman --json 8080 | jq -r '.status')
[ "$STATUS" = "free" ] && echo "Ready to deploy"
```

---

### CSV output

```bash
portman --csv 8080
```

```
port,pid,cmd,user,proto,address,cpu_pct,mem_mb,critical
8080,9812,node,ubuntu,TCP,*:8080,15.3,89.4,false
```

```bash
# Save to file
portman --csv 8080 > report.csv
```

---

### Batch kill from file

Create a file with one port per line (comments with `#` are supported):

```
# ports.txt
8080    # dev HTTP server
3000    # React dev server
5000    # Flask API
```

```bash
portman -B ports.txt
```

Processes each port, skips free ones, and kills the rest safely.

---

### Port reservation

Reserve important ports so they're always flagged in every view:

```bash
# Reserve a port
portman -r 5432     # PostgreSQL
portman -r 6379     # Redis
portman -r 27017    # MongoDB

# Remove a reservation
portman -u 5432

# List all reserved ports and their current status
portman -R
```

Output:
```
Reserved Ports:

  Port 5432   │ BUSY │ postgresql
  Port 6379   │ FREE │ redis
  Port 27017  │ FREE │ -
```

Reserved ports are marked with a `⚑` symbol in all views.

---

### List all listening ports

```bash
portman -l
```

---

### Kill history

```bash
# Last 20 entries (default)
portman -H

# Last 50 entries
portman -H 50
```

```
  2025-06-04 11:23:01 | PORT=8080 | PID=9812 | CMD=node    | ACTION=KILLED
  2025-06-04 13:45:18 | PORT=3000 | PID=1234 | CMD=webpack  | ACTION=KILLED
  2025-06-05 09:12:55 | PORT=5000 | PID=4567 | CMD=python3  | ACTION=KILLED
```

---

## Configuration

The config file is located at `~/.config/portman/portman.conf` and is created automatically by the installer.

```bash
# portman configuration

# Default watch interval in seconds
WATCH_INTERVAL=2

# Number of history lines shown by default
HISTORY_LINES=20

# Dashboard refresh interval in seconds
DASHBOARD_INTERVAL=3

# Auto-confirm kill without interactive prompt (true/false)
AUTO_CONFIRM=false

# Show banner on startup (true/false)
SHOW_BANNER=true

# Default output format: table | json | csv
OUTPUT_FORMAT=table

# Critical processes — portman will refuse to kill these
CRITICAL_PROCS="sshd systemd init udev dbus-daemon NetworkManager systemd-resolved auditd rsyslogd"
```

> You can add your own processes to `CRITICAL_PROCS` to protect them from accidental kills.

---

## All Flags Reference

```
portman <port> [port2 ...]       Check one or more ports (interactive)
portman <start>-<end>            Scan a port range
portman -k  <port>               Kill port process (safe mode)
portman -fk <port>               Force-kill (override safe mode)
portman -l  [-p tcp|udp]         List all listening ports
portman -m  [interval]           Live dashboard (default 3s refresh)
portman -w  <port> [interval]    Watch port until free
portman -B  <file>               Batch kill ports listed in file
portman -r  <port>               Reserve a port
portman -u  <port>               Unreserve a port
portman -R                       List all reserved ports
portman -H  [n]                  Show last n kill history entries
portman --json  <port>           Output port info as JSON
portman --csv   <port>           Output port info as CSV
portman -p tcp|udp               Filter by protocol (use with other flags)
portman --completion bash|zsh    Print shell completion script
portman -v                       Show version
portman -h                       Show help
```

---

## Files & Directories

```
~/.config/portman/
├── portman.conf      # User configuration
├── reserved.conf     # Reserved ports list
├── history.log       # Kill history
└── portman.log       # Full activity log
```

---

## How Safe Mode Works

portman maintains a list of critical system processes that it will **refuse to kill** by default:

```
sshd  systemd  init  udev  dbus-daemon
NetworkManager  systemd-resolved  auditd  rsyslogd
```

If a port is held by one of these processes, you'll see:

```
  ⛔ BLOCKED: 'sshd' (PID 891) is a critical system process!
     Use --force-kill to override (dangerous).
```

You can customize this list in `portman.conf`.

---

## Firewall Integration

portman automatically detects and checks your active firewall when you inspect a port:

- **ufw** — checks `ufw status` for the port rule
- **firewalld** — checks `firewall-cmd --list-ports`
- **iptables** — checks `iptables -L INPUT -n` for a matching rule

Output example:

```
  Firewall:      BLOCKED (ufw)
```

This helps you understand why a "free" port might still be unreachable from outside.

---

## Dry-run Mode

Add `--dry-run` (or `-n`) before **any destructive command** to preview what would happen without touching a single process:

```bash
# See what would be killed — nothing actually runs
portman --dry-run -k 8080

# Preview a batch kill before executing it
portman --dry-run -B ports.txt

# Preview a remote kill
portman --dry-run -rh ubuntu@10.0.0.5 8080
```

Output:
```
  [DRY-RUN] Would send SIGTERM → 'node' (PID 9812) on port 8080
  [DRY-RUN]   CPU: 15.3%  |  RAM: 89.4 MB  |  Binary: /usr/bin/node
```

---

## Find Next Free Port

```bash
# Find first free port starting from 8000
portman --find-free 8000

# Search up to 200 ports ahead
portman --find-free 8000 200
```

Output:
```
  Finding free port from 8000 (scanning up to 100 ports)...

  8000  busy ← node
  8001  busy ← python3
  8002  busy ← ruby
  ✓ First free port: 8003

  Use it:
  export PORT=8003
  your-server --port 8003
```

---

## Remote Host Check (SSH)

Inspect and manage ports on a remote server without logging in manually:

```bash
# Check port 8080 on a remote host
portman -rh ubuntu@10.0.0.5 8080

# Check with a full domain
portman -rh deploy@myserver.com 3000
```

Requirements: **SSH key-based auth** must be set up (`ssh-copy-id user@host`).

portman SSH-es in, runs `ss` + `lsof` remotely, displays the result, then offers to kill the process — all without needing portman installed on the remote server.

---

## SSL/TLS Certificate Check

```bash
# Check certificate on a domain
portman --ssl example.com 443

# Check a local HTTPS server
portman --ssl localhost 8443

# Check after inspecting a port (press [s] in interactive menu)
portman 443
```

Output:
```
  Subject:           CN=example.com
  Issuer:            C=US, O=Let's Encrypt, CN=R3
  Self-signed:       No
  SANs:              DNS:example.com  DNS:www.example.com
  Valid from:        Mar 12 00:00:00 2025 GMT
  Expires:           Jun 10 23:59:59 2025 GMT  (5 days)
  TLS version:       TLSv1.3
  Cipher:            TLS_AES_256_GCM_SHA384
  SHA256:            AA:BB:CC:...

  ⚠ Expires in 5 days — plan renewal
```

Color coding:
- **Green** — valid, 30+ days remaining
- **Yellow** — expires within 30 days
- **Red** — expires within 14 days or already expired

---

## Connection Geo / Whois

See who is actively connected to your port, their country, org, and whether they look suspicious:

```bash
portman --geo 80
portman --geo 443
```

Output:
```
  REMOTE IP            LOCAL              COUNTRY          ORG / ASN                    FLAGS
  ─────────────────────────────────────────────────────────────────────────────────────────
  185.220.101.42       0.0.0.0:80         Germany          AS396507 Tor Project          ⚠ Tor
  104.16.132.229       0.0.0.0:80         United States    AS13335 Cloudflare Inc.       Cloud
  203.0.113.5          0.0.0.0:80         Japan            AS7500 SOFTBANK               
  192.168.1.10         0.0.0.0:80         localhost        (loopback)

  Total unique IPs: 4
```

Flags:
- `⚠ Tor` — IP matches a known Tor exit node ASN
- `VPN` — IP belongs to a VPN/proxy provider
- `Cloud` — IP from a cloud/hosting provider (AWS, Cloudflare, etc.)
- `Private` — RFC-1918 private IP range

Uses [ip-api.com](http://ip-api.com) (free, no API key) with a `whois` fallback if offline.

---

## Use in Scripts

```bash
#!/bin/bash

PORT=8080

# Check if port is free before starting your server
STATUS=$(portman --json $PORT | jq -r '.status')

if [ "$STATUS" = "busy" ]; then
    echo "Port $PORT is busy. Freeing it..."
    portman -k $PORT
    sleep 1
fi

# Start your server
npm start
```

---

## Uninstall

```bash
sudo rm /usr/local/bin/portman
rm -rf ~/.config/portman
sudo rm -f /etc/bash_completion.d/portman
sudo rm -f /usr/share/zsh/site-functions/_portman
```

---

## Contributing

Contributions are welcome! Feel free to open an issue or submit a pull request.

1. Fork the repository
2. Create your feature branch: `git checkout -b feature/my-feature`
3. Commit your changes: `git commit -m 'Add my feature'`
4. Push to the branch: `git push origin feature/my-feature`
5. Open a Pull Request

---

## License

MIT License — see [LICENSE](LICENSE) for details.

---

<div align="center">

Made with ❤️ for developers who are tired of `lsof -i :8080 | awk 'NR>1 {print $2}' | xargs kill -9`

</div>
