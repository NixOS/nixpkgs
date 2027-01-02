{
  lib,
  stdenvNoCC,
  fetchFromGitHub,
}:

stdenvNoCC.mkDerivation {
  pname = "ralsei-cursor";
  version = "0-unstable-2026-10-02";

  strictDeps = true;
  __structuredAttrs = true;

  src = fetchFromGitHub {
    owner = "rmarkus231";
    repo = "ralseiCursor";
    rev = "76e7cf7176a28bb02aa2fc71b98c34d37479f539";
    hash = "sha256-1dk1ALIbuCXRfNOU2ShXEj5lTwgVTTa6uXjczBBXl88=";
  };

  installPhase = ''
    runHook preInstall

    install -D index.theme $out/share/icons/ralseiCursor/index.theme
    cp -r cursors $out/share/icons/ralseiCursor/

    # Provide CSS / freedesktop cursor names missing from the upstream theme
    cd $out/share/icons/ralseiCursor/cursors
    alias_cursor() {
      local target=$1
      shift
      for name in "$@"; do
        [ -e "$name" ] || ln -s "$target" "$name"
      done
    }
    alias_cursor left_ptr arrow top_left_arrow default context-menu copy alias cell dnd-ask dnd-copy dnd-link dnd-move dnd-none
    alias_cursor pointer hand1 hand2 pointing_hand
    alias_cursor xterm text ibeam vertical-text
    alias_cursor fleur move all-scroll grab grabbing openhand closedhand
    alias_cursor help question_arrow whats_this
    alias_cursor not-allowed no-drop forbidden crossed_circle circle
    alias_cursor wait watch progress half-busy left_ptr_watch
    alias_cursor crosshair cross tcross
    alias_cursor size_hor ew-resize col-resize sb_h_double_arrow h_double_arrow e-resize w-resize left_side right_side split_h
    alias_cursor size_ver ns-resize row-resize sb_v_double_arrow v_double_arrow n-resize s-resize top_side bottom_side split_v
    alias_cursor size_fdiag nwse-resize nw-resize se-resize top_left_corner bottom_right_corner
    alias_cursor size_bdiag nesw-resize ne-resize sw-resize top_right_corner bottom_left_corner
    alias_cursor left_ptr zoom-in zoom-out

    runHook postInstall
  '';

  meta = {
    description = "Ralsei X11 cursor theme";
    homepage = "https://github.com/rmarkus231/ralseiCursor";
    license = lib.licenses.asl20;
    maintainers = with lib.maintainers; [ lzcunt ];
    platforms = lib.platforms.linux;
  };
}
