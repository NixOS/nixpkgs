{
  stdenv,
  lib,
  fetchFromGitHub,
  bashNonInteractive,
  makeWrapper,
  pkg-config,
  which,
  perl,
  jq,
  libxrandr,
  coreutils,
  cairo,
  dbus,
  systemdLibs,
  gdk-pixbuf,
  glib,
  libx11,
  libxscrnsaver,
  wayland,
  wayland-protocols,
  libxinerama,
  libnotify,
  pango,
  xorgproto,
  librsvg,
  versionCheckHook,
  nix-update-script,
  withX11 ? true,
  withWayland ? true,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "dunst";
  version = "1.13.2";

  src = fetchFromGitHub {
    owner = "dunst-project";
    repo = "dunst";
    tag = "v${finalAttrs.version}";
    hash = "sha256-Idh/moq+OjD3VpZKJ3blO1JAK7PPX42z15rQz/JZb84=";
  };

  strictDeps = true;
  __structuredAttrs = true;

  nativeBuildInputs = [
    perl
    pkg-config
    which
    makeWrapper
    gdk-pixbuf # Setup hook for GDK_PIXBUF_MODULE_FILE
  ];

  buildInputs = [
    bashNonInteractive # Shebang of dunstctl
    systemdLibs # systemd.pc enables the user service
    cairo
    dbus
    gdk-pixbuf
    glib
    libnotify
    pango
    librsvg
  ]
  ++ lib.optionals withX11 [
    libx11
    libxscrnsaver
    libxinerama
    xorgproto
    libxrandr
  ]
  ++ lib.optionals withWayland [
    wayland
    wayland-protocols
  ];

  outputs = [
    "out"
    "man"
  ];

  makeFlags = [
    "PREFIX=$(out)"
    "VERSION=${finalAttrs.version}"
    "SYSCONFDIR=/etc/xdg"
    "SYSCONF_FORCE_NEW=0"
    "SERVICEDIR_DBUS=$(out)/share/dbus-1/services"
    "SERVICEDIR_SYSTEMD=$(out)/lib/systemd/user"
  ]
  ++ lib.optional (!withX11) "X11=0"
  ++ lib.optional (!withWayland) "WAYLAND=0";

  postInstall = ''
    wrapProgram $out/bin/dunst \
      --set GDK_PIXBUF_MODULE_FILE "$GDK_PIXBUF_MODULE_FILE"

    wrapProgram $out/bin/dunstctl \
      --prefix PATH : "${
        lib.makeBinPath [
          coreutils
          dbus
        ]
      }"

    substituteInPlace \
      $out/share/zsh/site-functions/_dunstctl \
      $out/share/bash-completion/completions/dunstctl \
      $out/share/fish/vendor_completions.d/{dunstctl,dunstify}.fish \
      --replace-fail "jq" "${lib.getExe jq}"
  '';

  nativeInstallCheckInputs = [
    versionCheckHook
  ];
  doInstallCheck = true;

  passthru = {
    updateScript = nix-update-script { };
  };

  meta = {
    description = "Lightweight and customizable notification daemon";
    homepage = "https://dunst-project.org/";
    changelog = "https://github.com/dunst-project/dunst/blob/${finalAttrs.src.tag}/CHANGELOG.md";
    license = lib.licenses.bsd3;
    mainProgram = "dunst";
    maintainers = with lib.maintainers; [
      gepbird
    ];
    # NOTE: 'unix' or even 'all' COULD work too, I'm not sure
    platforms = lib.platforms.linux;
  };
})
