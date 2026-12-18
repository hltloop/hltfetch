#!/bin/sh

PREFIX="${PREFIX:-/usr}"
SHARE='/usr/share/hltfetch'

if [ $(id -u) -ne 0 ]; then
	printf 'install.sh: ERROR: this command must be run with root privileges\n'
	exit 1
fi

if ! mkdir -p "$SHARE"; then
	printf "install.sh: ERROR: failed to create '%s'\n" "$SHARE"
	exit 1
fi

if ! cp -r logos "$SHARE/"; then
	printf "install.sh: ERROR: failed to install logos\n'"
	exit 1
fi

if ! install -m 755 hltfetch.sh "$PREFIX/bin/hltfetch"; then
	printf "install.sh: ERROR: failed to install hltfetch\n'"
	exit 1
fi

printf 'install.sh: Sucessfully installed hltfetch\n'
