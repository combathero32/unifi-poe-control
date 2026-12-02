# UniFi PoE Control

A lightweight POSIX shell script to control Power over Ethernet (PoE) ports on UniFi switches through the UniFi Network API.

The script allows you to manually turn off PoE on selected switch ports or restore them to automatic mode. It can also be scheduled using cron for automated PoE management.

## Features

- Enable or disable PoE on selected UniFi switch ports.
- Supports `off` and `auto` modes.
- Supports multiple ports in a single command.
- Preserves existing port overrides.
- Automatically logs in to the UniFi Network API.
- Lightweight implementation using `sh`, `curl`, and `jq`.
- Suitable for cron scheduling.

## Requirements

- UniFi Network Application / Controller
- POSIX-compatible shell (`/bin/sh`)
- `curl`
- `jq`
- Network access to the UniFi Controller

## Configuration

Edit the configuration variables in `unifi-poe.sh`:

| Variable | Description |
|---|---|
| `URL` | UniFi Network Application URL |
| `USER` | UniFi username |
| `PASS` | UniFi password |
| `SITE` | UniFi site name (default: `default`) |
| `MAC` | MAC address of the target UniFi switch |
| `PORTS` | JSON array containing the switch port numbers |

Example:

```sh
URL="https://192.168.1.1:8443"
USER="admin"
PASS="your-password"
SITE="default"
MAC="aa:bb:cc:dd:ee:ff"
PORTS="[1,2,3]"
```

## Usage

```sh
./unifi-poe.sh [off|auto]
```

| Command | Action |
|---|---|
| `./unifi-poe.sh off` | Disable PoE on configured ports |
| `./unifi-poe.sh auto` | Restore automatic PoE mode |
| `./unifi-poe.sh` | Default to automatic PoE mode |

### Examples

Disable PoE on ports 1, 2, and 3:

```sh
./unifi-poe.sh off
```

Restore automatic PoE mode on the same ports:

```sh
./unifi-poe.sh auto
```

## Cron Scheduling

The script can be scheduled using cron.

Example: Disable PoE every day at 11:00 PM:

```cron
0 23 * * * /root/unifi-poe.sh off
```

Example: Disable PoE on December 8, 2026, at 11:13 PM:

```cron
13 23 8 12 * /root/unifi-poe.sh off
```

## Security Notes

- Do not commit actual UniFi credentials to a public repository.
- Use a dedicated UniFi account with only the permissions required.
- Consider restricting access to the script (`chmod 700 unifi-poe.sh`).
- The script uses `curl -k`, which disables TLS certificate verification. Consider using a trusted certificate and removing `-k` where possible.
- The cookie jar is temporarily stored in `/tmp/unifi.cj` and removed after execution.

## License

MIT License
