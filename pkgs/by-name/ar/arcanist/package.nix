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
<<<<<<< HEAD
<<<<<<< HEAD
=======
<<<<<<< HEAD
=======
  bashNonInteractive,
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
  bashNonInteractive,
=======
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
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
  version = "0-unstable-2026-07-19";

  # The phorgeit fork is the maintained continuation of the upstream
  # (archived) phacility/arcanist.
  src = fetchFromGitHub {
    owner = "phorgeit";
    repo = "arcanist";
    rev = "b084cd508f587aaa2ed6fef5e2cee163b4bdd259";
    hash = "sha256-8QxRCYF4gnuuOBO2lZm9bbfj0ApeqUobPy/MXfhH8zE=";
  };

  patches = [
    ./dont-require-python3-in-path.patch
  ];

  strictDeps = true;
  __structuredAttrs = true;

  # python3 stays in buildInputs so patchShebangs resolves the
  # arcanoid.py shebang; php also runs at build time (xhpast codegen).
<<<<<<< HEAD
<<<<<<< HEAD
  buildInputs = [ python3 ];
=======
<<<<<<< HEAD
<<<<<<< HEAD
  buildInputs = [ python3 ];
=======
=======
=======
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
  buildInputs = [
    python3
    php
    bashNonInteractive
  ];
<<<<<<< HEAD
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
=======
  buildInputs = [ python3 ];
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)

  nativeBuildInputs = [
    bison
    flex
    installShellFiles
    php
  ];

  postPatch = lib.optionalString stdenv.hostPlatform.isAarch64 ''
    substituteInPlace support/xhpast/Makefile \
      --replace-fail "-minline-all-stringops" ""
  '';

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
    homepage = "https://we.phorge.it/";
    license = lib.licenses.asl20;
    platforms = lib.platforms.unix;
    mainProgram = "arc";
  };
}
