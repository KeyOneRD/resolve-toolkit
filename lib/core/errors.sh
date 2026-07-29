#!/usr/bin/env bash

#
# Resolve Toolkit
# Copyright (C) 2026 KeyOneRD
#
# GNU GPL v3 header...
#

##################################################
#
# File: errors.sh
#
# Description:
#   Global error and signal handling utilities.
#
# Notes:
#   - Does not depend on logging (avoid circular dependency).
#   - Traps are configured in bootstrap.sh.
#   - Must be safe to source multiple times.
#
##################################################

# Guard to prevent double loading
[[ -n "${_RTK_ERRORS_LOADED:-}" ]] && return 0
readonly _RTK_ERRORS_LOADED=1

##################################################
# Internal State
##################################################

readonly _RTK_DEFAULT_ERROR_MESSAGE="An unexpected error occurred."

##################################################
# Basic Error Output
##################################################

# rtk_errors_print
# Prints an error message to stderr.
rtk_errors_print() {
    local message="${1:-$_RTK_DEFAULT_ERROR_MESSAGE}"
    printf "ERROR: %s\n" "$message" >&2
}

##################################################
# Global Error Handler
##################################################

# _rtk_error_handler
# Arguments:
#   $1 - exit code
#   $2 - source file
#   $3 - line number
#   $4 - function name
_rtk_error_handler() {
    local exit_code="${1:-1}"
    local source_file="${2:-unknown}"
    local line_number="${3:-0}"
    local function_name="${4:-main}"

    printf "ERROR: Unhandled error (code %s)\n" "$exit_code" >&2
    printf "Location: %s:%s (%s)\n" \
        "$source_file" \
        "$line_number" \
        "$function_name" >&2

    exit "$exit_code"
}

##################################################
# Interrupt Handler
##################################################

# _rtk_interrupt_handler
# Handles SIGINT and SIGTERM gracefully.
_rtk_interrupt_handler() {
    printf "\nOperation cancelled by user.\n" >&2
    exit 130
}

##################################################
# Cleanup Handler
##################################################

# _rtk_cleanup_handler
# Placeholder for future cleanup logic.
_rtk_cleanup_handler() {
    :
}
