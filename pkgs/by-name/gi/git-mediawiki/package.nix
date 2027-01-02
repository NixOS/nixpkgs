{
  lib,
  stdenvNoCC,
  fetchFromGitHub,
  makeBinaryWrapper,
  perlPackages,
  git,
  nix-update-script,
}:

let
  inherit (perlPackages) perl;

  perlPath = perlPackages.makeFullPerlPath (
    with perlPackages;
    [
      DateTimeFormatISO8601
      HTMLTree
      LWP
      LWPProtocolHttps
      MediaWikiAPI
      URI
    ]
  );
in
stdenvNoCC.mkDerivation {
  pname = "git-mediawiki";
  version = "0-unstable-2026-01-27";

  src = fetchFromGitHub {
    owner = "Git-Mediawiki";
    repo = "Git-Mediawiki";
    rev = "c493d54bb1504d2efc02372e37b2e66c3c6e5530";
    hash = "sha256-s4z1BOOeNTbDCukdi5VxjFIbfLBckT0zTuIuX9YPbJY=";
  };

  __structuredAttrs = true;
  strictDeps = true;

  nativeBuildInputs = [ makeBinaryWrapper ];

  buildInputs = [ perl ];

  dontBuild = true;

  installPhase = ''
    runHook preInstall

    install -D \
      --target-directory="$out/bin" \
      git-remote-mediawiki git-mw
    install -D --mode=644 \
      --target-directory="$out/${perl.libPrefix}/Git" \
      Git/Mediawiki.pm
    install -D --mode=644 \
      --target-directory="$out/share/doc/git-mediawiki" \
      README.md docs/*.md

    runHook postInstall
  '';

  postFixup = ''
    for program in git-remote-mediawiki git-mw; do
      wrapProgram "$out/bin/$program" \
        --prefix PERL5LIB : "${perlPath}" \
        --prefix PERL5LIB : "${git}/${perl.libPrefix}" \
        --prefix PERL5LIB : "$out/${perl.libPrefix}" \
        --suffix PATH : "${lib.makeBinPath [ git ]}"
    done
  '';

  doInstallCheck = true;

  installCheckPhase = ''
    runHook preInstallCheck

    "$out/bin/git-mw" help | grep --fixed-strings "git mw commands are"
    { "$out/bin/git-remote-mediawiki" 2>&1 || true; } |
      grep --fixed-strings "was not called with a correct number of"

    runHook postInstallCheck
  '';

  passthru.updateScript = nix-update-script { extraArgs = [ "--version=branch" ]; };

  meta = {
    description = "Git remote helper for MediaWiki wikis";
    homepage = "https://github.com/Git-Mediawiki/Git-Mediawiki";
    license = lib.licenses.gpl2Plus;
    maintainers = with lib.maintainers; [ yiyu ];
    mainProgram = "git-mw";
    platforms = lib.platforms.all;
  };
}
