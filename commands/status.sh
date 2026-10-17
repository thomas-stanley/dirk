cmd_status() {
    if [[ $# -ne 0 ]]; then
        invalid_args
    fi

    local users
    printf 'Hostname: %s\n' "$(hostname)"
    printf 'Kernel: %s\n' "$(uname -s)"
    printf 'Architecture: %s\n' "$(uname -m)"
    printf 'Uptime: %s\n' "$(uptime -p)"
    users=$(who -q)
    users="${users%%$'\n'*}"
    printf 'Users: %s\n' "$users"
    return "$EXIT_OK"
}

