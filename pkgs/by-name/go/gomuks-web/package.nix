{
  lib,
  fetchFromGitHub,
  fetchNpmDeps,
  buildGoModule,
  nodejs,
  npmHooks,
  pkg-config,
  libheif,
}:

buildGoModule (finalAttrs: {
  pname = "gomuks-web";
  version = "26.12";
  tag = "v0.2612.0";

  src = fetchFromGitHub {
    owner = "gomuks";
    repo = "gomuks";
    inherit (finalAttrs) tag;
    hash = "sha256-c9Dq7+tGvsf5Fg23YpB0OS1GllclfsOmKF1ccvW1fFc=";
  };

  proxyVendor = true;
  vendorHash = "sha256-838ZwBCkSG5h/oN/2FQ0zc7tAhkaufjkvVAZoIBeZNQ=";

  nativeBuildInputs = [
    nodejs
    npmHooks.npmConfigHook
    pkg-config
  ];

  buildInputs = [
    libheif
  ];

  env = {
    npmRoot = "web";
    npmDeps = fetchNpmDeps {
      src = "${finalAttrs.src}/web";
      hash = "sha256-5Es2Eq0xfzoB9RzGqn3xdlX2xeo+OjpGl3wDeXqrBlc=";
    };
  };

  postPatch = ''
    substituteInPlace ./web/build-wasm.sh \
      --replace-fail 'go.mau.fi/gomuks/version.Tag=$(git describe --exact-match --tags 2>/dev/null)' "go.mau.fi/gomuks/version.Tag=${finalAttrs.src.tag}" \
      --replace-fail 'go.mau.fi/gomuks/version.Commit=$(git rev-parse HEAD)' "go.mau.fi/gomuks/version.Commit=unknown" \
      --replace-fail 'go.mau.fi/gomuks/version.BuildTime=`date -Iseconds`' 'go.mau.fi/gomuks/version.BuildTime=$(date -u -d @$SOURCE_DATE_EPOCH -Iseconds)'
  '';

  doCheck = false;

  tags = [
    "libheif"
    "sqlite_fts5"
  ];

  ldflags = [
    "-X 'go.mau.fi/gomuks/version.Tag=${finalAttrs.src.tag}'"
    "-X 'go.mau.fi/gomuks/version.Commit=unknown'"
    "-X 'go.mau.fi/gomuks/version.BuildTime=$(date -u -d @$SOURCE_DATE_EPOCH -Iseconds)'"
    "-X \"maunium.net/go/mautrix.GoModVersion=$(cat go.mod | grep 'maunium.net/go/mautrix ' | head -n1 | awk '{ print $2 })\""
  ];

  subPackages = [
    "cmd/gomuks"
    "cmd/gomuks-terminal"
    "cmd/archivemuks"
  ];

  preBuild = ''
    CGO_ENABLED=0 go generate ./web
  '';

  postInstall = ''
    mv $out/bin/gomuks $out/bin/gomuks-web
  '';

  passthru.updateScript = ./update.sh;

  __structuredAttrs = true;

  meta = {
    mainProgram = "gomuks-web";
    description = "Matrix client written in Go";
    homepage = "https://github.com/tulir/gomuks";
    license = lib.licenses.agpl3Only;
    maintainers = with lib.maintainers; [
      zaphyra
      logn
    ];
    platforms = lib.platforms.unix;
  };
})
