#!/usr/bin/env bash

#
# Resolve Toolkit
# GNU GPL v3 header...
#

##################################################
#
# File: bootstrap.sh
#
# Description:
#   Application bootstrap and initialization.
#
# Notes:
#   - This is the entry initialization sequence.
#   - Assumes all core modules are already sourced.
#
##################################################

[[ -n "${_RTK_BOOTSTRAP_LOADED:-}" ]] && return 0
readonly _RTK_BOOTSTRAP_LOADED=1

##################################################
# Bash Version Check
##################################################

_rtk_bootstrap_check_bash_version() {
    local required_major=4
    local required_minor=4

    if (( BASH_VERSINFO[0] < required_major )) ||
       (( BASH_VERSINFO[0] == required_major && BASH_VERSINFO[1] < required_minor )); then
        printf "ERROR: Bash %d.%d or higher is required.\n" \
            "$required_major" "$required_minor" >&2
        printf "Current version: %s\n" "$BASH_VERSION" >&2
        exit 1
    fi
}

##################################################
# Strict Mode
##################################################

set -Eeuo pipefail
IFS=$'\n\t'

##################################################
# Trap Configuration
##################################################

trap '_rtk_error_handler $? "${BASH_SOURCE[0]}" ${LINENO} "${FUNCNAME[0]:-main}"' ERR
trap '_rtk_cleanup_handler' EXIT
trap '_rtk_interrupt_handler' INT TERM

##################################################
# Initialization Sequence
##################################################

rtk_bootstrap() {
    # Load configuration (if file exists)
    _rtk_bootstrap_check_bash_version

    local config_dir="${XDG_CONFIG_HOME:-$HOME/.config}/resolve-toolkit"
    local config_file="$config_dir/config.conf"

    # Ensure config directory exists
    mkdir -p "$config_dir"
    
    rtk_config_load "$config_file"

    # Initialize i18n
    rtk_i18n_init

    # Load theme
    rtk_theme_load

    # Set logging level from config
    local log_level
    log_level="$(rtk_config_get "logging" "level" "$RTK_LOG_LEVEL_INFO")"
    rtk_log_set_level "$log_level"

    # Run CLI
    rtk_cli_run "$@"
}
