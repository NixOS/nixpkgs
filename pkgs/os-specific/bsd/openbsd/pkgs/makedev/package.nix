{
  mkDerivation,
  openbsd-lib,
  stdenv,
  runtimeShell,
  m4,
}:

mkDerivation {
  pname = "MAKEDEV";
  path = "etc";
  noCC = true;

  patches = [ ./bash.patch ];

  extraNativeBuildInputs = [
    m4
  ];

  preBuild = ''
    cd etc.${openbsd-lib.mkBsdMachine stdenv.targetPlatform}
    mkdir -p $out/share/doc
  '';
  buildTargets = [ "MAKEDEV" ];

  # patch some build artifacts
  # gnu m4 doesn't seem to recognize the expr() macro but it's only used for simple arithmetic so we convert it to bash
  postBuild = ''
    substituteInPlace MAKEDEV --replace-fail "/bin/sh -" "${runtimeShell}"
    sed -E -i -e '/^PATH=.*/d' -e 's/expr\((.*)\)/$((\1))/g' MAKEDEV
  '';

  # The install procedure is also weird since this is supposed to live in /dev
  postInstall = ''
    mkdir -p $out/bin
    cp MAKEDEV $out/bin
    chmod +x $out/bin/MAKEDEV
  '';

  meta.mainProgram = "MAKEDEV";
}
