_network_snapshot() {
    while read -r protocol state _ _ local_socket _ process; do
        printf '%s|%s|%s|%s\n' "$protocol" "$state" "$process" "$local_socket"
    done < <(ss -tulpn --no-header | sort)
    while read -r protocol _ _ _ peer_socket process; do
        printf '%s|ACTIVE|%s|%s\n' "$protocol" "$process" "$peer_socket"
    done < <(ss -tupn state established --no-header | sort)
}

cmd_network() {
    if [[ $EUID -ne 0 ]]; then
        apoptose "$NAME needs root privileges for network inspection. Try 'sudo $NAME network'."
    fi

    if [[ $# -eq 0 ]]; then
        printf 'Listening Ports:\n'
        local fmt='  %-10s %-50s %-20s\n'
        printf "$fmt" 'Protocol' 'Process' 'Local Socket'

        local unconn_reached=0
        local active_reached=0
        while IFS='|' read -r protocol state process socket; do
            case "$state" in
                LISTEN)
                    printf "$fmt" "$protocol" "$process" "$socket"
                    ;;
                UNCONN)
                    if ((! unconn_reached )); then
                        printf 'Unconn Connections:\n'
                        printf "$fmt" 'Protocol' 'Process' 'Local Socket'
                        unconn_reached=1
                    fi
                    printf "$fmt" "$protocol" "$process" "$socket"
                    ;;
                ACTIVE)
                    if (( ! active_reached )); then
                        printf 'Active Connections:\n'
                        printf "$fmt" 'Protocol' 'Process' 'Peer Socket'
                        active_reached=1
                    fi
                    printf "$fmt" "$protocol" "$process" "$socket"
                    ;;
                *)
                    apoptose 'Invalid entry detected in network snapshot.'
                    ;;
            esac
        done < <(_network_snapshot)
        return "$EXIT_OK"
    elif [[ $# -eq 1 ]]; then
        local mode=$1
        local snapshot_dir='./snapshots'
        local current_path="$snapshot_dir/current.txt"
        local previous_path="$snapshot_dir/previous.txt"
        case "$mode" in
            snapshot)
                local time snapshot
                mkdir -p "$snapshot_dir"
                time=$(timestamp)
                snapshot=$(_network_snapshot)
                local time_path="$snapshot_dir/$time.txt"

                if [[ -f "$current_path" ]]; then
                    cp "$current_path" "$previous_path"
                fi
                printf '%s\n' "$snapshot" > "$time_path"
                printf '%s\n' "$snapshot" > "$current_path"

                printf 'Network snapshot saved. It can be found in %s\n' "$time_path"
                ;;
            diff)
                local changes
                if [[ -f "$current_path" && -f "$previous_path" ]]; then
                    changes=$(diff -u "$previous_path" "$current_path" | tail -n +3) || true
                    printf 'Protocol|State|Process|Socket\n'
                    printf '%s\n' "$changes" 
                else
                    apoptose "Not enough snapshots. Try 'sudo $NAME network snapshot' first."
                fi
                ;;
            *)
                apoptose "Invalid network subcommand: $mode. Try '$NAME help' for usage information."
                ;;
        esac
        return "$EXIT_OK"
    else
        invalid_args
    fi
}