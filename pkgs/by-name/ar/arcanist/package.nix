{
  bison,
  cacert,
  fetchgit,
  flex,
  php,
  lib,
  stdenv,
  installShellFiles,
  which,
  python3,
  bashNonInteractive,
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
stdenv.mkDerivation (finalAttrs: {
  pname = "arcanist";
  version = "2026.27";

  src = fetchgit {
    url = "https://we.phorge.it/source/arcanist.git";
    tag = finalAttrs.version;
    hash = "sha256-6W6JXvWP8r75tLkD2zY/0CqGxoPyVciT5SuGh78BQg8=";
  };

  patches = [
    ./dont-require-python3-in-path.patch
  ];

  strictDeps = true;
  __structuredAttrs = true;

  # python3 stays in buildInputs so patchShebangs resolves the
  # arcanoid.py shebang; php also runs at build time (xhpast codegen).
  buildInputs = [
    python3
    php
    bashNonInteractive
  ];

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

  meta = {
    description = "Command line interface to Phorge and Phabricator";
    homepage = "https://phorge.it/";
    license = lib.licenses.asl20;
    maintainers = with lib.maintainers; [ fgaz ];
    platforms = lib.platforms.unix;
    mainProgram = "arc";
  };
})
