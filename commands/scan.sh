cmd_scan() {
    if [[ $# -ne 0 ]]; then
        invalid_args
    fi

    local score cpu_level trunc_cpu mem_level trunc_mem root unusual_path path
    local cpu_warn_thresh=25
    local cpu_crit_thresh=50
    local mem_warn_thresh=10
    local mem_crit_thresh=25
    local messages=("OK" "WARNING" "CRITICAL")

    printf 'Suspicious processes:\n'
    local fmt="  %-10s %-20s\n"
    local total_count=0
    local suspicious_count=0

    while read -r uid pid cpu mem; do
        score=0

        # cpu check
        cpu_level=0
        trunc_cpu="${cpu%.*}"
        if [[ "$trunc_cpu" -gt "$cpu_crit_thresh" ]]; then
            cpu_level=2
            ((score+=cpu_level))
        elif [[ "$trunc_cpu" -gt "$cpu_warn_thresh" ]]; then
            cpu_level=1
            ((score+=cpu_level))
        fi

        # mem check
        mem_level=0
        trunc_mem="${mem%.*}"
        if [[ "$trunc_mem" -gt "$mem_crit_thresh" ]]; then
            mem_level=2
            ((score+=mem_level))
        elif [[ "$trunc_mem" -gt "$mem_warn_thresh" ]]; then
            mem_level=1
            ((score+=mem_level))
        fi

        # root user check
        root=0
        if [[ "$uid" -eq 0 ]]; then
            root=1
            ((score+=1))
        fi

        # unusual path check
        unusual_path=0
        if [[ ! -r "/proc/$pid/exe" ]]; then
            continue
        fi

        path=$(readlink "/proc/$pid/exe")
        # TODO: Add different cases for different levels of suspicious file paths
        case "$path" in
            /tmp/*|/var/tmp/*|/dev/shm/*)
            unusual_path=2
            ((score+=2))
            ;;
        esac

        if [[ "$score" -gt 1 ]]; then
            ((suspicious_count+=1))
            user=$(id -nu "$uid")
            printf "PID %s (investigate further with '%s inspect %s'):\n" "$pid" "$NAME" "$pid"
            printf "$fmt"  'CPU:' "${messages[$cpu_level]} ($cpu%)"
            printf "$fmt" 'Memory:' "${messages[$mem_level]} ($mem%)"
            printf "$fmt" 'User:' "${messages[$root]} ($user)"
            printf "$fmt" 'Path:' "${messages[$unusual_path]} ($path)"
        fi

        ((total_count+=1))
    done < <(ps -eo uid,pid,pcpu,pmem --no-headers)

    printf '%s suspicious processes found (%s analysed).\n' "$suspicious_count" "$total_count"
    return "$EXIT_OK"
}