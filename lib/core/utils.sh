#!/usr/bin/env bash
# shellcheck disable=SC2034

#
# Resolve Toolkit
# Copyright (C) 2026 KeyOneRD
#
# This program is free software: you can redistribute it and/or modify
# it under the terms of the GNU General Public License...
#

##################################################
#
# File: utils.sh
#
# Description:
#   Core utility helper functions used across
#   the Resolve Toolkit framework.
#
# Notes:
#   - No external dependencies.
#   - Must not depend on other core modules.
#   - Safe to source multiple times.
#
##################################################

# Guard to prevent double loading
[[ -n "${_RTK_UTILS_LOADED:-}" ]] && return 0
readonly _RTK_UTILS_LOADED=1

##################################################
# Terminal Helpers
##################################################

# rtk_utils_is_tty
# Returns 0 if stdout is a TTY, otherwise 1.
rtk_utils_is_tty() {
    [[ -t 1 ]]
}

##################################################
# Command Helpers
##################################################

# rtk_utils_command_exists
# Checks whether a command exists in PATH.
# Usage: rtk_utils_command_exists "ffmpeg"
rtk_utils_command_exists() {
    local cmd="${1:?command name required}"
    command -v "$cmd" >/dev/null 2>&1
}

##################################################
# Path Helpers
##################################################

# rtk_utils_expand_path
# Expands ~ to $HOME safely.
# Does not perform arbitrary evaluation.
rtk_utils_expand_path() {
    local path="${1:?path required}"

    if [[ "$path" == "~"* ]]; then
        printf "%s\n" "${path/#\~/$HOME}"
    else
        printf "%s\n" "$path"
    fi
}

##################################################
# Validation Helpers
##################################################

# rtk_utils_is_integer
# Returns 0 if argument is a valid integer.
rtk_utils_is_integer() {
    local value="${1:-}"
    [[ "$value" =~ ^-?[0-9]+$ ]]
}

##################################################
# String Helpers
##################################################

# rtk_utils_trim
# Trims leading and trailing whitespace.
rtk_utils_trim() {
    local value="${1:-}"

    # Remove leading whitespace
    value="${value#"${value%%[![:space:]]*}"}"
    # Remove trailing whitespace
    value="${value%"${value##*[![:space:]]}"}"

    printf "%s\n" "$value"
}
