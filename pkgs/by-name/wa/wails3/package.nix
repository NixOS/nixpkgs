{
  lib,
  stdenv,
  buildGoModule,
  fetchFromGitHub,
  pkg-config,
  wrapGAppsHook4,
  webkitgtk_6_0,
}:

buildGoModule (finalAttrs: {
  pname = "wails3";
  version = "3.1.0";

  __structuredAttrs = true;

  src = fetchFromGitHub {
    owner = "wailsapp";
    repo = "wails";
    tag = "v${finalAttrs.version}";
    hash = "sha256-Eqi2QEOdgjeJXYRtFJSYgqovDXn8PFoF5QExwhFg/+8=";
  };

  sourceRoot = "source/v3";

  vendorHash = "sha256-VmWjstXfAcbNf/3XpP6pUPbq5K3EApSCANFVzKsruVE=";

  subPackages = [ "cmd/wails3" ];

  preCheck = ''
    export HOME=$(mktemp -d)
  '';

  nativeBuildInputs = [ pkg-config ];
  buildInputs = lib.optionals stdenv.hostPlatform.isLinux [ webkitgtk_6_0 ];

  # Abuse propagation math a little bit, so when nativeBuildInputs = [ wails3 ],
  # we also get nativeBuildInputs = [ pkg-config wrapGAppsHook4 ], buildInputs = [ webkitgtk_6_0 ].
  # On Darwin, wails uses WebKit from the Apple SDK, so the GTK parts are Linux-only.
  propagatedBuildInputs = [
    pkg-config
  ]
  ++ lib.optionals stdenv.hostPlatform.isLinux [
    wrapGAppsHook4
  ];
  depsTargetTargetPropagated = lib.optionals stdenv.hostPlatform.isLinux [ webkitgtk_6_0 ];

  meta = {
    description = "Build desktop applications using Go & Web Technologies, v3 alpha";
    homepage = "https://wails.io";
    license = lib.licenses.mit;
    mainProgram = "wails3";
    platforms = lib.platforms.unix;
  };
})
