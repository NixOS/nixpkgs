{
  lib,
  fetchFromGitHub,
  rustPlatform,
  nixosTests,
  nix-update-script,
}:
rustPlatform.buildRustPackage (finalAttrs: {
  pname = "envfs";
  version = "1.3.1";

  src = fetchFromGitHub {
    owner = "Mic92";
    repo = "envfs";
    rev = finalAttrs.version;
    hash = "sha256-fkjNjsCOLrs7/0l+01LdQObVq2TCQU+g3+Bm1cIOmVI=";
  };

  cargoHash = "sha256-JdEff1ZF/y2zkeXseuoSqsj3fY42cUZmVlTYW7niPNQ=";

  postInstall = ''
    ln -s envfs $out/bin/mount.envfs
    ln -s envfs $out/bin/mount.fuse.envfs
  '';

  passthru = {
    tests = {
      inherit (nixosTests) envfs;
    };

    updateScript = nix-update-script { };
  };

  meta = {
    description = "Fuse filesystem that returns symlinks to executables based on the PATH of the requesting process";
    homepage = "https://github.com/Mic92/envfs";
    license = lib.licenses.mit;
    maintainers = with lib.maintainers; [ mic92 ];
    platforms = lib.platforms.linux;
  };
})
