{
  lib,
  stdenv,
  fetchurl,
  libpq,
  autoPatchelfHook,
  writeScript,
}:

let
  arch = if stdenv.hostPlatform.is64bit then "amd64" else "x86";
in
stdenv.mkDerivation rec {
  pname = "teamspeak-server";
  version = "3.13.9";

  src = fetchurl {
    url = "https://files.teamspeak-services.com/releases/server/${version}/teamspeak3-server_linux_${arch}-${version}.tar.bz2";
    sha256 =
      if stdenv.hostPlatform.is64bit then
        "sha256-NQSbCA0jsAHTIHnv8L4UBPLZeE+8dFeIdCLsE0wJXVo="
      else
        "sha256-cpjHyUzi7+/3SK9ndN50VVBE3s50I4ZO21QC7WKXoLo=";
  };

  buildInputs = [
    stdenv.cc.cc
    libpq
  ];

  nativeBuildInputs = [ autoPatchelfHook ];

  installPhase = ''
    runHook preInstall

    # Install files.
    mkdir -p $out/lib/teamspeak
    mv * $out/lib/teamspeak/

    # Make symlinks to the binaries from bin.
    mkdir -p $out/bin/
    ln -s $out/lib/teamspeak/ts3server $out/bin/ts3server
    ln -s $out/lib/teamspeak/tsdns/tsdnsserver $out/bin/tsdnsserver

    runHook postInstall
  '';

  passthru.updateScript = writeScript "update-teamspeak-server" ''
    #!/usr/bin/env nix-shell
    #!nix-shell -i bash -p common-updater-scripts curl gnugrep gnused

    set -eu -o pipefail

    # The downloads page no longer has an element with id="server" carrying the
    # version in child nodes, so scrape the tarball URLs it links instead. Those
    # are the distribution links themselves, which makes this the more direct
    # source: the page cannot advertise a version it does not host.
    version=$(curl -fsSL https://www.teamspeak.com/en/downloads/ \
      | grep -oE 'releases/server/[0-9]+\.[0-9]+\.[0-9]+/teamspeak3-server_linux_amd64-[0-9.]+\.tar\.bz2' \
      | head -1 \
      | sed -E 's|.*/server/([0-9]+(\.[0-9]+)+)/.*|\1|')

    # Fail loudly rather than pass an empty string to update-source-version,
    # which would otherwise "succeed" while rewriting nothing useful.
    if [[ ! "$version" =~ ^[0-9]+(\.[0-9]+)+$ ]]; then
      echo "could not determine the current server version (got '$version')" >&2
      exit 1
    fi

    # Ask the derivation where its .nix file is instead of hardcoding a path:
    # the package lives in pkgs/by-name now, so a hardcoded old location rots.
    nixFile=$(nix-instantiate --eval --strict -A "teamspeak_server.meta.position" \
      | sed -re 's^"(.*):[0-9]+"$^\1^')

    versionOld=$(nix-instantiate --eval --strict -A "teamspeak_server.version")

    # Both architectures live in one src attribute. Bump the 32-bit hash, park
    # the version back so the second call still sees a version change, then
    # bump the 64-bit hash.
    update-source-version teamspeak_server "$version" --system=i686-linux --file="$nixFile"

    sed -i -e "s/version = \"$version\";/version = $versionOld;/" "$nixFile"

    update-source-version teamspeak_server "$version" --system=x86_64-linux --file="$nixFile"
  '';

  meta = {
    description = "TeamSpeak voice communication server";
    homepage = "https://teamspeak.com/";
    sourceProvenance = with lib.sourceTypes; [ binaryNativeCode ];
    license = lib.licenses.teamspeak;
    platforms = [ "x86_64-linux" ];
    maintainers = with lib.maintainers; [
      arobyn
      gerschtli
    ];
  };
}
