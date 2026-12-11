regular@{
  lib,
  boehmgc,
  fetchFromGitHub,
  pkgs,
}:

{
  scopeFunction = scope: {
    boehmgc = regular.boehmgc.override {
      enableLargeConfig = true;

      # Increase the initial mark stack size to avoid stack overflows, since these inhibit parallel
      # marking (see `GC_mark_some()` in `mark.c`).
      #
      # Run Nix with `GC_PRINT_STATS=1` set to see if the mark stack is too small.
      # Look for messages such as `Mark stack overflow`, `No room to copy back mark stack`, and
      # `Grew mark stack to ... frames`.
      initialMarkStackSize = 1048576;
    };

<<<<<<< HEAD
<<<<<<< HEAD
    # https://github.com/NixOS/nix/issues/16180
    boost = pkgs.boost189;
=======
<<<<<<< HEAD
    # https://github.com/NixOS/nix/issues/16180
    boost = pkgs.boost189;
=======
    # Use newer boost for bugfixes.
    boost = pkgs.boost193;
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
    # Use newer boost for bugfixes.
    boost = pkgs.boost193;
=======
    # https://github.com/NixOS/nix/issues/16180
    boost = pkgs.boost189;
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
  };
}
