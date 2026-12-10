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
      tag ? null,
      hash ? null,
      withGoolm ? true,
      ...
    }@args:
    let
      repo = lib.removePrefix "mautrix-" pname;
      hasTag = finalAttrs.tag or null != null;
    in
    assert lib.assertMsg (lib.hasPrefix "mautrix-" pname)
      "mkMautrixBridge: `pname` must start with `mautrix-`, got `${pname}`";
    assert lib.assertMsg (
      args ? src || hash != null
    ) "${pname}: `hash` must be set when `src` is not given";
    assert lib.assertMsg (
      args ? src || tag != null
    ) "${pname}: `tag` must be set when `src` is not given";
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
      # mautrix-go up to v0.33 uses libolm unless the `goolm` tag is set,
      # v0.34 and later use goolm unless the `libolm` tag is set.
      # Each version ignores the tag it doesn't know, so set the one for the
      # backend we want and it works on both.
      tags = [ (if withGoolm then "goolm" else "libolm") ] ++ args.tags or [ ];

      ldflags = [
        "-s"
        "-w"
      ]
      ++ lib.optionals hasTag [
        "-X"
        "main.Tag=${finalAttrs.tag}"
      ]
      ++ args.ldflags or [ ];

      doInstallCheck = args.doInstallCheck or hasTag;
      nativeInstallCheckInputs = [ versionCheckHook ] ++ args.nativeInstallCheckInputs or [ ];

      passthru = {
        updateScript = nix-update-script { };
      }
      // args.passthru or { }
      // {
        tests =
          lib.optionalAttrs finalAttrs.doInstallCheck {
            version = testers.testVersion {
              package = finalAttrs.finalPackage;
              version = "v${finalAttrs.version}";
            };
          }
          // args.passthru.tests or { };
      };

      meta = {
        homepage = "https://github.com/mautrix/${repo}";
        mainProgram = pname;
      }
      // lib.optionalAttrs hasTag {
        changelog = "https://github.com/mautrix/${repo}/blob/${finalAttrs.tag}/CHANGELOG.md";
      }
      // args.meta or { };
    };
}
