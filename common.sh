# shellcheck shell=sh
# Images and functions of the scripts, which source it from the root of the repository.
# shellcheck disable=SC2034 # The scripts use the images.

soaig_image=${SOAIG_GATEWAY_IMAGE:-ghcr.io/soaig-org/soaig-gateway:0.12.0@sha256:98941a62b212b808c4dbaeb03ca1a04410b2539fe30af79d844a475afdaeedcb}
kong_image=kong:3.9@sha256:f39e2df1b00f104c8c430f423e6753b669a901da7bb420803524dafdf6594683
nginx_image=openresty/openresty:1.31.9.1-2-alpine@sha256:604c8c67ac5531f564c4ad282a8c3bb137c5a5ecb6caefb6e4354fae9d96b637

# The load generator is built the first time, then Docker keeps it.
load_image=${SOAIG_BENCH_IMAGE:-$(docker build --quiet load)}

# Number of CPUs in a list such as "0-3,6".
count() {
  total=0
  for part in $(echo "$1" | tr ',' ' '); do total=$((total + ${part#*-} - ${part%-*} + 1)); done
  echo "$total"
}

# Line of the median throughput, the first column of a file.
median() { sort -n -k1 "$1" | awk '{ line[NR] = $0 } END { print line[int((NR + 1) / 2)] }'; }

# Peak memory of a container in MB, without the files that the kernel can forget.
memory() {
  docker exec "$1" sh -c 'cat /sys/fs/cgroup/memory.peak; grep "^inactive_file " /sys/fs/cgroup/memory.stat' |
    awk 'NR == 1 { peak = $1 } NR == 2 { printf "%.0f", (peak - $2) / 1e6 }'
}

# The names of the plugins of config.sh, as a JSON list.
plugin_names() {
  case $1 in
    none) echo '[]' ;;
    limit) echo '["rate-limiting"]' ;;
    limit+key) echo '["rate-limiting","key-auth"]' ;;
  esac
}

# One result of Soaig for the calculator of soaig-docs, which reads these lines with
# tools/abaques.py. MEASURED is "requests/s p50 p99 errors", then the memory if it is known.
print_measure() { # CPUS CONNECTIONS ROUTES PLUGINS REQUEST TLS MEASURED
  echo "$7" | awk -v cpus="$1" -v connections="$2" -v routes="$3" -v plugins="$4" -v request="$5" -v tls="$6" '{
    printf "MEASURE {\"cpus\":%d,\"connections\":%d,\"routes\":%d,\"plugins\":%s,\"request\":\"%s\",\"tls\":\"%s\",", cpus, connections, routes, plugins, request, tls
    printf "\"rps\":%s,\"p50_ms\":%s,\"p99_ms\":%s,\"errors\":%s%s}\n", $1, $2, $3, $4, (NF > 4 ? ",\"memory_mb\":" $5 : "")
  }'
}
