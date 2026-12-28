# proxy.sh - manage proxy environment variables for the current shell

proxy() {
    local cmd="${1:-help}"
    local vars=(http_proxy https_proxy all_proxy HTTP_PROXY HTTPS_PROXY ALL_PROXY)
    local var value
    local usage='Usage:
  proxy set <host:port>   Set proxy variables (http:// is added if no scheme)
  proxy unset             Clear proxy variables
  proxy status            Show current proxy variables
  proxy help              Show this help

Examples:
  proxy set 10.21.2.54:7897
  proxy set socks5h://127.0.0.1:1080
  proxy set http://[::1]:7897
  proxy status
  proxy unset'

    case "$cmd" in
        set)
            if [[ $# -ne 2 || -z "$2" ]]; then
                printf 'proxy: missing proxy address\n' >&2
                printf 'Usage: proxy set <host:port>\n' >&2
                return 1
            fi

            local addr="$2"
            if [[ "$addr" != *"://"* ]]; then
                addr="http://$addr"
            fi

            # Allow only common URL characters, including IPv6 brackets.
            local addr_re='^[A-Za-z][A-Za-z0-9+.-]*://[][A-Za-z0-9._~:/?#@!$&'"'"'()*+,;=%-]+$'
            if [[ ! "$addr" =~ $addr_re ]]; then
                printf 'proxy: invalid address: %s\n' "$2" >&2
                return 1
            fi

            for var in "${vars[@]}"; do
                export "$var=$addr"
            done
            printf 'Proxy set: %s\n' "$addr"
            ;;
        unset)
            for var in "${vars[@]}"; do
                unset "$var"
            done
            printf 'Proxy cleared\n'
            ;;
        status)
            for var in "${vars[@]}"; do
                value="${!var-}"
                if [[ -n "$value" ]]; then
                    printf '%-12s= %s\n' "$var" "$value"
                else
                    printf '%-12s= (not set)\n' "$var"
                fi
            done
            ;;
        help|-h|--help)
            printf '%s\n' "$usage"
            ;;
        *)
            printf 'proxy: unknown command: %s\n' "$cmd" >&2
            printf '%s\n' "$usage" >&2
            return 2
            ;;
    esac
}

_proxy_completion() {
    local cur="${COMP_WORDS[COMP_CWORD]}"

    if (( COMP_CWORD == 1 )); then
        COMPREPLY=($(compgen -W "set unset status help -h --help" -- "$cur"))
    else
        COMPREPLY=()
    fi
}

complete -F _proxy_completion proxy
