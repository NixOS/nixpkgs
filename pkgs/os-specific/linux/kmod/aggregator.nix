{
  stdenvNoCC,
  kmod,
  modules,
  buildEnv,
  name ? "kernel-modules",
}:

buildEnv {
  inherit name;

  paths = modules;

  pathsToLink = [
    "/lib/modules"
    "/etc/depmod.d"
  ];

  postBuild = ''
    source ${stdenvNoCC}/setup

    if ! test -d "$out/lib/modules"; then
      echo "No modules found."
      # To support a kernel without modules
      exit 0
    fi

    kernelVersion=$(cd $out/lib/modules && ls -d *)
    if test "$(echo $kernelVersion | wc -w)" != 1; then
       echo "inconsistent kernel versions: $kernelVersion"
       exit 1
    fi

    echo "kernel version is $kernelVersion"

    shopt -s extglob

    # Regenerate the depmod map files.  Be sure to pass an explicit
    # kernel version number, otherwise depmod will use `uname -r'.
    if test -w $out/lib/modules/$kernelVersion; then
        rm -f $out/lib/modules/$kernelVersion/modules.!(builtin*|order*|cer)
        ${kmod}/bin/depmod -b $out -C $out/etc/depmod.d -a $kernelVersion
        cd -- "$out/lib/modules/$kernelVersion"

        # Merge the single‐module certificates for external modules.
        cp --no-preserve=mode,ownership --remove-destination \
          -- "$(readlink -f modules.cer)" modules.cer
        # depmod omits shadowed in-tree modules. Counting lines in modules.order
        # would skip certificates for some of their replacements.
        awk '
          FILENAME == "modules.order" { inTree[$0] = 1; next }
          { sub(/\.ko.*/, ".ko") }
          !($0 in inTree) { print $0 ".cer" }
        ' modules.order modules.dep | xargs -r -d'\n' cat >> modules.cer
    fi
  '';
}
