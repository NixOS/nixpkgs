{
  lib,
  rustPlatform,
  fetchFromGitHub,
  pkg-config,
  dbus,
  aws-lc,
  stdenv,
}:

rustPlatform.buildRustPackage (finalAttrs: {
  pname = "music-discord-rpc";
  version = "0.8.0";

  src = fetchFromGitHub {
    owner = "patryk-ku";
    repo = "music-discord-rpc";
    tag = "v${finalAttrs.version}";
    hash = "sha256-gwNAMpzEwOWnBK+k6YS2sKEqbmcrWeGvxabD7s1aGhE=";
  };

  cargoHash = "sha256-1E0oF8V24jxHm4AWaQXXFb0/gtyGvE2HG4P50vWFw4o=";

  nativeBuildInputs = [
    pkg-config
  ];

  buildInputs = [
    aws-lc
    dbus
  ];

  checkFlags = [
    # require network access
    "--skip=covers::tests::test_deezer_cover_lookup"
    "--skip=covers::tests::test_itunes_cover_lookup"
    "--skip=covers::tests::test_musicbrainz_cover_lookup"
  ];

  postInstall = ''
    mkdir --parents $out/etc/systemd/user
    substitute music-discord-rpc.service $out/etc/systemd/user/music-discord-rpc.service \
      --replace-fail /usr/bin/music-discord-rpc $out/bin/music-discord-rpc
  '';

  meta = {
    description = "Cross-platform Discord rich presence for music with album cover and progress bar support";
    homepage = "https://github.com/patryk-ku/music-discord-rpc";
    changelog = "https://github.com/patryk-ku/music-discord-rpc/blob/${finalAttrs.src.tag}/CHANGELOG.md";
    license = lib.licenses.mit;
    maintainers = [ lib.maintainers.kamadorueda ];
    mainProgram = "music-discord-rpc";
  };
})
