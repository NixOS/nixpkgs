# Curl flags to handle redirects, not use EPSV, handle cookies for
# servers to need them during redirects, and work on SSL without a
# certificate (this isn't a security problem because we check the
# cryptographic hash of the output anyway).

set -o noglob

curl="curl            \
 --location           \
 --max-redirs 20      \
 --retry 2            \
 --disable-epsv       \
 --cookie-jar cookies \
 --insecure           \
 --speed-time 5       \
 -#                   \
 --fail               \
 $curlOpts            \
 $NIX_CURL_FLAGS"

finish() {
    runHook postFetch
    set +o noglob
    exit 0
}

# Download $2 to $1. Resume a failed download for as long as it grows; an
# HTTP error (22, from --fail) does not go away by resuming.
download() {
    local target=$1 url=$2 size=0 newSize
    while true; do
        # keep this inside an if statement, since on failure it doesn't abort the script
        if $curl -C - "$url" --output "$target"; then
            return 0
        elif [ $? -eq 22 ]; then
            return 1
        fi
        newSize=0
        if [ -e "$target" ]; then newSize=$(wc -c < "$target"); fi
        if [ "$newSize" -le "$size" ]; then
            return 1
        fi
        size=$newSize
    done
}

ipfs_add() {
    if curl --retry 0 --head --silent "localhost:5001" > /dev/null; then
        echo "[0m[01;36m=IPFS=[0m add $ipfs"
        tar --owner=root --group=root -cWf "source.tar" $(echo *)
        res=$(curl -# -F "file=@source.tar" "localhost:5001/api/v0/tar/add" | sed 's/.*"Hash":"\(.*\)".*/\1/')
        if [ $ipfs != $res ]; then
            echo "\`ipfs tar add' results in $res when $ipfs is expected"
            exit 1
        fi
        rm "source.tar"
    fi
}

echo

mkdir download
cd download

if curl --retry 0 --head --silent "localhost:5001" > /dev/null; then
    echo "[0m[01;36m=IPFS=[0m get $ipfs"
    if download "$ipfs.tar" "http://localhost:5001/api/v0/tar/cat?arg=$ipfs"; then
        unpackFile "$ipfs.tar"
        rm "$ipfs.tar"
        set +o noglob
        mv $(echo *) "$out"
        finish
    fi
    # What the daemon sent would end up in the output of the url download.
    rm -f "$ipfs.tar"
fi

if test -n "$url"; then
    echo "Downloading $url"
    # The name curl -O would pick, which unpackFile goes by.
    tmpfile=${url%%[?#]*}
    tmpfile=${tmpfile##*/}
    if download "$tmpfile" "$url"; then
        set +o noglob
        unpackFile "$tmpfile"
        rm "$tmpfile"
        ipfs_add
        mv $(echo *) "$out"
        finish
    fi
fi

echo "[01;31merror:[0m cannot download $ipfs from ipfs or the given url"
echo
set +o noglob
exit 1
