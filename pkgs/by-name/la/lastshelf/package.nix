{
  lib,
  stdenvNoCC,
  fetchFromGitea,
  makeWrapper,
  nix-update-script,
  python3,
}:

let
  python = python3.withPackages (ps: [
    ps.certifi
    ps.libtorrent-rasterbar
  ]);
in
stdenvNoCC.mkDerivation (finalAttrs: {
  __structuredAttrs = true;
  strictDeps = true;

  pname = "lastshelf";
  version = "1.5.2";

  src = fetchFromGitea {
    domain = "git.thelastshelf.org";
    owner = "thelastshelf";
    repo = "lastshelf";
    tag = "v${finalAttrs.version}";
    hash = "sha256-7rKJ767dDUMVtWuq7kxaNvSuL/hNkBsoMMKP32BOUi8=";
  };

  nativeBuildInputs = [ makeWrapper ];

  dontBuild = true;

  doCheck = true;

  # Upstream's runner, which keeps the tests off the network. The full suite
  # takes about half an hour and some files fail in the sandbox (they need git,
  # Windows, or more), so only a fast subset runs here.
  checkPhase = ''
    runHook preCheck

    HOME="$TMPDIR" ${python.interpreter} tests/run_all.py \
      big_library calibre catalog connect data_folder donate download_plans \
      engine extras memory method my_shelf names other_websites outside \
      own_files packages plan_books qbit_flow reader routes seeders \
      server_data share_scan slow_qbittorrent transfer two_copies \
      whole_torrents

    runHook postCheck
  '';

  # The tests serve and seed on loopback.
  __darwinAllowLocalNetworking = true;

  # Same file set as upstream's Dockerfile.
  installPhase = ''
    runHook preInstall

    mkdir -p "$out/share/lastshelf"
    cp -r lastshelf*.py motor_piezas.py share_mine.py ui "$out/share/lastshelf/"

    makeWrapper '${python.interpreter}' "$out/bin/lastshelf" \
      --add-flags "-I $out/share/lastshelf/lastshelf.py"

    runHook postInstall
  '';

  passthru.updateScript = nix-update-script { };

  meta = {
    description = "Choose, download and read individual books from public shadow-library torrents";
    homepage = "https://thelastshelf.org";
    changelog = "https://git.thelastshelf.org/thelastshelf/lastshelf/releases/tag/v${finalAttrs.version}";
    license = lib.licenses.agpl3Plus;
    maintainers = with lib.maintainers; [ manfredmacx ];
    mainProgram = "lastshelf";
    platforms = lib.platforms.unix;
  };
})
