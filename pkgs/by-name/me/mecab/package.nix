{
  lib,
  stdenv,
  libiconv,
  callPackage,
  fetchFromGitHub,
}:

let
  mecab-base = import ./base.nix { inherit fetchFromGitHub libiconv; };
  mecab-ipadic = callPackage ./ipadic.nix { };
in
stdenv.mkDerivation (
  finalAttrs:
  (
    (mecab-base finalAttrs)
    // {
      pname = "mecab";

      postInstall = ''
        mkdir -p $out/lib/mecab/dic
        ln -s ${mecab-ipadic} $out/lib/mecab/dic/ipadic
      '';

      meta = {
        description = "Japanese morphological analysis system";
        homepage = "http://taku910.github.io/mecab";
        license = lib.licenses.bsd3;
        platforms = lib.platforms.unix;
        mainProgram = "mecab";
<<<<<<< HEAD
<<<<<<< HEAD
        maintainers = with lib.maintainers; [ auntie ];
=======
<<<<<<< HEAD
        maintainers = with lib.maintainers; [ auntie ];
=======
        maintainers = [ ];
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
        maintainers = [ ];
=======
        maintainers = with lib.maintainers; [ auntie ];
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
      };
    }
  )
)
