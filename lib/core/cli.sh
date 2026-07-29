#!/usr/bin/env bash

#
# Resolve Toolkit
# GNU GPL v3 header...
#

##################################################
#
# File: cli.sh
#
# Description:
#   Minimal CLI router for Resolve Toolkit v0.1.
#
# Notes:
#   - Depends on core modules.
#   - No module system yet.
#   - Safe to source multiple times.
#
##################################################

[[ -n "${_RTK_CLI_LOADED:-}" ]] && return 0
readonly _RTK_CLI_LOADED=1

##################################################
# Version
##################################################

rtk_cli_show_version() {
    printf "%s %s\n" "$RTK_APP_NAME" "$(cat VERSION 2>/dev/null || printf "0.1.0")"
}

##################################################
# Help
##################################################

rtk_cli_show_help() {
    rtk_ui_banner
    rtk_ui_blank

    printf "Usage:\n"
    printf "  %s [command] [options]\n\n" "$RTK_APP_NAME"

    printf "Commands:\n"
    printf "  config      Manage configuration\n"
    printf "\nOptions:\n"
    printf "  --help      Show this help message\n"
    printf "  --version   Show version information\n"
}

##################################################
# Config Command
##################################################

rtk_cli_handle_config() {
    local subcommand="${1:-}"
    shift || true

    case "$subcommand" in
        get)
            local section="${1:?section required}"
            local key="${2:?key required}"
            rtk_config_get "$section" "$key"
            ;;
        set)
            local section="${1:?section required}"
            local key="${2:?key required}"
            local value="${3:?value required}"
            rtk_config_set "$section" "$key" "$value"
            rtk_log_success "config" "Updated $section.$key"
            ;;
        list)
            rtk_config_list
            ;;
          *)
            rtk_log_error "cli" "Unknown config subcommand"
            return "$RTK_EXIT_USAGE"
            ;;
    esac
}

##################################################
# Main Router
##################################################

rtk_cli_run() {
    local command="${1:-}"

    case "$command" in
        "" )
            rtk_cli_show_help
            ;;
        --help|-h)
            rtk_cli_show_help
            ;;
        --version|-v)
            rtk_cli_show_version
            ;;
        config)
            shift || true
            rtk_cli_handle_config "$@"
            ;;
        *)
            rtk_log_error "cli" "Unknown command: $command"
            return "$RTK_EXIT_USAGE"
            ;;
    esac
}
