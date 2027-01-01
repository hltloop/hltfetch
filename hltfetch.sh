#!/bin/sh

# Copyright (C) 2026 Miguel Barbosa (hltloop)
# This program is free software: you can redistribute it and/or modify
# it under the terms of the GNU General Public License as published by
# the Free Software Foundation, either version 3 of the License, or
# (at your option) any later version.
#
# This program is distributed in the hope that it will be useful,
# but WITHOUT ANY WARRANTY; without even the implied warranty of
# MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE.  See the
# GNU General Public License for more details.
#
# You should have received a copy of the GNU General Public License
# along with this program. If not, see <https://www.gnu.org/licenses/>.

set -u

# Configuration

readonly LOGOS='/usr/share/hltfetch/logos'
logo='default.txt'

spacing=6

buffer=$(mktemp)
trap 'rm -f "$buffer"' EXIT

# Functions

# $1 = label
# $2 = variable

save_to_buffer() # {{{
{
	printf '%-10s : %s\n' "$1" "$2" >> "$buffer"
} # }}}

buffer_hostname() # {{{
{
	HOST_NAME="$(cat /etc/hostname)"
	save_to_buffer 'hostname' "$HOST_NAME"
} # }}}

buffer_uptime() # {{{
{
	# thanks sophie for this function, made me save time
    UPTIME_SECS="$(awk '{ printf "%d", $1 }' /proc/uptime)"
    DAYS="$((UPTIME_SECS / 86400))"
    HOURS="$(((UPTIME_SECS % 86400) / 3600))"
    MINS="$(((UPTIME_SECS % 3600) / 60))"
	SECS="$((UPTIME_SECS % 60))"

    if [ "$DAYS" -gt 0 ]; then
        UPTIME_STR="${DAYS}d ${HOURS}h ${MINS}m"
    elif [ "$HOURS" -gt 0 ]; then
        UPTIME_STR="${HOURS}h ${MINS}m"
	elif [ "$MINS" -gt 0 ]; then
        UPTIME_STR="${MINS}m ${SECS}s"
	else
		UPTIME_STR="${SECS}s"
	fi

    save_to_buffer 'uptime' "$UPTIME_STR"
} # }}}

buffer_os_release() # {{{
{
	PRETTY_NAME="$(grep '^PRETTY_NAME=' /etc/os-release | cut -d'=' -f2 | tr -d "'\"")"
	save_to_buffer 'os-release' "$PRETTY_NAME"
} # }}}

buffer_shell() # {{{
{
	SHELL_NAME="$(echo "$SHELL" | rev | cut -d'/' -f1 | rev)"
	save_to_buffer 'shell' "$SHELL_NAME"
} # }}}

buffer_kernel() # {{{
{
	KERNEL="$(uname -r)"
	save_to_buffer 'kernel' "$KERNEL"
} # }}}

buffer_arch() # {{{
{
	ARCHITECTURE="$(uname -m)"
	save_to_buffer 'arch' "$ARCHITECTURE"
} # }}}

buffer_libc() # {{{
{
	if [ -e "/lib/ld-musl-x86_64.so.1" ]; then
		LIBC='musl'
	elif [ -e "/lib64/ld-linux-x86-64.so.2" ]; then
		LIBC='glibc'
	else
		LIBC='unknown'
	fi
	save_to_buffer 'libc' "$LIBC"
} # }}}

buffer_init() # {{{
{
	INIT="$(cat /proc/1/comm)"
	if [ "$INIT" = 'init' ]; then
		INIT="$(basename $(readlink -f /sbin/init))"
	fi
	save_to_buffer 'init' "$INIT"
} # }}}

buffer_ram_usage() # {{{
{
	MIB_TOTAL_RAM="$(cat /proc/meminfo | grep MemTotal | awk '{ print $2 / 1024 }')"
	MIB_AVAILABLE_RAM="$(cat /proc/meminfo | grep MemAvailable | awk '{ print $2 / 1024 }')"
	MIB_RAM_USAGE="$(printf '%s - %s\n' "$MIB_TOTAL_RAM" "$MIB_AVAILABLE_RAM" | bc)"
	printf '%-10s : %sMiB/%sMiB\n' 'memory' "$MIB_RAM_USAGE" "$MIB_TOTAL_RAM" >> "$buffer"
} # }}}

# Help and main

help() # {{{
{
	printf 'hltfetch - fetch\n\n'
	printf 'Usage: hltfetch [arguments]\n\n'
	printf 'Arguments:\n'
	printf '    -L|--logo <name>    sets the logo\n'
	printf '    -S|--spacing <n>    sets the output spacing\n'
	printf '    -H|--hostname       displays the hostname\n'
	printf '    -u|--uptime         displays the uptime\n'
	printf '    -o|--os-release     displays the OS release\n'
	printf '    -s|--shell          displays the shell\n'
	printf '    -k|--kernel         displays the kernel version\n'
	printf '    -a|--arch           displays the architecture\n'
	printf '    -l|--libc           displays the libc\n'
	printf '    -i|--init           displays the init system\n'
	printf '    -r|--ram-usage      displays the RAM usage\n'
	printf '    -h|--help           displays this help message\n'
} # }}}

main() # {{{
{
	if [ "$#" -eq 0 ] || [ "$1" = '-h' ] || [ "$1" = '--help' ]; then
		help
		exit 1
	fi
	
	while [ "$#" -gt 0 ]; do
	case "$1" in
			'--logo'|'-L')
				if [ -z "$2" ]; then
					printf "hltfetch: ERROR: '--logo' must have a value\n"
					exit 1
				fi
				if [ ! -f "$LOGOS/$2.txt" ]; then
					printf "hltfetch: ERROR: '--logo': logo '%s' not found\n" "$2"
					exit 1
				fi
				logo="$2.txt"
				shift 2
				;;
			'--spacing'|'-S')
				if [ -z "$2" ]; then
					printf "hltfetch: ERROR: '--spacing' must have a value\n"
					exit 1
				fi
				spacing="$2"
				shift 2
				;;
			'--hostname'|'-H') buffer_hostname; shift ;;
			'--uptime'|'-u') buffer_uptime; shift ;;
			'--os-release'|'-o') buffer_os_release; shift ;;
			'--shell'|'-s') buffer_shell; shift ;;
			'--kernel'|'-k') buffer_kernel; shift ;;
			'--arch'|'-a') buffer_arch; shift ;;
			'--libc'|'-l') buffer_libc; shift ;;
			'--init'|'-i') buffer_init; shift ;;
			'--ram-usage'|'-r') buffer_ram_usage; shift ;;
			*)
				printf "hltfetch: ERROR: invalid argument '%s'\n" "$1"
				exit 1
				;;
		esac
	done
	
	# Getting the logo
	
	OS_ID="$(grep '^ID=' /etc/os-release | cut -d'=' -f2 | tr -d "'\"")"
	
	if [ -f "$LOGOS/$OS_ID.txt" ]; then
		logo="$OS_ID.txt"
	fi

	padding=$(printf '%*s' "$spacing" ' ')
	
	awk -v pad="$spacing" -v buf="$buffer" -v logo_file="$LOGOS/$logo" '
	BEGIN {
		n=0
		max=0
		
		while ((getline line < logo_file) > 0)
		{
			if (length(line) > max) 
				max = length(line)
			
			logo[n++] = line
		}

		close(logo_file)
		
		# buffer
		
		m=0

		while ((getline line < buf) > 0)
		{
			info[m++] = line	
		}

		close(buf)
		
		# max line

		total=(n > m) ? n : m
	
		# printing

		for (i=0; i < total; i++)
		{
			printf "%-*s%*s%s\n", max, logo[i], pad, "", info[i]
		}
	}'
} # }}}

main "$@"
