#!/usr/bin/env bash

#
# Resolve Toolkit
# Copyright (C) 2026 KeyOneRD
#
# GNU GPL v3 header...
#

##################################################
#
# File: theme.sh
#
# Description:
#   Theme engine for Resolve Toolkit.
#
# Notes:
#   - Supports 256-color ANSI codes.
#   - Safe to source multiple times.
#   - Depends on config.sh and utils.sh.
#
##################################################

[[ -n "${_RTK_THEME_LOADED:-}" ]] && return 0
readonly _RTK_THEME_LOADED=1

##################################################
# Internal State
##################################################

declare -gA _RTK_THEME_DATA=()
_RTK_THEME_CURRENT="dark"

##################################################
# Load Theme File
##################################################

rtk_theme_load() {
    local theme_name
    theme_name="$(rtk_config_get "general" "theme" "dark")"

    _RTK_THEME_CURRENT="$theme_name"

    local theme_file="config/themes/${theme_name}.theme"

    [[ -f "$theme_file" ]] || return 0

    local line key value

    while IFS= read -r line || [[ -n "$line" ]]; do
        line="$(rtk_utils_trim "$line")"

        [[ -z "$line" || "$line" == \#* ]] && continue

        if [[ "$line" =~ ^([^=]+)=(.*)$ ]]; then
            key="$(rtk_utils_trim "${BASH_REMATCH[1]}")"
            value="$(rtk_utils_trim "${BASH_REMATCH[2]}")"
            _RTK_THEME_DATA["$key"]="$value"
        fi
    done < "$theme_file"
}

##################################################
# Resolve ANSI Color
##################################################

rtk_theme_color() {
    local name="${1:?color name required}"

    # If not TTY, return nothing
    if ! rtk_utils_is_tty; then
        return 0
    fi

    if [[ -v _RTK_THEME_DATA["color.$name"] ]]; then
        local code="${_RTK_THEME_DATA["color.$name"]}"
        printf "\033[38;5;%sm" "$code"
    fi
}

##################################################
# Reset ANSI
##################################################

rtk_theme_reset() {
    if rtk_utils_is_tty; then
        printf "\033[0m"
    fi
}
