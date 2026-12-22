{
  rustPlatform,
  cmake,
  oxfmt,
  versionCheckHook,
}:

rustPlatform.buildRustPackage {
  __structuredAttrs = true;

  pname = "oxfmt-minimal";
  inherit (oxfmt) version src cargoDeps;

  # cmake is only for libmimalloc-sys2's build script
  nativeBuildInputs = [ cmake ];
  dontUseCmakeConfigure = true;

  cargoBuildFlags = [
    "--package"
    "oxfmt"
    "--bin"
    "oxfmt"
  ];
  cargoTestFlags = [
    "--package"
    "oxfmt"
  ];

  buildNoDefaultFeatures = true; # no Node.js bindings
  buildFeatures = [ "allocator" ];

  doInstallCheck = true;
  nativeInstallCheckInputs = [ versionCheckHook ];

  installCheckPhase = ''
    runHook preInstallCheck

    cd "$(mktemp -d)"
    printf 'const x={a:1}\n' > test.ts
    "$out/bin/oxfmt" test.ts
    diff -u <(printf 'const x = { a: 1 };\n') test.ts

    runHook postInstallCheck
  '';

  meta = {
    inherit (oxfmt.meta)
      description
      homepage
      downloadPage
      changelog
      license
      maintainers
      ;
    longDescription = "This build omits the Node.js bindings, so it has no language server, stdin input, JS/TS config files, Tailwind class sorting, or MDX and Handlebars formatting.";
    mainProgram = "oxfmt";
  };
}
