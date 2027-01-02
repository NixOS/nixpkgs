{
  lib,
  stdenv,
  buildPackages,
  fetchFromGitHub,
  unstableGitUpdater,
}:

let
  python = buildPackages.python3.withPackages (
    ps: with ps; [
      libfdt
      pefile
      pyelftools
    ]
  );
in
stdenv.mkDerivation (finalAttrs: {
  pname = "stubble";
  version = "0-unstable-2026-12-13";

  src = fetchFromGitHub {
    owner = "ubuntu";
    repo = "stubble";
    rev = "b5bc8bad571e59428b7770d87537876d3cb81cc6";
    hash = "sha256-t+MZcfYPT8cwoC6GvHZXjM+77gToQtz2i5aXSw+HSuE=";
  };

  nativeBuildInputs = [ python ];

  strictDeps = true;
  __structuredAttrs = true;

  enableParallelBuilding = true;

  makeFlags = [
    "ARCH=${stdenv.hostPlatform.parsed.cpu.name}"
    "PREFIX=$(out)"
  ];

  postPatch = ''
    patchShebangs elf2efi.py stubblify hwids/finddtbs.py
    substituteInPlace stubblify \
      --replace-fail '{{PROJECT_VERSION}}' '${finalAttrs.version}' \
      --replace-fail '{{VERSION_TAG}}' '${finalAttrs.src.rev}'
  '';

  postInstall = ''
    install -Dm755 hwids/finddtbs.py $out/share/stubble/finddtbs.py
    install -d $out/libexec/stubble
    ln -s ../../share/stubble/finddtbs.py $out/libexec/stubble/finddtbs.py
    install -Dm644 README.md $out/share/doc/stubble/README.md
  '';

  passthru.updateScript = unstableGitUpdater { hardcodeZeroVersion = true; };

  meta = {
    description = "DTB-loading UEFI kernel stub, hardware-ID database, and image-building utilities";
    homepage = "https://github.com/ubuntu/stubble";
    license = with lib.licenses; [
      lgpl21Plus
      bsd0
    ];
    maintainers = [ lib.maintainers.dmfrpro ];
    platforms = [
      "x86_64-linux"
      "aarch64-linux"
      "riscv64-linux"
    ];
    mainProgram = "stubblify";
  };
})
