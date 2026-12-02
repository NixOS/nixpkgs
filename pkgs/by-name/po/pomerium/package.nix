{
  buildGo126Module,
  buildNpmPackage,
  callPackage,
  fetchFromGitHub,
  jq,
  lib,
  nixosTests,
  pomerium-cli,
  stdenv,
}:

let
  inherit (lib)
    concatStringsSep
    concatMap
    id
    mapAttrsToList
    ;

  pomerium-envoy = callPackage ./pomerium-envoy.nix { };

  version = "0.33.4";
  src = fetchFromGitHub {
    owner = "pomerium";
    repo = "pomerium";
    rev = "v${version}";
    hash = "sha256-oXq7ZZt2DsgUEIB8BvxbTMWVUD5kaLgG8KssYYk8yQg=";
  };
  vendorHash = "sha256-CZGgCEUfUj2+7G9OpRrhJvZ3exFxAqWYsBmUd59pYPo=";

  # Needed because buildGoModule does not support go workspaces yet.
  # We use Go's workspace vendor command.
  overrideModAttrs = _: {
    buildPhase = ''
      runHook preBuild

      go work vendor -e -v

      runHook postBuild
    '';
  };
in
buildGo126Module (finalAttrs: {
  pname = "pomerium";
  inherit
    src
    version
    vendorHash
    overrideModAttrs
    ;

  nativeBuildInputs = [ jq ];

  ui = buildNpmPackage {
    pname = "pomerium-ui";
    inherit (finalAttrs) version;
    src = "${finalAttrs.src}/ui";

    npmDepsHash = "sha256-Vag3gRsCMCMcf+aPE9MRLweZkiFsY6FjGdlkhgC1CBg=";

    installPhase = ''
      runHook preInstall
      cp -R dist $out
      runHook postInstall
    '';
  };

  subPackages = [
    "cmd/pomerium"
  ];

  ldflags =
    let
      # Set a variety of useful meta variables for stamping the build with.
      setVars = {
        "github.com/pomerium/pomerium/internal/version" = {
          Version = "v${finalAttrs.version}";
          BuildMeta = "nixpkgs";
          ProjectName = "pomerium";
          ProjectURL = "github.com/pomerium/pomerium";
        };
      };
      concatStringsSpace = list: concatStringsSep " " list;
      mapAttrsToFlatList = fn: list: concatMap id (mapAttrsToList fn list);
      varFlags = concatStringsSpace (
        mapAttrsToFlatList (
          package: packageVars:
          mapAttrsToList (variable: value: "-X ${package}.${variable}=${value}") packageVars
        ) setVars
      );
    in
    [
      "${varFlags}"
    ];

  preBuild = ''
    # Verify pomerium-envoy.nix matches the envoy-custom revision pinned in go.mod.
    goModEnvoyRev=$(sed -n 's|.*github.com/pomerium/envoy-custom .*-\([0-9a-f]\{12\}\)$|\1|p' go.mod)
    if [[ -z "$goModEnvoyRev" || "${pomerium-envoy.src.rev}" != "$goModEnvoyRev"* ]]; then
      echo "ERROR: go.mod references pomerium/envoy-custom rev '$goModEnvoyRev', but pomerium-envoy.nix is at '${pomerium-envoy.src.rev}'; run pomerium/updater.sh" >&2
      exit 1
    fi

    # Insert embedded envoy built from source.
    envoyFile="envoy-${stdenv.hostPlatform.go.GOOS}-${stdenv.hostPlatform.go.GOARCH}"
    cp "${lib.getExe pomerium-envoy}" "pkg/envoy/files/$envoyFile"
    jq -n \
      --arg filename "$envoyFile" \
      --argjson size "$(stat -c %s "pkg/envoy/files/$envoyFile")" \
      --arg digest "sha256:$(sha256sum "pkg/envoy/files/$envoyFile" | cut -f1 -d' ')" \
      --arg version "${pomerium-envoy.version}" \
      --arg rev "${pomerium-envoy.src.rev}" \
      '{
        filename: $filename,
        size: $size,
        digest: $digest,
        version: $version,
        labels: {
          BUILD_SCM_REMOTE: "https://github.com/pomerium/envoy-custom.git",
          BUILD_SCM_REVISION: $rev
        }
      }' > "pkg/envoy/files/$envoyFile.lock"

    # put the built UI files where they will be picked up as part of binary build
    cp -r ${finalAttrs.ui}/* ui/dist
  '';

  installPhase = ''
    install -Dm0755 $GOPATH/bin/pomerium $out/bin/pomerium
  '';

  passthru = {
    envoy = pomerium-envoy;
    tests = {
      inherit (nixosTests) pomerium;
      inherit pomerium-cli;
    };
    updateScript = ./updater.sh;
  };

  meta = {
    homepage = "https://pomerium.io";
    description = "Authenticating reverse proxy";
    mainProgram = "pomerium";
    license = lib.licenses.asl20;
    maintainers = with lib.maintainers; [
      lukegb
      devusb
    ];
    platforms = [
      "x86_64-linux"
      "aarch64-linux"
    ];
  };
})
