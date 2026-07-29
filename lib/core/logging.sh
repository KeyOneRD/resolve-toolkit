#!/usr/bin/env bash

#
# Resolve Toolkit
# Copyright (C) 2026 KeyOneRD
#
# GNU GPL v3 header...
#

##################################################
#
# File: logging.sh
#
# Description:
#   Core logging system for Resolve Toolkit.
#
# Notes:
#   - Depends on constants.sh and utils.sh.
#   - Must not depend on config or i18n (yet).
#   - Safe to source multiple times.
#
##################################################

# Guard
[[ -n "${_RTK_LOGGING_LOADED:-}" ]] && return 0
readonly _RTK_LOGGING_LOADED=1

##################################################
# Internal State
##################################################

# Default log level (INFO)
RTK_LOG_LEVEL_CURRENT=$RTK_LOG_LEVEL_INFO

##################################################
# Log Level Setter
##################################################

rtk_log_set_level() {
    local level="${1:?log level required}"
    RTK_LOG_LEVEL_CURRENT="$level"
}

##################################################
# Internal Color Helpers
##################################################

_rtk_log_color() {
    local level="$1"

    if ! rtk_utils_is_tty; then
        return
    fi

    case "$level" in
        "$RTK_LOG_LEVEL_DEBUG")   printf "\033[2m" ;;   # Dim
        "$RTK_LOG_LEVEL_INFO")    printf "\033[36m" ;;  # Cyan
        "$RTK_LOG_LEVEL_SUCCESS") printf "\033[32m" ;;  # Green
        "$RTK_LOG_LEVEL_WARNING") printf "\033[33m" ;;  # Yellow
        "$RTK_LOG_LEVEL_ERROR")   printf "\033[31m" ;;  # Red
    esac
}

_rtk_log_reset() {
    if rtk_utils_is_tty; then
        printf "\033[0m"
    fi
}

##################################################
# Core Logger
##################################################

_rtk_log() {
    local level="${1:?level required}"
    local module="${2:?module required}"
    local message="${3:-}"

    if (( level < RTK_LOG_LEVEL_CURRENT )); then
        return 0
    fi

    _rtk_log_color "$level"
    printf "[%s] %s\n" "$module" "$message"
    _rtk_log_reset
}

##################################################
# Public Logging API
##################################################

rtk_log_debug() {
    _rtk_log "$RTK_LOG_LEVEL_DEBUG" "$1" "$2"
}

rtk_log_info() {
    _rtk_log "$RTK_LOG_LEVEL_INFO" "$1" "$2"
}

rtk_log_success() {
    _rtk_log "$RTK_LOG_LEVEL_SUCCESS" "$1" "$2"
}

rtk_log_warn() {
    _rtk_log "$RTK_LOG_LEVEL_WARNING" "$1" "$2"
}

rtk_log_error() {
    _rtk_log "$RTK_LOG_LEVEL_ERROR" "$1" "$2" >&2
}
