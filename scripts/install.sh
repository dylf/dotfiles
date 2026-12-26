#!/bin/bash

# Debian-family desktop setup (apt + GNOME); skip elsewhere
command -v apt >/dev/null 2>&1 || { echo "install.sh: apt not found, skipping"; exit 0; }

# Apt stuff
sudo apt install -y \
	alacritty \
	apt-transport-https \
	curl \
	gnome-tweaks

# Install fonts
fc-cache -fv

# Set keybindings
command -v dconf >/dev/null 2>&1 && dconf write /org/gnome/desktop/input-sources/xkb-options "['caps:escape']"

