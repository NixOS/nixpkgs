# shellcheck shell=bash

# OpenBSD's linker finds libfoo.so.major.minor directly. Upstream LLD needs libfoo.so.
fixupOutputHooks+=(makeOpenBSDUnversionedLinks)

makeOpenBSDUnversionedLinks() {
    local dir="${prefix:?}/lib" library link
    [[ -d "$dir" && ! -L "$dir" ]] || return 0

    # Prefer the newest version and keep existing linker names.
    while IFS= read -r -d "" library; do
        [[ -f "$library" && "$library" =~ ^(.+\.so)\.[0-9]+\.[0-9]+$ ]] || continue
        link=${BASH_REMATCH[1]}
        [[ ! -e "$link" && ! -L "$link" ]] || continue
        ln -s "${library##*/}" "$link"
    done < <(printf '%s\0' "$dir"/lib*.so.* | sort -zVr)
}
