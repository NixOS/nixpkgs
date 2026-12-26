# shellcheck shell=bash

removeBinaryBlobsHook() {
    echo Executing removeBinaryBlobsHook

    local -a excludeArgs=()
    local path

    if [[ -n "${allowBinaryBlobPaths[*]-}" ]]; then
        for path in "${allowBinaryBlobPaths[@]}"; do
            path="./${path#./}"
            excludeArgs+=( -path "$path" -prune -o )
        done
    fi

    find . "${excludeArgs[@]}" -type f -print | while IFS= read -r checkfile; do
        magic=$(@file@ -i -b "$checkfile")
        if [[ "$magic" =~ application/vnd.microsoft.portable-executable || "$magic" =~ application/x-sharedlib || "$magic" =~ application/x-pie-executable || "$magic" =~ application/x-mach-binary ]]; then
            echo "removing binary $checkfile with magic $magic..."
            rm "$checkfile"
        fi
    done
    echo Finished removeBinaryBlobsHook
}

if [[ -z "${dontRemoveBinaryBlobs-}" ]]; then
    echo "Using removeBinaryBlobsHook"
    prePatchHooks+=(removeBinaryBlobsHook)
fi
