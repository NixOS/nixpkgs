{
  lib,
  rustPlatform,
  fetchFromGitLab,

  libzip,
  openssl,
  pkg-config,

  berryVersion,
  berryCacheVersion,
}:

rustPlatform.buildRustPackage (finalAttrs: {
  pname = "yarn-berry-${toString berryVersion}-fetcher";
  version = "1.3.2";

  __structuredAttrs = true;

  src = fetchFromGitLab {
    domain = "cyberchaos.dev";
    owner = "yuka";
    repo = "yarn-berry-fetcher";
    tag = finalAttrs.version;
    hash = "sha256-oOlwhDLrjBMKuDnM4CVqXUi5kEDLs/fz5ktjsDVzPUQ=";
  };

  # Bump lockfile to bindgen 0.72 to fix build with clang 23
  cargoPatches = [ ./bindgen-0.72.patch ];

  # axfive-libzip pins bindgen to 0.71, allow it to use 0.72
  postPatch = ''
    sed -i -e '/^\[build-dependencies.bindgen\]$/{n;s/^version = "0.71"$/version = "0.72"/}' \
      "$cargoDepsCopy"/source-registry-0/axfive-libzip-sys-*/Cargo.toml
  '';

  cargoHash = "sha256-PaxS8Y97qhVAsIdohETNEyJ+6F+eOdY1CaiEWTvc34U=";

  env.YARN_ZIP_SUPPORTED_CACHE_VERSION = berryCacheVersion;
  env.LIBZIP_SYS_USE_PKG_CONFIG = 1;

  impureEnvVars = lib.fetchers.proxyImpureEnvVars;

  nativeBuildInputs = [
    rustPlatform.bindgenHook
    pkg-config
  ];
  buildInputs = [
    libzip
    openssl
  ];

  meta = {
    homepage = "https://cyberchaos.dev/yuka/yarn-berry-fetcher";
    license = lib.licenses.mit;
    mainProgram = "yarn-berry-fetcher";
    maintainers = with lib.maintainers; [
      flokli
    ];
  };
})
