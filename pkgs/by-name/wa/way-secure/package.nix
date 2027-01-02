{
  fetchFromSourcehut,
  installShellFiles,
  lib,
  rustPlatform,
  nix-update-script,
}:
rustPlatform.buildRustPackage (finalAttrs: {
  pname = "way-secure";
  version = "0.2.1";

  __structuredAttrs = true;

  src = fetchFromSourcehut {
    owner = "~whynothugo";
    repo = "way-secure";
    tag = "v${finalAttrs.version}";
    hash = "sha256-fUK5y4U/g3nGnGSPwHykAok0VfddY4Sp/QItd3u5Ers=";
  };

  cargoHash = "sha256-QzPJPUQjwAtqJiCqQM8lmtdxQDOLTsZrIIpjkyKNDNI=";

  nativeBuildInputs = [ installShellFiles ];

  postInstall = ''
    installManPage "$src/way-secure.1"
  '';

  doInstallCheck = true;

  installCheckPhase = ''
    runHook preInstallCheck
    "$out/bin/way-secure" --help
    runHook postInstallCheck
  '';
  passthru.updateScript = nix-update-script { };

  meta = {
    description = "Helper for creating Wayland security contexts";
    homepage = "https://git.sr.ht/~whynothugo/way-secure";
    license = lib.licenses.isc;
    maintainers = with lib.maintainers; [ jluttine ];
    mainProgram = "way-secure";
    platforms = lib.platforms.linux;
  };
})
