cmd_help() {
    if [[ $# -ne 0 ]]; then
        invalid_args
    fi
    printf 'Usage: %s <subcommand> [arguments]\n' "$NAME"
    printf 'Subcommands:\n'
    local fmt='  %-20s %-20s\n'
    printf "$fmt" 'scan' 'Identify suspicious processes'
    printf "$fmt" 'status' 'Display system information'
    printf "$fmt" 'metrics' 'Display system metrics'
    printf "$fmt" 'processes' 'Display the five most CPU-intensive processes'
    printf "$fmt" 'inspect <pid>' 'Inspect a specific process'
    printf "$fmt" 'network' 'Display port and connection information; requires root'
    printf "$fmt" 'network snapshot' 'Take a snapshot of current port and connection information; requires root'
    printf "$fmt" 'network diff' 'Checks for changes between two most recent snapshots; minimum two snapshots must have been taken; requires root'
    printf "$fmt" 'version' "Display $NAME version"
    printf "$fmt" 'help' 'Display this help message'

    return "$EXIT_OK"
}
