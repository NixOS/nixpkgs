{
  lib,
  stdenv,
  fetchFromGitHub,
  nix-update-script,
  cmake,
  obs-studio,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "obs-browser-transition";
  version = "0.1.3";

  strictDeps = true;
  __structuredAttrs = true;

  src = fetchFromGitHub {
    owner = "exeldro";
    repo = "obs-browser-transition";
    tag = finalAttrs.version;
    hash = "sha256-m5UDqnqipkybXAZqS7c2Sj/mJKrDBkXElyc0I+c1BmE=";
  };

  nativeBuildInputs = [ cmake ];
  buildInputs = [ obs-studio ];

  # obs_source_set_monitoring_type is deprecated since OBS 33
  env.NIX_CFLAGS_COMPILE = toString (
    [ "-Wno-error=deprecated-declarations" ]
    # OBS's old plugin helpers give clang -stdlib=libc++ for C too, with -Werror.
    ++ lib.optional stdenv.cc.isClang "-Wno-error=unused-command-line-argument"
  );

  cmakeFlags = [
    (lib.cmakeBool "LINUX_PORTABLE" false)
  ];

  passthru.updateScript = nix-update-script { };

  meta = {
    description = "Plugin for OBS Studio to show a browser source during scene transition";
    homepage = "https://github.com/exeldro/obs-browser-transition";
    maintainers = with lib.maintainers; [
      flexiondotorg
      mistyttm
    ];
    license = lib.licenses.gpl2Only;
    inherit (obs-studio.meta) platforms;
  };
})
