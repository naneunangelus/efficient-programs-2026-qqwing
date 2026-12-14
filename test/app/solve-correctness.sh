#!/usr/bin/env bash
# qqwing - Sudoku solver and generator
# Copyright (C) 2026 Stephen Ostermiller
#
# This program is free software; you can redistribute it and/or modify
# it under the terms of the GNU General Public License as published by
# the Free Software Foundation; either version 2 of the License, or
# (at your option) any later version.
#
# This program is distributed in the hope that it will be useful,
# but WITHOUT ANY WARRANTY; without even the implied warranty of
# MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE.  See the
# GNU General Public License for more details.
#
# You should have received a copy of the GNU General Public License along
# with this program; if not, write to the Free Software Foundation, Inc.,
# 51 Franklin Street, Fifth Floor, Boston, MA 02110-1301 USA.

set -o pipefail

# The file `test_puzzles` used for correctness testing is taken from `https://github.com/t-dillon/tdoku/blob/master/test/test_puzzles`. The license can be found under `./test/app/LICENSE_t-dillon_tdoku`.
file=./test/app/test_puzzles
failures=0
line_no=0

while IFS= read -r line || [[ -n $line ]]; do
	((line_no++))
	line=${line%$'\r'} # Handle CRLF files.
	[[ -z $line ]] && continue

	colons=${line//[^:]/}
	if (( ${#colons} != 1 && ${#colons} != 2 )); then
		printf 'Line %d: expected 2 or 3 fields; skipped\n' "$line_no" >&2
		((failures++))
		continue
	fi

	IFS=: read -r puzzle expected solution <<< "$line"

	if [[ ! $expected =~ ^[0-9]+$ ]]; then
		printf 'Line %d: invalid expected count; skipped\n' "$line_no" >&2
		((failures++))
		continue
	fi

	# QQWING is a command string set by the harness (for example, "java -jar ...").
	output=$(printf '%s\n' "$puzzle" |
		eval "$QQWING --solve --nosolution --count-solutions") || {
			printf 'Line %d: qqwing count command failed\n' "$line_no" >&2
			((failures++))
			continue
		}

	if [[ $output == *"The solution to the puzzle is unique."* ]]; then
		actual=1
	elif [[ $output == *"There are no solutions to the puzzle."* ]]; then
		actual=0
	elif [[ $output =~ ([0-9]+)[[:space:]]+solutions?[[:space:]]+to[[:space:]]+the[[:space:]]+puzzle ]]; then
		actual=${BASH_REMATCH[1]}
	else
		printf 'Line %d: could not extract solution count from: %s\n' \
			"$line_no" "$output" >&2
		failures=$((failures + 1))
		continue
	fi

	if [[ $actual != "$expected" ]]; then
		printf 'Line %d: count mismatch (expected %s, got %s)\n' \
			"$line_no" "$expected" "$actual" >&2
		((failures++))
		continue
	fi

	if [[ $actual == 1 && -n $solution ]]; then
		output=$(printf '%s\n' "$puzzle" | eval "$QQWING --solve --one-line") || {
			printf 'Line %d: qqwing solve command failed\n' "$line_no" >&2
			((failures++))
			continue
		}

		if [[ $output =~ (^|$'\n')([0-9]{81})($|$'\n') ]]; then
			actual_solution=${BASH_REMATCH[2]}
		else
			printf 'Line %d: could not extract an 81-digit solution\n' "$line_no" >&2
			((failures++))
			continue
		fi

		if [[ $actual_solution != "$solution" ]]; then
			printf 'Line %d: solution mismatch\n    Expected: %s\n    Actual:   %s\n' \
				"$line_no" "$solution" "$actual_solution" >&2
			((failures++))
			continue
		fi
	fi
done < "$file"

if (( failures )); then
	printf '%d test(s) failed\n' "$failures" >&2
	exit 1
fi

echo "All tests passed"
