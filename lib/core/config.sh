#!/usr/bin/env bash

#
# Resolve Toolkit
# Copyright (C) 2026 KeyOneRD
#
# GNU GPL v3 header...
#

##################################################
#
# File: config.sh
#
# Description:
#   Simple INI-style configuration system.
#
# Notes:
#   - Does NOT use `source` (security).
#   - Safe to source multiple times.
#   - Stores config in associative array.
#
##################################################

[[ -n "${_RTK_CONFIG_LOADED:-}" ]] && return 0
readonly _RTK_CONFIG_LOADED=1

##################################################
# Internal Storage
##################################################

declare -gA _RTK_CONFIG_DATA=()

##################################################
# Defaults (v0.1 minimal)
##################################################

_rtk_config_set_defaults() {
    _RTK_CONFIG_DATA["general.language"]="en"
    _RTK_CONFIG_DATA["general.theme"]="dark"
    _RTK_CONFIG_DATA["logging.level"]="$RTK_LOG_LEVEL_INFO"
}

##################################################
# Load Configuration File
##################################################

rtk_config_load() {
    local config_file="${1:-}"

    _rtk_config_set_defaults

    [[ -f "$config_file" ]] || return 0

    local current_section=""
    local line key value

    while IFS= read -r line || [[ -n "$line" ]]; do
        # Trim whitespace
        line="$(rtk_utils_trim "$line")"

        # Skip empty lines and comments
        [[ -z "$line" || "$line" == \#* ]] && continue

        # Section
        if [[ "$line" =~ ^\[(.+)\]$ ]]; then
            current_section="${BASH_REMATCH[1]}"
            continue
        fi

        # Key=Value
        if [[ "$line" =~ ^([^=]+)=(.*)$ ]]; then
            key="$(rtk_utils_trim "${BASH_REMATCH[1]}")"
            value="$(rtk_utils_trim "${BASH_REMATCH[2]}")"
            _RTK_CONFIG_DATA["$current_section.$key"]="$value"
        fi
    done < "$config_file"
}

##################################################
# Get Value
##################################################

rtk_config_get() {
    local section="${1:?section required}"
    local key="${2:?key required}"
    local default="${3:-}"

    local composite="$section.$key"

    if [[ -v _RTK_CONFIG_DATA["$composite"] ]]; then
        printf "%s\n" "${_RTK_CONFIG_DATA[$composite]}"
    else
        printf "%s\n" "$default"
    fi
}

##################################################
# Set Value
##################################################

rtk_config_set() {
    local section="${1:?section required}"
    local key="${2:?key required}"
    local value="${3:?value required}"

    _RTK_CONFIG_DATA["$section.$key"]="$value"

    rtk_config_save
}

##################################################
# Save Configuration to File
##################################################

rtk_config_save() {
    local config_dir="${XDG_CONFIG_HOME:-$HOME/.config}/resolve-toolkit"
    local config_file="$config_dir/config.conf"

    mkdir -p "$config_dir"

    local section
    local key
    local fullkey
    declare -A sections=()

    # Collect sections
    for fullkey in "${!_RTK_CONFIG_DATA[@]}"; do
        section="${fullkey%%.*}"
        sections["$section"]=1
    done

    {
        for section in "${!sections[@]}"; do
            printf "[%s]\n" "$section"

            for fullkey in "${!_RTK_CONFIG_DATA[@]}"; do
                if [[ "$fullkey" == "$section."* ]]; then
                    key="${fullkey#"$section."}"
                    printf "%s = %s\n" "$key" "${_RTK_CONFIG_DATA[$fullkey]}"
                fi
            done

            printf "\n"
        done
    } > "$config_file"
}

##################################################
# Check Existence
##################################################

rtk_config_has() {
    local section="${1:?section required}"
    local key="${2:?key required}"
    local composite="$section.$key"

    [[ -v _RTK_CONFIG_DATA["$composite"] ]]
}

rtk_config_list() {
    local key
    for key in "${!_RTK_CONFIG_DATA[@]}"; do
        printf "%s = %s\n" "$key" "${_RTK_CONFIG_DATA[$key]}"
    done | sort
}
