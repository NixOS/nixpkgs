{
  lib,
  stdenv,
  fetchFromGitHub,
  systemd,
  nix-update-script,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "umtp-responder";
  version = "1.8.1";

  __structuredAttrs = true;

  src = fetchFromGitHub {
    owner = "viveris";
    repo = "uMTP-Responder";
    tag = "umtprd-${finalAttrs.version}";
    hash = "sha256-kZXuEgyxNHKbuZjoMpOVjt6ygiar73/C1FsF942pjFM=";
  };

  # systemd notify support
  makeFlags = [ "SYSTEMD=1" ];

  buildInputs = [ systemd ];

  strictDeps = true;

  installPhase = ''
    runHook preInstall

    install -Dm755 umtprd -t $out/bin
    install -Dm644 conf/umtprd.conf $out/share/umtp-responder/umtprd.conf

    runHook postInstall
  '';

  passthru.updateScript = nix-update-script { };

  meta = {
    description = "Lightweight USB Media Transfer Protocol (MTP) responder daemon for GNU/Linux";
    homepage = "https://github.com/viveris/uMTP-Responder";
    changelog = "https://github.com/viveris/uMTP-Responder/blob/master/Release-notes.txt";
    license = lib.licenses.gpl3Only;
    maintainers = with lib.maintainers; [ phodina ];
    platforms = lib.platforms.linux;
    mainProgram = "umtprd";
  };
})
