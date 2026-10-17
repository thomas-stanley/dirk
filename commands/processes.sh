cmd_processes() {
    if [[ $# -ne 0 ]]; then
        invalid_args
    fi

    local trunc_cpu status status_code
    local overall_status=0
    local warning_thresh=80
    local critical_thresh=90
    printf 'Processes:\n'
    local fmt='  %-20s %-10s %-5s %-5s %-10s %-20s\n'
    printf "$fmt" 'User' 'PID' 'CPU%' 'MEM%' 'Status' 'Command'
    while read -r user pid cpu mem command; do
        trunc_cpu="${cpu%.*}"
        if [[ "$trunc_cpu" -lt "$warning_thresh" ]]; then
            status='OK'
            status_code="$EXIT_OK"
        elif [[ "$trunc_cpu" -lt "$critical_thresh" ]]; then
            status='WARNING'
            status_code="$EXIT_WARNING"
        else
            status='CRITICAL'
            status_code="$EXIT_CRITICAL"
        fi
        
        if [[ "$status_code" -gt "$overall_status" ]]; then
            overall_status="$status_code"
        fi
        
        printf "$fmt" "$user" "$pid" "$cpu" "$mem" "$status" "$command"
    done < <(ps -eo user,pid,pcpu,pmem,comm --sort=-%cpu --no-headers | head -n 5)

    return "$overall_status"
}
