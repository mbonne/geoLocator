#!/bin/bash

###
##
##            Name:  geo
##         Purpose:  Commandline tool to Find Country location from devices WAN IP using API call and check against a list of Country names.
##                   If script run with no IP/FQDN, will use your current WAN IP. 
##                   If IP or FQDN specified will process that.
##                   Dependant on cli tool jq being installed on your system.
##         Created:  2019-12-01
##   Last Modified:  2022-08-20
##         Version:  3
##          Source: https://stackoverflow.com/questions/12030316/nesting-if-in-a-for-loop
##                  https://www.programiz.com/python-programming/nested-dictionary
##                  https://stackoverflow.com/questions/50843960/curl-json-to-output-only-one-object
##                  https://stedolan.github.io/jq/tutorial/
##                  https://stackoverflow.com/questions/18709962/regex-matching-in-a-bash-if-statement
##                  https://apple.stackexchange.com/questions/237030/how-to-get-the-geolocation-of-an-ip-address-in-terminal
###

##===========================VARIABLES============================##
## Setup the colour codes.
RED="\033[1;31m"
GREEN="\033[1;32m"
NOCOLOR="\033[0m"

## Check required cli tools. Install: jq (brew/apt), curl (brew/apt), dig (bind-utils/dnsutils).
for dep in jq curl dig; do
  if ! command -v "$dep" >/dev/null; then
    echo -e "${RED}*** ERROR: missing required tool: $dep ***${NOCOLOR}"
    exit 1
  fi
done

## Browser/link launcher: macOS uses open, Linux uses xdg-open.
## If the opener is missing, just print the URL.
if [[ "$(uname)" == "Darwin" ]]; then
  OPENER=open
else
  OPENER=xdg-open
fi
openUrl() {
  if command -v "$OPENER" >/dev/null; then
    "$OPENER" "$1" || echo "$1"
  else
    echo "$1"
  fi
}

#Variable to evaluate if letters used in the target address, such as a FQDN.
targetHasLetters="[a-zA-Z]"

## Finds WAN IP via dig command using opendns. Captures IP address only.
if test -z "$1"; then
  ##If $1 is empty, will set your current WAN IP with dig - @resolver1.opendns.com or @208.67.222.220
  wanIP=$(dig +short myip.opendns.com @208.67.222.220)
  echo -e "${GREEN}No host targeted, using your current WAN IP: $wanIP${NOCOLOR}"
elif [[ $1 =~ $targetHasLetters ]]; then
  ##Elif a hostname used. Find IP address by doing a lookup on the A record.
  domainName=$(dig "$1" +short @208.67.222.220)
  wanIP=$(echo -e "$domainName" | head -1)
  if [[ -z $wanIP ]]; then
    echo -e "${RED}*** Error: $1 - Could not be resolved by 208.67.222.220 ***${NOCOLOR}" && exit 1
  fi
  echo -e "Hostname using the following IP:"
  echo -e "$domainName"
else
  ##Else just an IP address has been entered.
  wanIP=$1
fi


## I have no affiliate to freegeoip.app and this script will break if website is down.
## ipJson=$(curl -s -X GET https://freegeoip.app/json/"$wanIP") 

ipJson=$(curl -s --max-time 10 "https://ipinfo.io/$wanIP")

if [ -z "$ipJson" ]; then
  echo -e "${RED}*** ERROR: no response from ipinfo.io (network down or rate limited) ***${NOCOLOR}"
  exit 1
elif echo "$ipJson" | grep -q "error"; then
  echo -e "${RED}"
  echo -e "$ipJson" | jq -r .error
  echo -e "${NOCOLOR}INFO: Make sure to enter a valid public IP address.\nRun command on its own to use your current WAN IP address."
  exit 1
elif [ "$(echo -e "$ipJson" | jq -r .bogon)" = "true" ]; then
  echo -e "${RED}*** ERROR: Cannot geo locate provided IP address ***${NOCOLOR}\n
  Info: A Bogon is an IP Address which falls into a set of addresses that have not been officially assigned.\
  This can also cover assigned private IP addresses. Know your RFC5735 RFC1918\n"
  exit 1

else
  echo -e "\n"
  echo -e "Target IP: \t$wanIP"
  echo -e "City: \t\t$(echo "$ipJson" | jq -r .city)"
  echo -e "Region: \t$(echo "$ipJson" | jq -r .region)"
  echo -e "Country Code: \t$(echo "$ipJson" | jq -r .country)"
  #echo -e "Country: \t$(echo "$ipJson" | jq -r .country_name)"
  echo -e "Zip Code: \t$(echo "$ipJson" | jq -r .postal)"
  echo -e "Time Zone: \t$(echo "$ipJson" | jq -r .timezone)"
  echo -e "Org: \t\t$(echo "$ipJson" | jq -r .org)"
  latitudeLongitude=$(echo -e "$(echo "$ipJson" | jq -r .loc)")
  echo -e "PTR: \t\t$(dig -x "$wanIP" +short)"
  echo -e "\n"

  ##  freegeoip.app Version
  #echo -e "\n"
  #echo -e "Target IP: \t$wanIP"
  #echo -e "Country Code: \t$(echo "$ipJson" | jq -r .country_code)"
  #echo -e "Country: \t$(echo "$ipJson" | jq -r .country_name)"
  #echo -e "Region: \t$(echo "$ipJson" | jq -r .region_name)"
  #echo -e "City: \t\t$(echo "$ipJson" | jq -r .city)"
  #echo -e "Zip Code: \t$(echo "$ipJson" | jq -r .zip_code)"
  #echo -e "Time Zone: \t$(echo "$ipJson" | jq -r .time_zone)"
  #latitude=$(echo -e "$(echo "$ipJson" | jq -r .latitude)")
  #longitude=$(echo -e "$(echo "$ipJson" | jq -r .longitude)")
  #echo -e "PTR: \t\t$(dig -x "$wanIP" +short)"
  #echo -e "\n"

fi


##Create a couple more variables:
googleMap="https://www.google.com/maps/search/?api=1&query=$latitudeLongitude&z=13"
virusTotal="https://www.virustotal.com/gui/ip-address/$wanIP"
talosNetwork="https://talosintelligence.com/reputation_center/lookup?search=$wanIP"
mxToolbox="https://mxtoolbox.com/SuperTool.aspx?action=blacklist%3a$wanIP&run=toolpage"

##Display the interactive menu with a 10 second timeout:
echo -e "${GREEN}Type Number to open Website (quits after 10s):${NOCOLOR}"
echo "1) $googleMap"
echo "2) $virusTotal"
echo "3) $talosNetwork"
echo "4) $mxToolbox"
echo "5) Quit"
if read -t 10 -r choice; then
  case $choice in
    1) echo -e "${GREEN}Opening Google Maps${NOCOLOR}" && openUrl "$googleMap" ;;
    2) echo -e "${GREEN}Opening Virus Total${NOCOLOR}" && openUrl "$virusTotal" ;;
    3) echo -e "${GREEN}Opening Talos Intelligence${NOCOLOR}" && openUrl "$talosNetwork" ;;
    4) echo -e "${GREEN}Opening MX Toolbox blacklist${NOCOLOR}" && openUrl "$mxToolbox" ;;
    5) ;;
    *) echo -e "${RED}$choice is not a valid option${NOCOLOR}" ;;
  esac
fi


exit $?
