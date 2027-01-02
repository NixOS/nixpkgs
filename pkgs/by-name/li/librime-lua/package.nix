{
  lib,
  stdenvNoCC,
  fetchFromGitHub,
  unstableGitUpdater,
  lua5_2_compat,
}:
let
  lua = lua5_2_compat;
in

stdenvNoCC.mkDerivation {
  pname = "librime-lua";
  version = "0-unstable-2026-12-14";

  src = fetchFromGitHub {
    owner = "hchunhui";
    repo = "librime-lua";
    rev = "e4f42df4b6fe12c448926cf6d0a46fe594d92d9f";
    hash = "sha256-zqfD3Ns4w9wmPI3PXbSfR/EN2Ji2yowBKRXsz3gUdGc=";
  };

  propagatedBuildInputs = [ lua ];

  installPhase = ''
    runHook preInstall

    mkdir $out
    cp --archive --verbose src/ $out
    install --mode=644 --verbose --target-directory=$out CMakeLists.txt  LICENSE  README.md

    runHook postInstall
  '';

  passthru.updateScript = unstableGitUpdater { hardcodeZeroVersion = true; };

  meta = {
    description = "Extending RIME with Lua scripts";
    homepage = "https://github.com/hchunhui/librime-lua";
    license = lib.licenses.bsd3;
    maintainers = with lib.maintainers; [
      linj
      xddxdd
    ];
  };
}
