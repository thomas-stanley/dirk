
readonly EXIT_OK=0
readonly EXIT_WARNING=1
readonly EXIT_CRITICAL=2
readonly EXIT_ERROR=3

timestamp() {
    date -u '+%Y-%m-%dT%H:%M:%SZ'
}

log_info() {
    if [[ $# -eq 0 ]]; then
        printf 'log_info: message required\n' >&2
        return 1
    fi
    printf '%s [INFO] %s\n' "$(timestamp)" "$*"
}

log_warning() {
    if [[ $# -eq 0 ]]; then
        printf 'log_warning: message required\n' >&2
        return 1
    fi
    printf '%s [WARN] %s\n' "$(timestamp)" "$*" >&2
}

log_error() {
    if [[ $# -eq 0 ]]; then
        printf 'log_error: message required\n' >&2
        return 1
    fi
    printf '%s [ERROR] %s\n' "$(timestamp)" "$*" >&2
}

apoptose() {
    log_error "$*"
    exit "$EXIT_ERROR"
}

invalid_args() {
    apoptose "Invalid number of arguments. Try '$NAME help' for usage information."
}