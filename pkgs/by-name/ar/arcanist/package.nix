{
  bison,
  cacert,
  fetchFromGitHub,
  flex,
  php,
  lib,
  stdenv,
  installShellFiles,
  which,
  python3,
  nix-update-script,
}:

# Make a custom wrapper. If `wrapProgram` is used, arcanist thinks .arc-wrapped is being
# invoked and complains about it being an unknown toolset. We could use `makeWrapper`, but
# then we’d need to still craft a script that does the `php libexec/arcanist/bin/...` dance
# anyway... So just do everything at once.
let
  makeArcWrapper = toolset: ''
    cat << WRAPPER > $out/bin/${toolset}
    #!$shell -e
    export PATH='${php}/bin:${which}/bin'\''${PATH:+':'}\$PATH
    exec ${php}/bin/php $out/libexec/arcanist/bin/${toolset} "\$@"
    WRAPPER
    chmod +x $out/bin/${toolset}
  '';

in
stdenv.mkDerivation {
  pname = "arcanist";
  version = "2026.27-unstable-2026-12-15";

  # The phorgeit fork is the maintained continuation of the upstream
  # (archived) phacility/arcanist.
  src = fetchFromGitHub {
    owner = "phorgeit";
    repo = "arcanist";
    rev = "451ec01daa8dc4b87fc9c9256fa926cd77f73c0b";
    hash = "sha256-oW8aSjpkI3ZxYqyf0wePfO2JjDg9hYugrHAISE/4ZE0=";
  };

  patches = [
    ./dont-require-python3-in-path.patch
  ];

  strictDeps = true;
  __structuredAttrs = true;

  # python3 stays in buildInputs so patchShebangs resolves the
  # arcanoid.py shebang; php also runs at build time (xhpast codegen).
  buildInputs = [ python3 ];

  nativeBuildInputs = [
    bison
    flex
    installShellFiles
    php
  ];

  makeFlags = [
    "-C"
    "support/xhpast"
  ];

  buildFlags = [
    "xhpast"
  ];

  preBuild = ''
    make "''${makeFlags[@]}" -j $NIX_BUILD_CORES cleanall
  '';

  preInstall = ''
    mkdir -p "$out/bin" "$out/libexec"
  '';

  postInstall = ''
    make "''${makeFlags[@]}" -j $NIX_BUILD_CORES cleanall
    cp -R . $out/libexec/arcanist
    ln -sf ${cacert}/etc/ssl/certs/ca-bundle.crt $out/libexec/arcanist/resources/ssl/default.pem

    ${makeArcWrapper "arc"}
    ${makeArcWrapper "phage"}

    $out/bin/arc shell-complete --generate --
    installShellCompletion --cmd arc --bash $out/libexec/arcanist/support/shell/rules/bash-rules.sh
    installShellCompletion --cmd phage --bash $out/libexec/arcanist/support/shell/rules/bash-rules.sh
  '';

  doInstallCheck = true;
  installCheckPhase = ''
    $out/bin/arc help diff -- > /dev/null
    $out/bin/phage help alias -- > /dev/null
  '';

  passthru.updateScript = nix-update-script { extraArgs = [ "--version=branch" ]; };

  meta = {
    description = "Command line interface to Phorge and Phabricator";
    homepage = "https://we.phorge.it/";
    license = lib.licenses.asl20;
    platforms = lib.platforms.unix;
    mainProgram = "arc";
  };
}
