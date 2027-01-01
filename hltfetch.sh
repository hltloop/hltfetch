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

buffer="$(mktemp)"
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
	host_name="$(cat /etc/hostname)"
	save_to_buffer 'hostname' "$host_name"
} # }}}

buffer_uptime() # {{{
{
	# thanks sophie for this function, made me save time
	uptime_secs="$(awk '{ printf "%d", $1 }' /proc/uptime)"
	days="$((uptime_secs / 86400))"
	hours="$(((uptime_secs % 86400) / 3600))"
	mins="$(((uptime_secs % 3600) / 60))"
	secs="$((uptime_secs % 60))"

	if [ "$days" -gt 0 ]; then
		uptime_str="${days}d ${hours}h ${mins}m"
	elif [ "$hours" -gt 0 ]; then
		uptime_str="${hours}h ${mins}m"
	elif [ "$mins" -gt 0 ]; then
		uptime_str="${mins}m ${secs}s"
	else
		uptime_str="${secs}s"
	fi

	save_to_buffer 'uptime' "$uptime_str"
} # }}}

buffer_os_release() # {{{
{
	pretty_name="$(grep '^PRETTY_NAME=' /etc/os-release | cut -d'=' -f2 | tr -d "'\"")"
	save_to_buffer 'os-release' "$pretty_name"
} # }}}

buffer_shell() # {{{
{
	shell_name="$(echo "$SHELL" | rev | cut -d'/' -f1 | rev)"
	save_to_buffer 'shell' "$shell_name"
} # }}}

buffer_kernel() # {{{
{
	kernel="$(uname -r)"
	save_to_buffer 'kernel' "$kernel"
} # }}}

buffer_arch() # {{{
{
	architecture="$(uname -m)"
	save_to_buffer 'arch' "$architecture"
} # }}}

buffer_libc() # {{{
{
	if [ -e '/lib/ld-musl-x86_64.so.1' ]; then
		libc='musl'
	elif [ -e '/lib64/ld-linux-x86-64.so.2' ]; then
		libc='glibc'
	else
		libc='unknown'
	fi
	save_to_buffer 'libc' "$libc"
} # }}}

buffer_init() # {{{
{
	init="$(cat /proc/1/comm)"
	if [ "$init" = 'init' ]; then
		init="$(basename "$(readlink -f /sbin/init)")"
	fi
	save_to_buffer 'init' "$init"
} # }}}

buffer_ram_usage() # {{{
{
	mib_total_ram="$(cat /proc/meminfo | grep MemTotal | awk '{ print $2 / 1024 }')"
	mib_available_ram="$(cat /proc/meminfo | grep MemAvailable | awk '{ print $2 / 1024 }')"
	mib_ram_usage="$(printf '%s - %s\n' "$mib_total_ram" "$mib_available_ram" | bc)"
	printf '%-10s : %sMiB/%sMiB\n' 'memory' "$mib_ram_usage" "$mib_total_ram" >> "$buffer"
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
				if [ -z "${2:-}" ]; then
					printf "hltfetch: ERROR: '--logo' must have a value\n" >&2
					exit 1
				fi
				if [ ! -f "$LOGOS/$2.txt" ]; then
					printf "hltfetch: ERROR: '--logo': logo '%s' not found\n" "$2" >&2
					exit 1
				fi
				logo="$2.txt"
				shift 2
				;;
			'--spacing'|'-S')
				if [ -z "${2:-}" ]; then
					printf "hltfetch: ERROR: '--spacing' must have a value\n" >&2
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
				printf "hltfetch: ERROR: invalid argument '%s'\n" "$1" >&2
				exit 1
				;;
		esac
	done

	# Getting the logo

	os_id="$(grep '^ID=' /etc/os-release | cut -d'=' -f2 | tr -d "'\"")"

	if [ -f "$LOGOS/$os_id.txt" ]; then
		logo="$os_id.txt"
	fi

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
