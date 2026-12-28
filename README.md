# geoLocator (`geo`)

Look up the location and owner of a public IP address or hostname from the terminal.

`geo` queries [ipinfo.io](https://ipinfo.io) and prints the city, region, country, time zone, organisation and reverse DNS for an address. With no argument it looks up your own public IP (found via the OpenDNS resolver). It then offers links to open the result in Google Maps, VirusTotal, Cisco Talos and MXToolbox.

## Features

| Area | Detail |
|---|---|
| Lookup | IP address or FQDN; defaults to your current public IP |
| Output | City, region, country code, postcode, time zone, organisation/ASN, PTR record |
| Follow-up links | Google Maps, VirusTotal, Talos reputation, MXToolbox blacklist check, opened in your default browser |

## Requirements

- macOS or Linux (macOS uses `open`, Linux uses `xdg-open` to launch links)
- bash, `curl`, `dig`
- [`jq`](https://jqlang.github.io/jq/): `brew install jq`

## Install

```sh
mkdir -p "$HOME/bin"
ln -s "/path/to/geoLocator/geo" "$HOME/bin/geo"
```

Make sure `$HOME/bin` is on your `PATH` (add `export PATH="$HOME/bin:$PATH"` to `~/.zshrc` or `~/.bashrc`), then open a new terminal.

## Usage

```sh
geo            # your own public IP
geo 8.8.8.8    # a specific IP
geo example.com
```

Type a number from the menu to open that link, or choose Quit.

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
