#!/usr/bin/env bash
#
# convert2ulaw.sh - Audio Conversion Script for AllStarLink
#
# Purpose: Converts audio files to μ-law (u-law) encoded format suitable for
#          telecommunication systems, particularly AllStarLink radio networks.
#
# Usage: ./convert2ulaw.sh [-f] [-s] [-g] [-D] <input_audio_file> [output_filename]
#
# Options:
#   -f    Force overwrite of output file if it exists
#   -s    Strip leading and trailing silence (default: off)
#   -g    Enable gain normalization (default: off)
#   -D    Delete input file after successful conversion (default: off)
#
# Environment Variables (for silence and gain configuration):
#   CONVERT_SILENCE_DURATION     : Silence duration in seconds (default: 0.15)
#   CONVERT_SILENCE_THRESHOLD    : Silence threshold percentage (default: 0.5)
#   CONVERT_NORM_DB             : Gain normalization level in dB (optional, e.g., -3)
#
# Parameters:
#   input_audio_file    Path to the source audio file (required)
#   output_filename     Name of the output file (optional, defaults to <input>.ul)
#
# Output:
#   - Sample Rate: 8000 Hz (telephony standard)
#   - Channels: 1 (mono)
#   - Encoding: μ-law (G.711 standard)
#   - Format: Raw audio data (.ul extension)
#
# Requirements:
#   - SoX (Sound eXchange) must be installed
#   - Install with: sudo apt install sox
#
# Examples:
#   ./convert2ulaw.sh announcement.wav
#   ./convert2ulaw.sh announcement.mp3 custom_name.ul
#   ./convert2ulaw.sh -f -s -g announcement.wav existing_file.ul
#   ./convert2ulaw.sh -D announcement.wav  # Delete input after conversion
#   ./convert2ulaw.sh -s announcement.mp3 custom_name.ul
#
#   # With custom silence settings via environment variables:
#   CONVERT_SILENCE_DURATION=0.1 CONVERT_SILENCE_THRESHOLD=1% ./convert2ulaw.sh -s input.wav
#
# Error Handling:
#   - Validates input file existence and readability
#   - Prevents accidental overwrites (unless -f flag used)
#   - Checks SoX availability
#   - Reports conversion failures
#
set -euo pipefail

# Force overwrite flag (0 = no overwrite, 1 = force overwrite)
FORCE=0

# Strip silence flag (0 = no stripping, 1 = strip silence)
STRIP_SILENCE=0

# Gain normalization flag (0 = no gain, 1 = apply gain normalization)
GAIN_NORMALIZE=0

# Delete input file flag (0 = keep input, 1 = delete input after successful conversion)
DELETE_INPUT=0

# Set silence parameters from environment variables or use defaults
SILENCE_DURATION=${CONVERT_SILENCE_DURATION:-0.15}
SILENCE_THRESHOLD=${CONVERT_SILENCE_THRESHOLD:-0.5%}

# Set gain normalization level from environment variable (optional)
NORM_DB=${CONVERT_NORM_DB:-}

# Validate silence parameters
if [[ ! "${SILENCE_DURATION}" =~ ^[0-9]+(\.[0-9]+)?$ ]]; then
    error "Invalid silence duration: ${SILENCE_DURATION}. Must be a positive number."
fi

if [[ ! "${SILENCE_THRESHOLD}" =~ ^[0-9]+(\.[0-9]+)?%?$ ]]; then
    error "Invalid silence threshold: ${SILENCE_THRESHOLD}. Must be a number optionally followed by %."
fi

# Validate normalization level if provided
if [[ -n "${NORM_DB}" ]]; then
    if [[ ! "${NORM_DB}" =~ ^-?[0-9]+(\.[0-9]+)?$ ]]; then
        error "Invalid normalization level: ${NORM_DB}. Must be a number (negative, or 0 dB)."
    fi
    # Convert to float for range checking
    if (( $(echo "${NORM_DB} < -96 || ${NORM_DB} > 0" | bc -l 2>/dev/null || echo "1") )); then
        error "Invalid normalization level: ${NORM_DB}. Must be between -96 dB and 0 dB."
    fi
fi

# Display usage information and exit
usage() {
    cat <<EOF
Usage: $0 [-f] [-s] [-g] [-D] <input_audio_file> [output_filename]

Options:
  -f    Overwrite output file if it exists
  -s    Strip leading and trailing silence (default: off)
  -g    Enable gain normalization (default: off)
  -D    Delete input file after successful conversion (default: off)
EOF
    exit 1
}

# Error handling function - displays error message and exits
error() {
    echo "Error: ${*}" >&2
    exit 2
}

# Parse command line options using getopts
while getopts ":fsgD" opt; do
    case "${opt}" in
        f) FORCE=1 ;;  # Set force flag if -f option is provided
        s) STRIP_SILENCE=1 ;;  # Set strip silence flag if -s option is provided
        g) GAIN_NORMALIZE=1 ;;  # Set gain normalization flag if -g option is provided
        D) DELETE_INPUT=1 ;;  # Set delete input flag if -D option is provided
        *) usage ;;    # Show usage for any other option
    esac
done
shift $((OPTIND - 1))  # Shift processed options away, leaving arguments

# Validate argument count: must have 1 or 2 arguments (input file and optional output file)
[[ $# -ge 1 && $# -le 2 ]] || usage

# Check if SoX is available on the system
command -v sox >/dev/null 2>&1 || error "sox is not installed. Install it with: sudo apt install sox"

# Set input and output file variables
INPUT_FILE=$1
OUTPUT_FILE=${2:-"${INPUT_FILE%.*}.ul"}  # Default output: same name with .ul extension

# Validate input file exists and is readable, and is not empty
[[ -f "${INPUT_FILE}" ]] || error "Input file does not exist: ${INPUT_FILE}"
[[ -r "${INPUT_FILE}" ]] || error "Input file is not readable: ${INPUT_FILE}"
[[ -s "${INPUT_FILE}" ]] || error "Input file is empty: ${INPUT_FILE}"

# Check if we can write to the output directory
OUTPUT_DIR=$(dirname "${OUTPUT_FILE}")
[[ -w "${OUTPUT_DIR}" ]] || error "Cannot write to output directory: ${OUTPUT_DIR}"

# Check if output file exists and prevent overwrite unless -f flag is used
if [[ -e "${OUTPUT_FILE}" && $FORCE -ne 1 ]]; then
    error "Output file already exists: ${OUTPUT_FILE} (use -f to overwrite)"
fi

# Create temporary file in the same directory as output for atomic move
TEMP_FILE=$(mktemp "${OUTPUT_DIR}/.$(basename "${OUTPUT_FILE}").tmp.XXXXXX.ul")

# Cleanup function to remove temp file on exit or error
cleanup() {
    if [[ -f "${TEMP_FILE}" ]]; then
        rm -f -- "${TEMP_FILE}" 2>/dev/null || true
    fi
}

# Set trap to cleanup on script exit, error, or interrupt
trap cleanup EXIT INT TERM

# Set SoX command arguments based on silence stripping and gain options
SOX_SILENCE_ARGS=""
if [[ ${STRIP_SILENCE} -eq 1 ]]; then
    SOX_SILENCE_ARGS="silence 1 ${SILENCE_DURATION} ${SILENCE_THRESHOLD} reverse silence 1 ${SILENCE_DURATION} ${SILENCE_THRESHOLD} reverse"
fi

SOX_GAIN_ARGS=""
if [[ ${GAIN_NORMALIZE} -eq 1 ]]; then
    if [[ -n "${NORM_DB}" ]]; then
        SOX_GAIN_ARGS="gain --norm=${NORM_DB}"
    else
        SOX_GAIN_ARGS="gain --norm"
    fi
fi

# Perform audio conversion using SoX with the following parameters:
# -r 8000     : Sample rate 8000 Hz (telephony standard)
# -c 1        : 1 channel (mono)
# -e u-law    : μ-law encoding (G.711 standard)
# -t raw      : Raw audio format (no header)
# silence... : Remove leading and trailing silence (if -s flag used)
# gain -n     : Normalize audio gain to prevent clipping (if -g flag used)
if ! SOX_ERROR=$(
    sox "${INPUT_FILE}" \
        -r 8000 \
        -c 1 \
        -e u-law \
        -t raw \
        "${TEMP_FILE}" \
        ${SOX_SILENCE_ARGS} \
        ${SOX_GAIN_ARGS} \
        2>&1
); then
    error "Conversion failed for '${INPUT_FILE}': ${SOX_ERROR}"
fi

# Verify temp file was created successfully
[[ -f "${TEMP_FILE}" ]] || error "Temporary file was not created: ${TEMP_FILE}"
[[ -s "${TEMP_FILE}" ]] || error "Temporary file is empty: ${TEMP_FILE}"

# Atomically move temp file to final destination
if ! mv -- "${TEMP_FILE}" "${OUTPUT_FILE}"; then
    error "Failed to move temporary file to final destination: ${TEMP_FILE} -> ${OUTPUT_FILE}"
fi

# Clear the trap since we successfully completed
trap - EXIT INT TERM

# Delete input file if -D flag was used
if [[ ${DELETE_INPUT} -eq 1 ]]; then
    if ! rm -f -- "${INPUT_FILE}"; then
        echo "Warning: Failed to delete input file: ${INPUT_FILE}" >&2
    else
        echo "Input file deleted: ${INPUT_FILE}"
    fi
fi

# Display success message and output file location
echo "Conversion successful. Output file: ${OUTPUT_FILE}"
exit 0