# No modules are built with `CONFIG_MODULES=n`, and buildEnv always creates
# $kernel/lib/modules, so detect actual module version directories instead of
# checking whether the directory exists. A trailing slash would require each
# entry to resolve to a directory, which fails for broken symlinks during
# builds, so match plain entries instead.
shopt -s nullglob
kernelVersions=("$kernel"/lib/modules/*)
shopt -u nullglob

if [ ${#kernelVersions[@]} -eq 0 ]; then
    if test -z "$rootModules" || test -n "$allowMissing"; then
        mkdir -p "$out"
        exit 0
    else
        echo "Required modules: $rootModules"
        echo "Can not derive a closure of kernel modules because no modules were provided."
        exit 1
    fi
fi

if [ ${#kernelVersions[@]} -gt 1 ]; then
    echo "Fatal: multiple kernel module versions found in $kernel/lib/modules:" >&2
    printf '  %s\n' "${kernelVersions[@]}" >&2
    exit 1
fi

# Strip the leading path and trailing slash to get the bare version.
version=${kernelVersions[0]}
version=${version%/}
version=${version##*/}

echo "kernel version is $version"

# Determine the dependencies of each root module.
mkdir -p $out/lib/modules/"$version"
touch closure
for module in $rootModules; do
    echo "root module: $module"
    modprobe --config no-config -d $kernel --set-version "$version" --show-depends "$module" \
    | while read cmd module args; do
        case "$cmd" in
            builtin)
                touch found
                echo "$module" >>closure
                echo "  builtin dependency: $module";;
            insmod)
                touch found
                if ! test -e "$module"; then
                    echo "  dependency not found: $module"
                    exit 1
                fi
                target=$(echo "$module" | sed "s^$NIX_STORE.*/lib/modules/^$out/lib/modules/^")
                if test -e "$target"; then
                    echo "  dependency already copied: $module"
                    continue
                fi
                echo "$module" >>closure
                echo "  copying dependency: $module"
                mkdir -p $(dirname $target)
                cp "$module" "$target"
                # If the kernel is compiled with coverage instrumentation, it
                # contains the paths of the *.gcda coverage data output files
                # (which it doesn't actually use...).  Get rid of them to prevent
                # the whole kernel from being included in the initrd.
                nuke-refs "$target"
                echo "$target" >> $out/insmod-list;;
             *)
                echo "  unexpected modprobe output: $cmd $module"
                exit 1;;
        esac
    done || test -n "$allowMissing"
    if ! test -e found; then
        echo "  not found"
        if test -z "$allowMissing"; then
            exit 1
        fi
    else
        rm found
    fi
done

cd "$firmware"
for module in $(< ~-/closure); do
    # for builtin modules, modinfo will reply with a wrong output looking like:
    #   $ modinfo -F firmware unix
    #   name:           unix
    #
    # There is a pending attempt to fix this:
    #   https://github.com/NixOS/nixpkgs/pull/96153
    #   https://lore.kernel.org/linux-modules/20200823215433.j5gc5rnsmahpf43v@blumerang/T/#u
    #
    # For now, the workaround is just to filter out the extraneous lines out
    # of its output.
    modinfo -b $kernel --set-version "$version" -F firmware $module | grep -v '^name:' | while read -r i; do
        echo "firmware for $module: $i"
        for name in "$i" "$i.xz" "$i.zst" ""; do
            [ -z "$name" ] && echo "WARNING: missing firmware $i for module $module"
            if cp -v --parents --no-preserve=mode lib/firmware/$name "$out" 2>/dev/null; then
                break
            fi
        done
    done || :
done

for path in $extraFirmwarePaths; do
    mkdir -p $(dirname $out/lib/firmware/$path)
    for name in "$path" "$path.xz" "$path.zst" ""; do
        if cp -v --parents --no-preserve=mode lib/firmware/$name "$out" 2>/dev/null; then
            break
        fi
    done
done

if test -e lib/firmware/edid ; then
    echo "lib/firmware/edid found, copying."
    mkdir -p "$out/lib/firmware"
    cp -v --no-preserve=mode --recursive --dereference --no-target-directory lib/firmware/edid "$out/lib/firmware/edid"
else
    echo "lib/firmware/edid not found, skipping."
fi

# copy module ordering hints for depmod
cp $kernel/lib/modules/"$version"/modules.order $out/lib/modules/"$version"/.
cp $kernel/lib/modules/"$version"/modules.builtin $out/lib/modules/"$version"/.
cp $kernel/lib/modules/"$version"/modules.builtin.modinfo $out/lib/modules/"$version"/.

depmod -b $out -a $version

# remove original hints from final derivation
rm $out/lib/modules/"$version"/modules.order
rm $out/lib/modules/"$version"/modules.builtin
rm $out/lib/modules/"$version"/modules.builtin.modinfo
