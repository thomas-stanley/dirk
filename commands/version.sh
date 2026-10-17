cmd_version() {
    if [[ $# -ne 0 ]]; then
        invalid_args
    fi
    printf 'Version 0.0.1\n'
    return "$EXIT_OK"
}