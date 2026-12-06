#!/usr/bin/env sh
set -e
DIR=$(mktemp -d)
trap 'rm -rf "$DIR"' EXIT
MIRROR=https://github.com/tianon/gosu/releases/download

dl()
{
    ver=$1
    lshasums=$2
    arch=$3
    file="gosu-${arch}"
    url="${MIRROR}/${ver}/${file}"
    sum=$(awk -v f="$file" '$2 == f || $2 == "*" f {print $1}' "$lshasums")
    if ! printf '%s' "$sum" | grep -Eq '^[0-9a-f]{64}$'; then
        echo "no valid sha256 for ${file} in ${MIRROR}/${ver}/SHA256SUMS" >&2
        exit 1
    fi
    printf "    # %s\n" "$url"
    printf "    %s: sha256:%s\n" "$arch" "$sum"
}

dl_ver() {
    ver=$1

    rshasums="${MIRROR}/${ver}/SHA256SUMS"
    lshasums="${DIR}/gosu-${ver}-SHA256SUMS"
    curl -fsSL --proto '=https' --tlsv1.2 -o "$lshasums" "$rshasums"

    printf "  # %s\n" "$rshasums"
    printf "  '%s':\n" "$ver"
    dl "$ver" "$lshasums" amd64
    dl "$ver" "$lshasums" arm64
    dl "$ver" "$lshasums" armel
    dl "$ver" "$lshasums" armhf
    dl "$ver" "$lshasums" i386
    dl "$ver" "$lshasums" mips64el
    dl "$ver" "$lshasums" ppc64el
    dl "$ver" "$lshasums" riscv64
    dl "$ver" "$lshasums" s390x
}

for v in "${@:-1.20}"; do
    dl_ver "$v"
done
