cmd_inspect() {
    if [[ $# -ne 1 ]]; then
        invalid_args
    fi

    local ppid real_uid main_mem vir_mem threads status
    local pid=$1
    if [[ ! "$pid" =~ ^[0-9]+$ ]] || [[ "$pid" == 0 ]]; then
        apoptose "Invalid PID: $pid"
    fi

    printf 'Process Information:\n'
    local fmt='  %-20s %-20s\n'

    local proc_path="/proc/$pid"
    if [[ ! -r "$proc_path/status" ]]; then
        apoptose "PID $pid does not exist"
    else
        while read -r key value; do
            case "$key" in
                Pid:) pid="$value" ;;
                PPid:) ppid="$value" ;;
                Uid:) real_uid="${value%%[[:space:]]*}" ;;
                VmRSS:) main_mem="$value" ;;
                VmSize:) vir_mem="$value" ;;
                Threads:) threads="$value" ;;
                State:) status="$value" ;;
            esac
        done < "$proc_path/status"
    fi

    local user=$(id -nu "$real_uid")

    if [[ ! -r "$proc_path/cmdline" ]]; then
        apoptose "PID $pid ended while being inspected"
    else
        local cmd=$(tr '\0' ' ' < "$proc_path/cmdline")
    fi

    if [[ ! -r "$proc_path/cwd" ]]; then
        apoptose "PID $pid ended while being inspected"
    else
        local cwd=$(readlink "$proc_path/cwd")
    fi
    
    local files=("$proc_path"/fd/*)
    local open_file_count=0
    if [[ -e "${files[0]}" ]]; then
        open_file_count="${#files[@]}"
    fi

    printf "$fmt" 'PID:' "$pid"
    printf "$fmt" 'PPID:' "$ppid"
    printf "$fmt" 'User:' "$user"
    printf "$fmt" 'Command:' "$cmd"
    printf "$fmt" 'Working Directory:' "$cwd"
    printf "$fmt" 'Open File Count:' "$open_file_count"
    printf "$fmt" 'Memory:' "$main_mem resident, $vir_mem virtual"
    printf "$fmt" 'Threads:' "$threads"
    printf "$fmt" 'State:' "$status"
    return "$EXIT_OK"
}
