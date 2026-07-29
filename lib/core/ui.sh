#!/usr/bin/env bash

#
# Resolve Toolkit
# Copyright (C) 2026 KeyOneRD
#
# GNU GPL v3 header...
#

##################################################
#
# File: ui.sh
#
# Description:
#   Minimal UI primitives for Resolve Toolkit.
#
# Notes:
#   - Depends on theme.sh and utils.sh.
#   - Uses semantic icons and colors.
#   - Safe to source multiple times.
#
##################################################

[[ -n "${_RTK_UI_LOADED:-}" ]] && return 0
readonly _RTK_UI_LOADED=1

##################################################
# Icons
##################################################

readonly _RTK_UI_ICON_INFO="ℹ"
readonly _RTK_UI_ICON_SUCCESS="✓"
readonly _RTK_UI_ICON_WARN="⚠"
readonly _RTK_UI_ICON_ERROR="✗"

##################################################
# Basic Output
##################################################

rtk_ui_blank() {
    printf "\n"
}

rtk_ui_divider() {
    local width="${1:-60}"
    local i
    for (( i = 0; i < width; i++ )); do
        printf "─"
    done
    printf "\n"
}

##################################################
# Header and Banner
##################################################

rtk_ui_header() {
    local title="${1:?title required}"
    local color

    color="$(rtk_theme_color "header")"

    printf "%s%s%s\n" "$color" "$title" "$(rtk_theme_reset)"
    rtk_ui_divider "${#title}"
}

rtk_ui_banner() {
    local color
    color="$(rtk_theme_color "primary")"

    printf "%s┌──────────────────────────────────────────────────┐%s\n" \
        "$color" "$(rtk_theme_reset)"
    printf "%s│             %s v0.1.0                    │%s\n" \
        "$color" "$RTK_APP_DISPLAY_NAME" "$(rtk_theme_reset)"
    printf "%s│    Professional workflows for Linux creators    │%s\n" \
        "$color" "$(rtk_theme_reset)"
    printf "%s└──────────────────────────────────────────────────┘%s\n" \
        "$color" "$(rtk_theme_reset)"
}

##################################################
# Semantic Messages
##################################################

rtk_ui_info() {
    local message="${1:-}"
    local color
    color="$(rtk_theme_color "info")"

    printf "  %s%s%s %s\n" "$color" "$_RTK_UI_ICON_INFO" "$(rtk_theme_reset)" "$message"
}

rtk_ui_success() {
    local message="${1:-}"
    local color
    color="$(rtk_theme_color "success")"

    printf "  %s%s%s %s\n" "$color" "$_RTK_UI_ICON_SUCCESS" "$(rtk_theme_reset)" "$message"
}

rtk_ui_warn() {
    local message="${1:-}"
    local color
    color="$(rtk_theme_color "warning")"

    printf "  %s%s%s %s\n" "$color" "$_RTK_UI_ICON_WARN" "$(rtk_theme_reset)" "$message"
}

rtk_ui_error() {
    local message="${1:-}"
    local color
    color="$(rtk_theme_color "error")"

    printf "  %s%s%s %s\n" "$color" "$_RTK_UI_ICON_ERROR" "$(rtk_theme_reset)" "$message" >&2
}
