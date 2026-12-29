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
  version = "0-unstable-2026-12-28";

  src = fetchFromGitHub {
    owner = "hchunhui";
    repo = "librime-lua";
    rev = "7c9b57634391bf147cab8e7bf83faa38c4e522e7";
    hash = "sha256-OY1XCWNjmrnzGS0CdKtBHmTb5slxmLAQbkzlAb4yFOA=";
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
