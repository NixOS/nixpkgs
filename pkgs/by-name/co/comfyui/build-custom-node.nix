{
  lib,
  stdenvNoCC,
}:

# ComfyUI loads custom nodes by adding a directory below `custom_nodes/` to
# `sys.path` and importing its `__init__.py`.
# The NixOS module then links the packages into the data directory.
#
# `pythonDeps` is a function to allow resolving all packages using the final
# ComfyUI Python package set.
lib.extendMkDerivation {
  constructDrv = stdenvNoCC.mkDerivation;

  excludeDrvArgNames = [
    "installName"
    "pythonDeps"
  ];

  extendDrvArgs =
    finalAttrs:
    {
      pname,
      version,
      src,
      installName ? finalAttrs.pname,
      pythonDeps ? (_: [ ]),
      ...
    }@args:
    {
      inherit pname version src;

      dontBuild = args.dontBuild or true;
      dontConfigure = args.dontConfigure or true;

      installPhase =
        args.installPhase or ''
          runHook preInstall

          mkdir -p $out
          cp -r . $out/

          # Every directory-style ComfyUI node has an __init__.py at its root.
          if [[ ! -f $out/__init__.py ]]; then
            echo "Required \$out/__init__.py is missing"
            exit 1
          fi

          runHook postInstall
        '';

      passthru = (args.passthru or { }) // {
        comfyui = {
          isCustomNode = true;
          inherit installName pythonDeps;
        };
      };
    };
}
