# geoLocator (`geo`)

Look up the location and owner of a public IP address or hostname from the terminal.

`geo` queries [ipinfo.io](https://ipinfo.io) and prints the city, region, country, time zone, organisation and reverse DNS for an address. With no argument it looks up your own public IP (found via the OpenDNS resolver). It then offers links to open the result in Google Maps, VirusTotal, Cisco Talos and MXToolbox.

Two scripts ship in this repo: `geo` (bash, macOS/Linux) and `geo.ps1` (PowerShell, Windows — uses ip-api.com and `nslookup`).

## Features

| Area | Detail |
|---|---|
| Lookup | IP address or FQDN; defaults to your current public IP |
| Output | City, region, country code, postcode, time zone, organisation/ASN, PTR record |
| Follow-up links | Google Maps, VirusTotal, Talos reputation, MXToolbox blacklist check, opened in your default browser |

## Requirements

**macOS/Linux (`geo`)**
- bash, `curl`, `dig`
- [`jq`](https://jqlang.github.io/jq/): `brew install jq`
- macOS uses `open`, Linux uses `xdg-open` to launch links (falls back to printing the URL if neither is available)

**Windows (`geo.ps1`)**
- PowerShell 5.1 or later
- No extra dependencies; uses `nslookup`, `Invoke-RestMethod` and `Start-Process`

## Install

Keep the repo wherever you clone it, and put one bin directory on your `PATH` with a symlink pointing into it. Then `geo` is callable from anywhere, and `git pull` in the repo updates it.

### macOS/Linux

Use `~/.local/bin` (already on `PATH` by default on Ubuntu; add it yourself on macOS):

```sh
REPO="$HOME/src/geoLocator"   # wherever you cloned it
mkdir -p "$HOME/.local/bin"
ln -s "$REPO/geo" "$HOME/.local/bin/geo"
```

If `~/.local/bin` is not on your `PATH` (macOS, or older Ubuntu), add to `~/.bashrc` or `~/.zshrc`:

```sh
export PATH="$HOME/.local/bin:$PATH"
```

### Windows (PowerShell)

No symlink convention without admin rights, so copy the script into one common bin directory on `PATH`:

```powershell
$repo = "$HOME\src\geoLocator"    # wherever you cloned it
$bin  = "$HOME\bin"                # your one common script/bin dir

New-Item -ItemType Directory -Force -Path $bin | Out-Null
Copy-Item "$repo\geo.ps1" -Destination $bin -Force
```

Add `$bin` to your user `PATH` once:

```powershell
[Environment]::SetEnvironmentVariable(
    "Path", "$([Environment]::GetEnvironmentVariable('Path', 'User'));$bin", "User")
```

Open a new terminal, then call `geo 8.8.8.8` from anywhere.

### Windows (Git Bash or WSL)

Copy the bash script instead:

```sh
repo="$HOME/src/geoLocator"
bin="$HOME/bin"

mkdir -p "$bin"
cp "$repo/geo" "$bin/geo"
```

Add `$bin` to your `PATH` (in `~/.bashrc` or `~/.zshrc`), then open a new terminal.

## Usage

```sh
geo            # your own public IP
geo 8.8.8.8    # a specific IP
geo example.com
```

Type a number from the menu to open that link, or choose Quit. The menu quits automatically after 10 seconds of no input (both `geo` and `geo.ps1`).

## Example

```text
$ geo 8.8.8.8

Target IP:    8.8.8.8
City:         Mountain View
Region:       California
Country Code: US
Zip Code:     94043
Time Zone:    America/Los_Angeles
Org:          AS15169 Google LLC
PTR:          dns.google.

1) https://www.google.com/maps/search/?api=1&query=37.4056,-122.0775&z=13
2) https://www.virustotal.com/gui/ip-address/8.8.8.8
3) https://talosintelligence.com/reputation_center/lookup?search=8.8.8.8
4) https://mxtoolbox.com/SuperTool.aspx?action=blacklist%3a8.8.8.8&run=toolpage
5) Quit
```

## Privacy

The address you look up is sent to ipinfo.io. No API key is used, so ipinfo's free-tier rate limits apply.

## License

GPL-3.0. See [LICENSE](LICENSE).
