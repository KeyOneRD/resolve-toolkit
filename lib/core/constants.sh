#!/usr/bin/env bash
# shellcheck disable=SC2034 # Global constants intentionally unused in this file

# Resolve Toolkit
# Copyright (C) 2026 KeyOneRD
#
# This program is free software: you can redistribute it and/or modify
# it under the terms of the GNU General Public License as published by
# the Free Software Foundation, either version 3 of the License,
# either version 3 of the License, or (at your option) any later version.
#
# This program is distributed in the hope that it will be useful,
# but WITHOUT ANY WARRANTY; without even the implied warranty of
# MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE.
# See the GNU General Public License for more details.
#
# You should have received a copy of the GNU General Public License
# along with this program. If not, see <https://www.gnu.org/licenses/>.
#


##################################################
#
# File: constants.sh
#
# Description:
#   Defines global constants and exit codes used
#   across the Resolve Toolkit core framework.
#
# Notes:
#   - This file must not depend on any other core file.
#   - Must be safe to source multiple times.
#
##################################################

# Guard to prevent double loading
[[ -n "${_RTK_CONSTANTS_LOADED:-}" ]] && return 0
readonly _RTK_CONSTANTS_LOADED=1

##################################################
# Application Metadata
##################################################

readonly RTK_APP_NAME="resolve-toolkit"
readonly RTK_APP_DISPLAY_NAME="Resolve Toolkit"

##################################################
# Exit Codes
##################################################

readonly RTK_EXIT_SUCCESS=0
readonly RTK_EXIT_ERROR=1
readonly RTK_EXIT_USAGE=2
readonly RTK_EXIT_DEPENDENCY=3
readonly RTK_EXIT_CONFIG=4
readonly RTK_EXIT_NOT_FOUND=5
readonly RTK_EXIT_PERMISSION=6
readonly RTK_EXIT_CONVERSION=7
readonly RTK_EXIT_GPU=8
readonly RTK_EXIT_CANCELLED=10
readonly RTK_EXIT_UNSUPPORTED=11

##################################################
# Logging Levels (Numeric for Comparison)
##################################################

readonly RTK_LOG_LEVEL_DEBUG=0
readonly RTK_LOG_LEVEL_INFO=1
readonly RTK_LOG_LEVEL_SUCCESS=2
readonly RTK_LOG_LEVEL_WARNING=3
readonly RTK_LOG_LEVEL_ERROR=4
