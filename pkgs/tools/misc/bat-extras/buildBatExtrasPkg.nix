{
  lib,
  stdenv,
  core,

  bash,
  bat,
  fish,
  getconf,
  makeWrapper,
  nushell,
  zsh,
}:
lib.extendMkDerivation {
  constructDrv = stdenv.mkDerivation;
  excludeDrvArgNames = [
    "name"
    "dependencies"
    "shellInit"
  ];
  extendDrvArgs =
    finalAttrs:
    args@{
      name,
      dependencies,
      # Config for the `shellInit` passthru (a `shell -> string`
      # function returning the shell-specific init snippet for the bat-extras
      # package). Specified as an attrset with a 'flags' string list argument.
      # If null, there is no shell init for the package.
      shellInit ? null,
      ...
    }:
    {
      pname = name;
      inherit (core) version;

      src = core;

      nativeBuildInputs = args.nativeBuildInputs or [ ] ++ [ makeWrapper ];
      # Make the dependencies available to the tests.
      buildInputs = args.buildInputs or [ ] ++ dependencies;

      # Patch shebangs now because our tests rely on them
      postPatch = args.postPatch or "" + ''
        patchShebangs --host bin/${name}
      '';

      dontConfigure = args.dontConfigure or true;
      dontBuild = args.dontBuild or true; # we've already built it

      doCheck = args.doCheck or true;
      nativeCheckInputs =
        args.nativeCheckInputs or [ ]
        ++ [
          bat
          bash
          fish
          nushell
          zsh
        ]
        ++ (lib.optionals stdenv.hostPlatform.isDarwin [ getconf ]);
      checkPhase = ''
        runHook preCheck
        bash ./test.sh --compiled --suite ${name} --verbose --snapshot:show
        runHook postCheck
      '';

      installPhase = ''
        runHook preInstall
        mkdir -p $out/bin
        cp -p bin/${name} $out/bin/${name}

        wrapProgram $out/bin/${name} \
          ${lib.optionalString (dependencies != [ ]) "--prefix PATH : ${lib.makeBinPath dependencies}"} \
          --suffix PATH : ${lib.makeBinPath [ bat ]}

        runHook postInstall
      '';

      # We have already patched
      dontPatchShebangs = args.dontPatchShebangs or true;

      passthru =
        let
          initScript =
            {
              program,
              shell,
              flags ? [ ],
            }:
            if shell == "fish" then
              ''
                ${lib.getExe program} ${toString flags} | source
              ''
            else
              ''
                eval "$(${lib.getExe program} ${toString flags})"
              '';
        in
        {
          shellInit =
            shell:
            if shellInit == null then
              ""
            else
              initScript {
                program = finalAttrs.finalPackage;
                inherit shell;
                flags = shellInit.flags or [ ];
              };
        }
        // args.passthru or { };

      meta = core.meta // { mainProgram = name; } // args.meta or { };
    };
}
