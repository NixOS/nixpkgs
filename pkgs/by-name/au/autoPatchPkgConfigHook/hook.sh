if [[ -z "${dontAutoPatchPkgConfig:-}" ]]; then
  fixupOutputHooks+=(autoPatchPcHook)
fi

autoPatchPcHook() (
    # Where the pkg-config files are
    local -r devOut="${!outputDev}"

    # Some packages list their own libraries as deps, they should be searched first in case of cyclic deps
    local -r PKG_CONFIG_PATH_@suffixSalt@="$devOut/lib/pkgconfig:$devOut/share/pkgconfig:$devOut/lib64/pkgconfig:$PKG_CONFIG_PATH_@suffixSalt@"
    export PKG_CONFIG_PATH_@suffixSalt@

    # Assoc. array used for deduplication
    local -A propagated_paths=()
    local path trimmed_path

    shopt -s nullglob
    for pc in "$devOut/"{lib,lib64,share}/pkgconfig/*.pc; do
        echo "Propagating pkg-config modules '$pc'"

        while IFS= read -r -d '' path; do
          if [[ -n "$path" ]]; then
            # Trimmed to the base nix store path, as specific pkg-config
            # files do not need to be listed for propagation
            trimmed_path = "$(echo "$trim" | cut -d'/' -f1-4)"
            propagated_paths["$trimmed_path"]=1
          fi
        done < <(python3 "@PATCH_PC_SCRIPT@" "$pc" > "$pc.patched")
    done

    concatTo propagatedBuildInputs "${!propagated_paths[@]}"
)

