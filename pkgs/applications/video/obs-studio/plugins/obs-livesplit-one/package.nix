{
  lib,
  fetchFromGitHub,
  rustPlatform,
  aws-lc,
  cmake,
  fontconfig,
  obs-studio,
  pkg-config,
  nix-update-script,
}:

rustPlatform.buildRustPackage (finalAttrs: {
  pname = "obs-livesplit-one";
  version = "0.5.3";

  __structuredAttrs = true;

  src = fetchFromGitHub {
    owner = "LiveSplit";
    repo = "obs-livesplit-one";
    tag = "v${finalAttrs.version}";
    hash = "sha256-yK2o3W2rwalPbmPOiB4M6tuBBSxl9ztaWqvUqeoTqVg=";
  };

  cargoHash = "sha256-a3G/3R+Y5EPf0Gf40U2/Iehbqvsf6KzD2Vv/zqF/h/k=";

  nativeBuildInputs = [
    cmake
    pkg-config
  ];
  buildInputs = [
    aws-lc
    fontconfig
    obs-studio
  ];

  postInstall = ''
    mkdir $out/lib/obs-plugins/
    mv $out/lib/libobs_livesplit_one.so $out/lib/obs-plugins/obs-livesplit-one.so
  '';

  passthru.updateScript = nix-update-script { };

  meta = {
    description = "OBS Studio plugin for adding LiveSplit One as a source";
    homepage = "https://github.com/LiveSplit/obs-livesplit-one";
    license = with lib.licenses; [
      asl20
      mit
    ];
    maintainers = with lib.maintainers; [
      Bauke
      mistyttm
    ];
    platforms = lib.platforms.linux;
  };
})
