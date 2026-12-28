{
  lib,
  buildGoModule,
  fetchFromGitHub,
  substitute,
  yarn-berry_4,
  callPackage,
  pkg-config,
  vips,
  makeWrapper,
  nixosTests,
}:
buildGoModule (finalAttrs: {
  pname = "koito";
  version = "0.3.3";
  src = fetchFromGitHub {
    owner = "gabehf";
    repo = "koito";
    rev = "v${finalAttrs.version}";
    hash = "sha256-vFTTmtdkmh9ZBlZGSzJg+xJNKzWGysRd5GJAhPtQw6Q=";

    # Remove when upstream updates to Yarn 4.15
    # https://github.com/gabehf/Koito/blob/main/client/package.json#L44
    postFetch = ''
      cd $out/client
      patch -p1 < ${
        (substitute {
          src = ./yarn-fix.patch;
          substitutions = [
            "--replace-fail"
            "YARN_LOCKFILE_VERSION_PLACEHOLDER"
            yarn-berry_4.lockfileVersion
          ];
        })
      }
    '';
  };
  __structuredAttrs = true;

  vendorHash = "sha256-sBFZYvYYcQXl+CQetwzwg7nSpSpPcMM3yx+5J1Wihto=";

  nativeBuildInputs = [
    pkg-config
    makeWrapper
  ];

  buildInputs = [ vips ];

  ldflags = [
    "-s"
    "-w"
    "-X main.Version=${finalAttrs.version}"
  ];

  postInstall = ''
    mv $out/bin/api $out/bin/.koito-wrapped

    mkdir -p $out/share
    cp -r --no-preserve=mode ${finalAttrs.passthru.client}/client $out/share/client

    makeWrapper $out/bin/.koito-wrapped $out/bin/koito \
      --run "cd $out/share"
  '';

  passthru = {
    client = callPackage ./client.nix {
      inherit (finalAttrs) src version;
      inherit yarn-berry_4;
    };

    tests = {
      inherit (nixosTests) koito;
    };

    updateScript = ./update.sh;
  };

  meta = {
    description = "Modern, themeable scrobbler that you can use with any program that scrobbles to a custom ListenBrainz URL";
    homepage = "https://koito.io";
    license = lib.licenses.mit;
    maintainers = with lib.maintainers; [ iv-nn ];
    mainProgram = "koito";
    knownVulnerabilities = [ "CVE-2026-72591" ];
  };
})
