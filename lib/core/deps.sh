#!/usr/bin/env bash

#
# Resolve Toolkit
# Copyright (C) 2026 KeyOneRD
#
# GNU GPL v3 header...
#

##################################################
#
# File: deps.sh
#
# Description:
#   Dependency detection and capability checks.
#
# Notes:
#   - Depends on utils.sh and logging.sh.
#   - Safe to source multiple times.
#
##################################################

[[ -n "${_RTK_DEPS_LOADED:-}" ]] && return 0
readonly _RTK_DEPS_LOADED=1

##################################################
# Detect Distribution
##################################################

_RTK_DEPS_DISTRO="unknown"

rtk_deps_detect_distro() {
    if [[ -f /etc/os-release ]]; then
        # shellcheck disable=SC1091
        source /etc/os-release
        _RTK_DEPS_DISTRO="${ID:-unknown}"
    fi
}

##################################################
# Check if Command Exists
##################################################

rtk_deps_has() {
    local cmd="${1:?command required}"
    rtk_utils_command_exists "$cmd"
}

##################################################
# Require Command
##################################################

rtk_deps_require() {
    local cmd="${1:?command required}"
    local package_hint="${2:-$cmd}"

    if ! rtk_deps_has "$cmd"; then
        rtk_log_error "deps" "Missing dependency: $cmd"
        _rtk_deps_print_install_hint "$package_hint"
        return "$RTK_EXIT_DEPENDENCY"
    fi
}

##################################################
# Require Minimum Version (basic implementation)
##################################################

rtk_deps_require_version() {
    local cmd="${1:?command required}"
    local min_version="${2:?minimum version required}"

    if ! rtk_deps_has "$cmd"; then
        rtk_log_error "deps" "Missing dependency: $cmd"
        return "$RTK_EXIT_DEPENDENCY"
    fi

    # Very basic version check (assumes --version output)
    local version
    version="$("$cmd" --version 2>/dev/null | head -n1 | grep -oE '[0-9]+(\.[0-9]+)+')"

    if [[ -z "$version" ]]; then
        rtk_log_warn "deps" "Could not determine version of $cmd"
        return 0
    fi

    if [[ "$version" < "$min_version" ]]; then
        rtk_log_error "deps" "$cmd version $version is lower than required $min_version"
        return "$RTK_EXIT_DEPENDENCY"
    fi
}

##################################################
# Install Hints
##################################################

_rtk_deps_print_install_hint() {
    local package="${1:?package required}"

    rtk_deps_detect_distro

    case "$_RTK_DEPS_DISTRO" in
        fedora)
            printf "  Install with: sudo dnf install %s\n" "$package"
            ;;
        ubuntu|debian)
            printf "  Install with: sudo apt install %s\n" "$package"
            ;;
        arch)
            printf "  Install with: sudo pacman -S %s\n" "$package"
            ;;
        *)
            printf "  Please install package: %s\n" "$package"
            ;;
    esac
}
