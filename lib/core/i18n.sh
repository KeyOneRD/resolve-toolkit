#!/usr/bin/env bash

#
# Resolve Toolkit
# Copyright (C) 2026 KeyOneRD
#
# GNU GPL v3 header...
#

##################################################
#
# File: i18n.sh
#
# Description:
#   Internationalization engine.
#
# Notes:
#   - Requires Bash 4+ (associative arrays).
#   - Depends on config.sh and utils.sh.
#   - Safe to source multiple times.
#
##################################################

[[ -n "${_RTK_I18N_LOADED:-}" ]] && return 0
readonly _RTK_I18N_LOADED=1

##################################################
# Internal State
##################################################

declare -gA _RTK_I18N_DATA=()
_RTK_I18N_LOCALE="en"

##################################################
# Initialize Locale
##################################################

rtk_i18n_init() {
    local locale
    locale="$(rtk_config_get "general" "language" "en")"

    if [[ -n "$locale" ]]; then
        _RTK_I18N_LOCALE="$locale"
    fi
}

##################################################
# Load Language File
##################################################

rtk_i18n_load_file() {
    local locale="${1:?locale required}"
    local file="${2:?file required}"

    [[ -f "$file" ]] || return 0

    local line key value

    while IFS= read -r line || [[ -n "$line" ]]; do
        line="$(rtk_utils_trim "$line")"

        [[ -z "$line" || "$line" == \#* ]] && continue

        if [[ "$line" =~ ^([^=]+)=(.*)$ ]]; then
            key="$(rtk_utils_trim "${BASH_REMATCH[1]}")"
            value="$(rtk_utils_trim "${BASH_REMATCH[2]}")"
            _RTK_I18N_DATA["$locale.$key"]="$value"
        fi
    done < "$file"
}

##################################################
# Load Module Language
##################################################

rtk_i18n_load_module() {
    local module="${1:?module required}"

    local base_dir="lang"
    local locale="$_RTK_I18N_LOCALE"

    # Load English fallback first
    rtk_i18n_load_file "en" "$base_dir/en/$module.lang"

    # Load selected locale
    if [[ "$locale" != "en" ]]; then
        rtk_i18n_load_file "$locale" "$base_dir/$locale/$module.lang"
    fi
}

##################################################
# Translate
##################################################

rtk_i18n() {
    local key="${1:?key required}"
    shift || true

    local locale="$_RTK_I18N_LOCALE"
    local value=""
    local formatted=""

    # Try locale
    if [[ -v _RTK_I18N_DATA["$locale.$key"] ]]; then
        value="${_RTK_I18N_DATA[$locale.$key]}"
    elif [[ -v _RTK_I18N_DATA["en.$key"] ]]; then
        value="${_RTK_I18N_DATA[en.$key]}"
    else
        value="$key"
    fi

    if (( $# > 0 )); then
        # shellcheck disable=SC2059
        printf -v formatted "$value" "$@"
        printf "%s\n" "$formatted"
    else
        printf "%s\n" "$value"
    fi
}
