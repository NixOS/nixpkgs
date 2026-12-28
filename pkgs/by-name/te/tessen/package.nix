{
  lib,
  stdenvNoCC,
  fetchFromGitHub,
  makeWrapper,
  installShellFiles,
  wtype,
  wl-clipboard,
  pass,
  bemenu,
  scdoc,
  # Packaging-time choice of the programs wrapped into tessen's PATH, e.g.
  # `tessen.override { passBackend = pkgs.passage; dmenuBackend = pkgs.fuzzel; }`.
  # Set either to `null` to wrap nothing and let tessen's auto-detection find
  # them on the user's PATH (or point it at any backend executable with
  # `tessen -p /path/to/exe`).
  passBackend ? pass,
  dmenuBackend ? bemenu,
}:

stdenvNoCC.mkDerivation (finalAttrs: {
  pname = "tessen";
  version = "2.3.0";

  # INFO: Upstream (git.sr.ht/~ayushnix/tessen, mirrored on codeberg and
  #       github) was archived on 2025-05-01. This fork continues maintenance
  #       on the preserved upstream history; v2.3.0 adds the `passage`
  #       backend and backend executable paths.
  src = fetchFromGitHub {
    owner = "o-abreu";
    repo = "tessen";
    rev = "v${finalAttrs.version}";
    hash = "sha256-DjtHdUO0/hw2J1yKkfm6zf02DhxMr3ugb406m9BOtac=";
  };

  nativeBuildInputs = [
    makeWrapper
    installShellFiles
    scdoc
  ];

  strictDeps = true;
  __structuredAttrs = true;

  dontBuild = true;

  installPhase = ''
    runHook preInstall
    install -D tessen $out/bin/tessen
    wrapProgram $out/bin/tessen --prefix PATH : ${
      lib.makeBinPath (
        [
          wtype
          wl-clipboard
        ]
        ++ lib.optional (passBackend != null) passBackend
        ++ lib.optional (dmenuBackend != null) dmenuBackend
      )
    }
    runHook postInstall
  '';

  postInstall = ''
    scdoc < man/tessen.1.scd > man/tessen.1
    scdoc < man/tessen.5.scd > man/tessen.5
    installManPage man/*.{1,5}
    installShellCompletion --cmd tessen \
      --bash completion/tessen.bash-completion \
      --fish completion/tessen.fish-completion
    install -Dm644 config $out/share/tessen/config
  '';

  meta = {
    homepage = "https://github.com/o-abreu/tessen";
    changelog = "https://github.com/o-abreu/tessen/releases/tag/v${finalAttrs.version}";
    description = "Interactive menu to autotype and copy Pass, GoPass and Passage data";
    longDescription = ''
      tessen is a bash script that autotypes and copies data from
      password-store (pass), gopass and passage files on Wayland. The store
      backend and dmenu are auto-detected, and can be selected at runtime with
      `-p`/`-d` (including the path to a backend executable, e.g.
      `tessen -p /path/to/passage`).

      The programs wrapped into tessen's PATH can be chosen at packaging time
      with `tessen.override { passBackend = pkgs.passage; dmenuBackend =
      pkgs.fuzzel; }` (or set either to `null` to wrap nothing and rely on the
      user's PATH).
    '';
    license = lib.licenses.gpl2Plus;
    platforms = lib.platforms.linux;
    maintainers = with lib.maintainers; [ monaaraj ];
    mainProgram = "tessen";
  };
})
