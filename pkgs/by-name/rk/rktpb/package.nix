{
  lib,
  rustPlatform,
  fetchFromGitHub,
  pkg-config,
  oniguruma,
  nixosTests,
}:

rustPlatform.buildRustPackage {
  pname = "rktpb";
  version = "1.0.0-unstable-2024-08-18";

  src = fetchFromGitHub {
    owner = "SergioBenitez";
    repo = "rktpb";
    rev = "c8cec63d1145542b510d83ae5d337d7bf768738c";
    hash = "sha256-SyHy4dI2MMipm9wWhpWq8i7YS/4TYw6kcoeLv369tHY=";
  };

  __structuredAttrs = true;

  nativeBuildInputs = [ pkg-config ];
  buildInputs = [ oniguruma ];

  postInstall = ''
    mkdir -p "$out/share/rktpb"
    cp -r static templates "$out/share/rktpb"
  '';

  postPatch = ''
    cp ${./Cargo.lock} Cargo.lock
  '';
  cargoLock.lockFile = ./Cargo.lock;

  passthru.tests = {
    inherit (nixosTests) rktpb;
  };

  meta = {
    description = "Rocket Powered Pastebin";
    homepage = "https://github.com/SergioBenitez/rktpb";
    maintainers = with lib.maintainers; [ JackeyDragon ];
    license = lib.licenses.agpl3Only;
    mainProgram = "rktpb";
  };
}
