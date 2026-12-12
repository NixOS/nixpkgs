{
  lib,
  buildGoModule,
  fetchFromGitHub,
  olm,
  nix-update-script,
  testers,
  versionCheckHook,
}:

lib.extendMkDerivation {
  constructDrv = buildGoModule;

  excludeDrvArgNames = [
    "hash"
    "withGoolm"
  ];

  extendDrvArgs =
    finalAttrs:
    {
      pname,
      tag,
      hash ? null,
      withGoolm ? false,
      ...
    }@args:
    let
      repo = lib.removePrefix "mautrix-" pname;
    in
    assert lib.assertMsg (lib.hasPrefix "mautrix-" pname)
      "mkMautrixBridge: `pname` must start with `mautrix-`, got `${pname}`";
    assert lib.assertMsg (
      args ? src || hash != null
    ) "${pname}: `hash` must be set when `src` is not given";
    {
      __structuredAttrs = true;
      strictDeps = true;

      src =
        args.src or (fetchFromGitHub {
          owner = "mautrix";
          inherit repo hash;
          inherit (finalAttrs) tag;
        });

      buildInputs = lib.optional (!withGoolm) olm ++ args.buildInputs or [ ];
      tags = lib.optional withGoolm "goolm" ++ args.tags or [ ];

      ldflags = [
        "-s"
        "-w"
        "-X"
        "main.Tag=${finalAttrs.tag}"
      ]
      ++ args.ldflags or [ ];

      doInstallCheck = args.doInstallCheck or true;
      nativeInstallCheckInputs = [ versionCheckHook ] ++ args.nativeInstallCheckInputs or [ ];

      passthru = {
        updateScript = nix-update-script { };
      }
      // args.passthru or { }
      // {
        tests = {
          version = testers.testVersion {
            package = finalAttrs.finalPackage;
            version = "v${finalAttrs.version}";
          };
        }
        // args.passthru.tests or { };
      };

      meta = {
        homepage = "https://github.com/mautrix/${repo}";
        changelog = "https://github.com/mautrix/${repo}/blob/${finalAttrs.tag}/CHANGELOG.md";
        mainProgram = pname;
      }
      // args.meta or { };
    };
}
