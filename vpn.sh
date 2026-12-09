#!/bin/sh

################################### S&B console VPN access ###################################
# Establishes a VPN connection via the S&B Palo Alto VPN but only for certain services.
# For instance Jira, Confluence and SelfService. All other Internet traffic is routed out of
# the VPN.
# The basic command is:
# sudo openconnect --protocol=gp \
#                  --authgroup="VPN-MG" \
#                  --user=Rolle.Christian \
#                  --script="/usr/local/bin/vpn-slice 10.221.129.0/24 sb-jira.ads.local sb-conflu.ads.local vpn-selfservice.ads.local "\
#                  --disable-ipv6 \
#                  portal.scheidt-bachmann.de/ssl-vpn
##############################################################################################
#--------------------------------------------------
# Connection configuration
#--------------------------------------------------
VPN_USER="$SB_USER"
VPN_PORTAL="portal.scheidt-bachmann.de/ssl-vpn"
VPN_AUTHGROUP="VPN-MG"
VPN_SUBNET="10.221.129.0/24"
#--------------------------------------------------
# VPN services
#--------------------------------------------------
JIRA="sb-jira.ads.local"
CONFLUENCE="sb-conflu.ads.local"
SELF_SERVICE="vpn-selfservice.ads.local"
INTRANET="de.scheidt-bachmann.intranet"
#--------------------------------------------------
# Dependency check: vpn-slice installed?
#--------------------------------------------------
VPN_SLICE_PATH=$(command -v vpn-slice)
if [ -z "$VPN_SLICE_PATH" ]; then
  printf "Error: 'vpn-slice' is not installed or not in PATH.\n"
  printf "Please install it via: pip install vpn-slice\n"
  exit 1
fi
#--------------------------------------------------
# Dependency check: openconnect installed?
#--------------------------------------------------
if ! command -v openconnect >/dev/null 2>&1; then
  printf "Error: 'openconnect' is not installed.\n"

  case "$OSTYPE" in
    darwin*)  # macOS
      printf "Please install it via: brew install openconnect\n" ;;
    linux*)   # Linux (Distributions-Check)
      if command -v apt >/dev/null 2>&1; then
        printf "Please install it via: sudo apt install openconnect\n"
      elif command -v dnf >/dev/null 2>&1; then
        printf "Please install it via: sudo dnf install openconnect\n"
      elif command -v pacman >/dev/null 2>&1; then
        printf "Please install it via: sudo pacman -S openconnect\n"
      else
        printf "Please install 'openconnect' using your package manager.\n"
      fi ;;
    *)
      printf "Please install 'openconnect' for your Unix system.\n" ;;
  esac
  exit 1
fi
#-------------------------------------------------------
# VPN User handling: Prompt for user if none configured
# Recommended: set via ENV variable like
#              export SB_USER="Rolle.Christian"
#-------------------------------------------------------
if [ -z "$SB_USER" ]; then
  printf "No SnB VPN user detected (ENV SB_USER is empty).\n"
  printf "Feel free to add is to your bashrc or zshrc.\n"
  printf "Please enter your VPN username [Surname.Firstname]: "
  read input_user
  VPN_USER="${input_user}"
fi
printf "##############################################################################\n"
printf "Connecting as: %s\n" "$VPN_USER"
printf "The S&B Palo Alto VPN is used for the services: Jira, Confluence, SelfService."
printf "\nYou may need sudo rights to establish the connection."
printf "\nIf DNS issues occur, ensure your system resolver respects vpn-slice."
printf "\nPress Ctrl+C to disconnect the VPN."
printf "\n##############################################################################"
printf "\n"
#--------------------------------------------------
# Build vpn-slice routing config
#--------------------------------------------------
VPN_SCRIPT="$VPN_SLICE_PATH $VPN_SUBNET $JIRA $CONFLUENCE $SELF_SERVICE $INTRANET"
#--------------------------------------------------
# Start VPN connection
#--------------------------------------------------
sudo openconnect --protocol=gp \
                 --authgroup="$VPN_AUTHGROUP" \
                 --user="$VPN_USER" \
                 --script="$VPN_SCRIPT" \
                 --disable-ipv6 "$VPN_PORTAL"
