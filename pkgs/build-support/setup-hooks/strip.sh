# This setup hook strips libraries and executables in the fixup phase.

fixupOutputHooks+=(_doStrip)

_doStrip() {
    # We don't bother to strip build platform code because it shouldn't make it
    # to $out anyways---if it does, that's a bigger problem that a lack of
    # stripping will help catch.
    local -ra flags=(dontStripHost dontStripTarget)
    local -ra debugDirs=(stripDebugList stripDebugListTarget)
    local -ra allDirs=(stripAllList stripAllListTarget)
    local -ra stripCmds=(STRIP STRIP_FOR_TARGET)
    local -ra ranlibCmds=(RANLIB RANLIB_FOR_TARGET)

    # TODO(structured-attrs): This doesn't work correctly if one of
    #   the items in strip*List or strip*Flags contains a space,
    #   even with structured attrs enabled.  This is OK for now
    #   because very few packages set any of these, and it doesn't
    #   affect any of them.
    #
    #   After __structuredAttrs = true is universal, come back and
    #   push arrays all the way through this logic.

    # Strip only host paths by default. Leave targets as is.
    stripDebugList=${stripDebugList[*]:-lib lib32 lib64 libexec bin sbin Applications Library/Frameworks}
    stripDebugListTarget=${stripDebugListTarget[*]:-}
    stripAllList=${stripAllList[*]:-}
    stripAllListTarget=${stripAllListTarget[*]:-}

    local i
    for i in ${!stripCmds[@]}; do
        local -n flag="${flags[$i]}"
        local -n debugDirList="${debugDirs[$i]}"
        local -n allDirList="${allDirs[$i]}"
        local -n stripCmd="${stripCmds[$i]}"
        local -n ranlibCmd="${ranlibCmds[$i]}"

        # `dontStrip` disables them all
        if [[ "${dontStrip-}" || "${flag-}" ]] || ! type -f "${stripCmd-}" 2>/dev/null 1>&2
        then continue; fi

        stripDirs "$stripCmd" "$ranlibCmd" "$debugDirList" "${stripDebugFlags[*]:--S -p}"
        stripDirs "$stripCmd" "$ranlibCmd" "$allDirList" "${stripAllFlags[*]:--s -p}"
    done
}

stripDirs() {
    local cmd="$1"
    local ranlibCmd="$2"
    local paths="$3"
    local stripFlags="$4"
    local excludeFlags=()
    local pathsNew=

    [ -z "$cmd" ] && echo "stripDirs: Strip command is empty" 1>&2 && exit 1
    [ -z "$ranlibCmd" ] && echo "stripDirs: Ranlib command is empty" 1>&2 && exit 1

    local pattern
    if [ -n "${stripExclude:-}" ]; then
        for pattern in "${stripExclude[@]}"; do
            excludeFlags+=(-a '!' '(' -name "$pattern" -o -wholename "$prefix/$pattern" ')' )
        done
    fi

    local p
    for p in ${paths}; do
        if [ -e "$prefix/$p" ]; then
            pathsNew="${pathsNew} $prefix/$p"
        fi
    done
    paths=${pathsNew}

    if [ -n "${paths}" ]; then
        echo "stripping (with command $cmd and flags $stripFlags) in$paths"
        local tmpDir striperr list maxFiles exit_code some
        tmpDir="$(mktemp -d --tmpdir="$TMPDIR" 'strip.XXXXXX')"
        striperr="$tmpDir/striperr"

        # Most files in some packages (for example those with a node_modules tree) are not
        # object files, and starting `strip` costs far more than having it reject a small file.
        # So give each process many small files, but only one large file, so that large
        # libraries are still stripped in parallel.

        # Do not strip lib/debug. This is a directory used by setup-hooks/separate-debug-info.sh.
        # Print out each file's device and inode (which will be the same if two files are hardlinked
        # or are the same file found through different symlinks), followed by its path.
        local -r format='%D-%i,%p\0'
        find $paths -type f "${excludeFlags[@]}" -a '!' -path "$prefix/lib/debug/*" \
            '(' -size +1024k -fprintf "$tmpDir/large" "$format" -o -fprintf "$tmpDir/small" "$format" ')'

        # Some versions of `strip` (LLVM before 21) stop at the first file that they cannot read,
        # and would silently skip the rest of a batch. So see if `strip` gets to the second of two
        # such files, and use one file per process if not. For a few files this is not worth it.
        local smallMaxFiles=1
        mapfile -d '' -n 8 some < "$tmpDir/small"
        if (( ${#some[@]} == 8 )); then
            echo "not an object file" | tee "$tmpDir/bad1" > "$tmpDir/bad2"
            if [[ "$($cmd $stripFlags "$tmpDir/bad1" "$tmpDir/bad2" 2>&1 || true)" = *"$tmpDir/bad2"* ]]; then
                smallMaxFiles=100
            fi
        fi

        for list in small large; do
            [[ -s "$tmpDir/$list" ]] || continue
            if [[ "$list" = small ]]; then maxFiles=$smallMaxFiles; else maxFiles=1; fi
            exit_code=

            # Make sure we process files only once. `strip`ping the same file through different
            # links in parallel can corrupt it:
            #   https://github.com/NixOS/nixpkgs/issues/246147#issuecomment-1657072039
            # So sort/uniq by device/inode, then cut them out and keep the path, ...
            sort -t, -k1,1 -u -z "$tmpDir/$list" | cut -d, -f2- -z |
                # and finally strip each unique path in parallel.
                xargs -r -0 -n"$maxFiles" -P "$NIX_BUILD_CORES" -- $cmd $stripFlags 2>"$striperr" || exit_code=$?
            # xargs exits with status code 123 if some but not all of the
            # processes fail. We don't care if some of the files couldn't
            # be stripped, so ignore specifically this code.
            [[ "$exit_code" = 123 || -z "$exit_code" ]] || (cat "$striperr" 1>&2 && exit 1)
        done

        rm -r "$tmpDir"
        # 'strip' does not normally preserve archive index in .a files.
        # This usually causes linking failures against static libs like:
        #   ld: ...-i686-w64-mingw32-stage-final-gcc-13.0.0-lib/i686-w64-mingw32/lib/libstdc++.dll.a:
        #     error adding symbols: archive has no index; run ranlib to add one
        # Restore the index by running 'ranlib'.
        find $paths -name '*.a' -type f -exec $ranlibCmd '{}' \; 2>/dev/null
    fi
}
