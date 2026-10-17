cmd_metrics() {
    if [[ $# -ne 0 ]]; then
        invalid_args
    fi

    local relative_used status status_code mem_total mem_available mem_used usage
    local overall_status=0
    read -r load_1min load_5min load_15min process_counts _ < /proc/loadavg
    printf 'Load Average:\n'
    local fmt='  %-10s %-10s\n'
    printf "$fmt" 'Interval' 'Load' 
    printf "$fmt" '1 min' "$load_1min"
    printf "$fmt" '5 min' "$load_5min"
    printf "$fmt" '15 min' "$load_15min"

    mem_total=$(awk '$1 == "MemTotal:" {print $2 / 1048576}' /proc/meminfo)
    mem_available=$(awk '$1 == "MemAvailable:" {print $2 / 1048576}' /proc/meminfo)
    mem_used=$(awk -v total="$mem_total" -v available="$mem_available" 'BEGIN {print total - available}')
    usage=$(awk -v used="$mem_used" -v total="$mem_total" 'BEGIN {print 100 * used / total}')
    printf 'Memory:\n'
    fmt='  %-10s %-10s\n'
    printf "$fmt" 'Total' "$(printf '%.2f GiB' "$mem_total")"
    printf "$fmt" 'Used' "$(printf '%.2f GiB' "$mem_used")"
    printf "$fmt" 'Available' "$(printf '%.2f GiB' "$mem_available")"
    printf "$fmt" 'Usage' "$(printf '%.2f%%' "$usage")"

    read -r uptime _ < /proc/uptime
    printf 'Uptime:\n'
    printf '  %.0f seconds\n' "$uptime"

    local running="${process_counts%/*}"
    local total="${process_counts#*/}"
    printf 'Processes:\n'
    fmt='  %-10s %-10s\n'
    printf "$fmt" 'Running' "$running"
    printf "$fmt" 'Total' "$total"

    local warning_thresh=80
    local critical_thresh=90
    printf 'Filesystem:\n'
    fmt='  %-15s %-10s %-10s %-10s %-10s %-10s\n'
    printf "$fmt" 'Mountpoint' 'Size' 'Used' 'Avail' 'Use%' 'Status'
    while read -r _ type size used avail percent mounted; do
        if [[ "$type" == 'ext4' || "$type" == 'xfs' || "$type" == 'btrfs' ]]; then
            relative_used="${percent%%%}"
            if [[ "$relative_used" -lt "$warning_thresh" ]]; then
                status='OK'
                status_code="$EXIT_OK"
            elif [[ "$relative_used" -lt "$critical_thresh" ]]; then
                status='WARNING'
                status_code="$EXIT_WARNING"
            else
                status='CRITICAL'
                status_code="$EXIT_CRITICAL"
            fi

            if [[ "$status_code" -gt "$overall_status" ]]; then
                overall_status=$status_code
            fi
            
            printf "$fmt" "$mounted" "$size" "$used" "$avail" "$percent" "$status"
        fi
    done < <(df -hT | tail -n +2)

    return "$overall_status"
}