{
  stdenv,
  lib,
  janet,
  janetHooks,
}:
lib.extendMkDerivation {
  constructDrv = stdenv.mkDerivation;

  excludeDrvArgNames = [
    "shimJPM"
    "bundleName"
  ];

  extendDrvArgs =
    _finalAttrs:
    {
      shimJPM ? false,
      bundleName ? attrs.pname,
      nativeBuildInputs ? [ ],
      buildInputs ? [ ],
      ...
    }@attrs:
    {
      buildInputs = buildInputs ++ [ janet ];
      nativeBuildInputs =
        nativeBuildInputs
        ++ [
          janet
          janetHooks.bundleInstallHook
        ]
        ++ lib.optionals shimJPM [ janetHooks.bundleShimJpmHook ];

      doInstallCheck = true;
      installCheckPhase = ''
        janet --syspath $out/lib/janet --list | grep -qxF '${bundleName}'
      '';

      meta =
        (attrs.meta or { })
        // lib.optionalAttrs (stdenv.hostPlatform != stdenv.buildPlatform) {
          broken = true;
        };
    };
}
