{
  stdenv,
  stdenvNoCC,
  lib,
  writeText,
  testers,
  runCommand,
  runCommandWith,
  darwin,
  expect,
  curl,
  installShellFiles,
  callPackage,
  zlib,
  swift,
  icu,
  lndir,
  replaceVars,
  nugetPackageHook,
  xmlstarlet,
  pkgs,
}:
type: unwrapped:
stdenvNoCC.mkDerivation (finalAttrs: {
  pname = "${unwrapped.pname}-wrapped";
  inherit (unwrapped) version;

  meta = {
    description = "${unwrapped.meta.description or "dotnet"} (wrapper)";
    mainProgram = "dotnet";
    inherit (unwrapped.meta)
      homepage
      license
      maintainers
      platforms
      broken
      ;
  };

  src = unwrapped;
  dontUnpack = true;

  setupHooks = [
    ./dotnet-setup-hook.sh
  ]
  ++ lib.optional (type == "sdk") (
    replaceVars ./dotnet-sdk-setup-hook.sh {
      inherit lndir xmlstarlet;
    }
  );

  propagatedSandboxProfile = toString unwrapped.__propagatedSandboxProfile;

  propagatedBuildInputs = lib.optional (type == "sdk") nugetPackageHook;

  nativeBuildInputs = [ installShellFiles ];

  outputs = [ "out" ] ++ lib.optional (unwrapped ? man) "man";

  installPhase = ''
    runHook preInstall
    mkdir -p "$out"/bin "$out"/share
    ln -s "$src"/bin/* "$out"/bin
    ln -s "$src"/share/dotnet "$out"/share
    runHook postInstall
  '';

<<<<<<< HEAD
<<<<<<< HEAD
=======
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
<<<<<<< HEAD
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
  postInstall = ''
    # completions snippets taken from https://learn.microsoft.com/en-us/dotnet/core/tools/enable-tab-autocomplete
    installShellCompletion --cmd dotnet \
      --bash ${./completions/dotnet.bash} \
      --zsh ${./completions/dotnet.zsh} \
      --fish ${./completions/dotnet.fish}
  '';
<<<<<<< HEAD
=======
=======
=======
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
  # completions are SDK-only
  postInstall = lib.optionalString (type == "sdk") (
    # `dotnet completions script <shell>` was added in .NET 10
    if
      lib.versionAtLeast unwrapped.version "10"
      && stdenvNoCC.buildPlatform.canExecute stdenvNoCC.hostPlatform
    then
      let
        completions = "$out/bin/dotnet completions script";
        # Nushell output was only fixed in .NET 11: https://github.com/dotnet/sdk/pull/54743
        withNu = lib.versionAtLeast unwrapped.version "11";
      in
      ''
        (
          source ${./dotnet-setup-hook.sh}
          installShellCompletion --cmd dotnet \
            --powershell <(${completions} pwsh) \
            --bash <(${completions} bash) \
            --zsh <(${completions} zsh) \
            --fish <(${completions} fish) \
            ${lib.optionalString withNu "--nushell <(${completions} nushell)"}
        )
      ''
    else
      ''
        # completions snippets taken from https://learn.microsoft.com/en-us/dotnet/core/tools/enable-tab-autocomplete#dynamic-completion-scripts-all-versions
        installShellCompletion --cmd dotnet \
          --bash ${./completions/dotnet.bash} \
          --zsh ${./completions/dotnet.zsh} \
          --fish ${./completions/dotnet.fish}
      ''
  );
<<<<<<< HEAD
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
=======
  postInstall = ''
    # completions snippets taken from https://learn.microsoft.com/en-us/dotnet/core/tools/enable-tab-autocomplete
    installShellCompletion --cmd dotnet \
      --bash ${./completions/dotnet.bash} \
      --zsh ${./completions/dotnet.zsh} \
      --fish ${./completions/dotnet.fish}
  '';
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)

  doInstallCheck = true;

  installCheckPhase = ''
    runHook preInstallCheck
    (
      source ${./dotnet-setup-hook.sh}
      $out/bin/dotnet --info
    )
    runHook postInstallCheck
  '';

  postFixup = lib.optionalString (unwrapped ? man) ''
    ln -s ${unwrapped.man} "$man"
  '';

  passthru =
    unwrapped.passthru
    // lib.optionalAttrs (unwrapped ? artifacts) {
      inherit (unwrapped) artifacts;
    }
    // {
      inherit unwrapped;
      tests =
        let
          mkDotnetTest =
            {
              name,
              stdenv ? stdenvNoCC,
              template,
              lang ? null,
              usePackageSource ? false,
              build,
              buildInputs ? [ ],
              runtime ? finalAttrs.finalPackage.runtime,
              runInputs ? [ ],
              run ? null,
              runAllowNetworking ? false,
            }:
            let
              sdk = finalAttrs.finalPackage;
              built = stdenv.mkDerivation {
                name = "${sdk.name}-test-${name}";
                nativeBuildInputs = [ sdk ];
                buildInputs = buildInputs ++ lib.optionals usePackageSource sdk.packages;
                # make sure ICU works in a sandbox
                propagatedSandboxProfile = toString sdk.__propagatedSandboxProfile;
                unpackPhase =
                  let
                    unpackArgs = [
                      template
                    ]
                    ++ lib.optionals (lang != null) [
                      "-lang"
                      lang
                    ];
                  in
                  ''
                    mkdir test
                    cd test
                    dotnet new ${lib.escapeShellArgs unpackArgs} -o . --no-restore
                  '';
                buildPhase = build;
                dontPatchELF = true;
              };
            in
            # older SDKs don't include an embedded FSharp.Core package
            if lang == "F#" && lib.versionOlder sdk.version "6.0.400" then
              null
            else if run == null then
              built
            else
              runCommand "${built.name}-run"
                (
                  {
                    src = built;
                    nativeBuildInputs = [ built ] ++ runInputs;
                    passthru = {
                      inherit built;
                    };
                  }
                  // lib.optionalAttrs (stdenv.hostPlatform.isDarwin && runAllowNetworking) {
                    sandboxProfile = ''
                      (allow network-inbound (local ip))
                      (allow mach-lookup (global-name "com.apple.FSEvents"))
                    '';
                    __darwinAllowLocalNetworking = true;
                  }
                )
                (
                  lib.optionalString (runtime != null) ''
                    export DOTNET_ROOT=${runtime}/share/dotnet
                  ''
                  + run
                );

          mkConsoleTests =
            lang: suffix: output:
            let
              # Setting LANG to something other than 'C' forces the runtime to search
              # for ICU, which will be required in most user environments.
              checkConsoleOutput = command: ''
                output="$(LANG=C.UTF-8 ${command})"
                [[ "$output" =~ ${output} ]] && touch "$out"
              '';

              mkConsoleTest =
                { name, ... }@args:
                mkDotnetTest (
                  args
                  // {
                    name = "console-${name}-${suffix}";
                    template = "console";
                    inherit lang;
                  }
                );
            in
            lib.recurseIntoAttrs {
              run = mkConsoleTest {
                name = "run";
                build = checkConsoleOutput "dotnet run";
              };

              publish = mkConsoleTest {
                name = "publish";
                build = "dotnet publish -o $out/bin";
                run = checkConsoleOutput "$src/bin/test";
              };

              self-contained = mkConsoleTest {
                name = "self-contained";
                usePackageSource = true;
                build = "dotnet publish --use-current-runtime --sc -o $out";
                runtime = null;
                run = checkConsoleOutput "$src/test";
              };

              single-file = mkConsoleTest {
                name = "single-file";
                usePackageSource = true;
                build = "dotnet publish --use-current-runtime -p:PublishSingleFile=true -o $out/bin";
                runtime = null;
                run = checkConsoleOutput "$src/bin/test";
              };

              ready-to-run = mkConsoleTest {
                name = "ready-to-run";
                usePackageSource = true;
                build = "dotnet publish --use-current-runtime -p:PublishReadyToRun=true -o $out/bin";
                run = checkConsoleOutput "$src/bin/test";
              };
            }
            // lib.optionalAttrs finalAttrs.finalPackage.hasILCompiler {
              aot = mkConsoleTest {
                name = "aot";
                inherit stdenv;
                usePackageSource = true;
                buildInputs = [
                  zlib
                ]
                ++ lib.optionals stdenv.hostPlatform.isDarwin [
                  swift
                  darwin.ICU
                ];
                build = ''
                  dotnet restore -p:PublishAot=true
                  dotnet publish -p:PublishAot=true -o $out/bin
                '';
                runtime = null;
                run = checkConsoleOutput "$src/bin/test";
              };
            };

          mkWebTest =
            lang: suffix:
            mkDotnetTest {
              name = "web-${suffix}";
              template = "web";
              inherit lang;
              build = "dotnet publish -o $out/bin";
              runtime = finalAttrs.finalPackage.aspnetcore;
              runInputs = [
                expect
                curl
              ];
              run = ''
                expect <<"EOF"
                  set status 1
                  spawn $env(src)/bin/test
                  proc abort { } { exit 2 }
                  expect_before default abort
                  expect -re {Now listening on: ([^\r]+)\r} {
                    set url $expect_out(1,string)
                  }
                  expect "Application started. Press Ctrl+C to shut down."
                  set output [exec curl -sSf $url]
                  if {$output != "Hello World!"} {
                    send_error "Unexpected output: $output\n"
                    exit 1
                  }
                  send \x03
                  expect_before timeout abort
                  expect eof
                  catch wait result
                  exit [lindex $result 3]
                EOF
                touch $out
              '';
              runAllowNetworking = true;
            };
        in
        unwrapped.passthru.tests or { }
        // {
          version = testers.testVersion {
            package = finalAttrs.finalPackage;
            command = "HOME=$(mktemp -d) dotnet " + (if type == "sdk" then "--version" else "--info");
          };
        }
        // lib.optionalAttrs (type == "sdk") {
          buildDotnetModule = lib.recurseIntoAttrs (
            (pkgs.appendOverlays [
              (self: super: {
                dotnet-sdk = finalAttrs.finalPackage;
                dotnet-runtime = finalAttrs.finalPackage.runtime;
              })
            ]).callPackage
              ../../../test/dotnet/default.nix
              { }
          );

          console = lib.recurseIntoAttrs {
            # yes, older SDKs omit the comma
            cs = mkConsoleTests "C#" "cs" "Hello,?\\ World!";
            fs = mkConsoleTests "F#" "fs" "Hello\\ from\\ F#";
            vb = mkConsoleTests "VB" "vb" "Hello,?\\ World!";
          };

          web = lib.recurseIntoAttrs {
            cs = mkWebTest "C#" "cs";
            fs = mkWebTest "F#" "fs";
          };
        };
    };
})
