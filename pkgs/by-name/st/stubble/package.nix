{
  lib,
  stdenv,
  fetchFromGitHub,
  python3,
}:

let
  python = python3.withPackages (
    ps: with ps; [
      libfdt
      pefile
      pyelftools
    ]
  );
in
stdenv.mkDerivation (finalAttrs: {
  pname = "stubble";
  version = "0-unstable-2026-12-12";

  src = fetchFromGitHub {
    owner = "ubuntu";
    repo = "stubble";
    rev = "b5bc8bad571e59428b7770d87537876d3cb81cc6";
    hash = "sha256-t+MZcfYPT8cwoC6GvHZXjM+77gToQtz2i5aXSw+HSuE=";
  };

  nativeBuildInputs = [ python ];

  __structuredAttrs = true;

  enableParallelBuilding = true;
  strictDeps = true;

  makeFlags = [
    "ARCH=${stdenv.hostPlatform.parsed.cpu.name}"
    "PREFIX=$(out)"
  ];

  postPatch = ''
    patchShebangs elf2efi.py stubblify hwids/finddtbs.py
  '';

  postInstall = ''
    install -Dm755 hwids/finddtbs.py $out/share/stubble/finddtbs.py
  '';

  doInstallCheck = true;
  installCheckPhase = ''
    runHook preInstallCheck

    $out/bin/stubblify --help >/dev/null
    ${python.interpreter} -c 'import libfdt'
    test -x $out/share/stubble/finddtbs.py
    test -r $out/lib/stubble/stubble.efi

    runHook postInstallCheck
  '';

  meta = {
    description = "DTB-loading UEFI kernel stub and hardware-ID database";
    homepage = "https://github.com/ubuntu/stubble";
    license = with lib.licenses; [
      lgpl21Plus
      bsd0
    ];
    teams = [ lib.teams.boot-security ];
    platforms = [
      "x86_64-linux"
      "aarch64-linux"
      "riscv64-linux"
    ];
    mainProgram = "stubblify";
  };
})
