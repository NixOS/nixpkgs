{
  lib,
  ocamlPackages,
  fetchFromGitHub,
  versionCheckHook,
  nix-update-script,
}:

ocamlPackages.buildDunePackage (finalAttrs: {
  pname = "sys4lang";
  version = "0.10.0";

  __structuredAttrs = true;

  minimalOCamlVersion = "5.2";

  src = fetchFromGitHub {
    owner = "kichikuou";
    repo = "sys4lang";
    tag = "v${finalAttrs.version}";
    hash = "sha256-I/O1yTzmsUMVpQlzJ05OLDvADp8T01tovDQ3F5z27F8=";
  };

  nativeBuildInputs = [ ocamlPackages.menhir ];

  buildInputs = with ocamlPackages; [
    base
    camlzip
    cmdliner
    dune-build-info
    eio_main
    fpath
    linol
    linol-eio
    ppx_deriving
    ppx_yojson_conv_lib
    stdio
    yojson
  ];

  checkInputs = [ ocamlPackages.ppx_expect ];
  doCheck = true;

  # The default checkPhase passes -p, which skips tests outside the sys4lang package
  # and selects the release profile, where the inline tests are dropped
  checkPhase = ''
    runHook preCheck

    dune runtest ''${enableParallelBuilding:+-j $NIX_BUILD_CORES}

    runHook postCheck
  '';

  nativeInstallCheckInputs = [ versionCheckHook ];
  doInstallCheck = true;

  passthru.updateScript = nix-update-script { };

  meta = {
    description = "Compiler, decompiler and language server for AliceSoft's System 4 game engine";
    homepage = "https://github.com/kichikuou/sys4lang";
    changelog = "https://github.com/kichikuou/sys4lang/blob/${finalAttrs.src.tag}/CHANGELOG.md";
    license = lib.licenses.gpl2Plus;
    maintainers = with lib.maintainers; [ iedame ];
    mainProgram = "sys4c";
  };
})
