{
  rustPlatform,
  authentik,
  pkg-config,
  aws-lc,
  cacert,
  zstd,
  cargoHash,
}:

rustPlatform.buildRustPackage {
  pname = "authentik-proxy-outpost";
  inherit (authentik) version src;
  inherit (authentik.worker) env nativeBuildInputs;

  postPatch = authentik.worker.disableFips;
  inherit cargoHash;

  buildInputs = [
    aws-lc
    zstd
  ];

  nativeCheckInputs = [
    cacert
  ];

  buildNoDefaultFeatures = true;
  buildFeatures = [ "proxy" ];
  cargoBuildFlags = [
    "--package"
    "authentik"
  ];

  meta = authentik.meta // {
    description = "Authentik proxy outpost which is used for HTTP reverse proxy authentication";
    homepage = "https://goauthentik.io/docs/providers/proxy/";
    mainProgram = "authentik";
  };
}
