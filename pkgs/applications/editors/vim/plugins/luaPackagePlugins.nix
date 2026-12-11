{
  lib,
  buildNeovimPlugin,
  neovim-unwrapped,
}:
final: prev:
let
  luaPackages = neovim-unwrapped.lua.pkgs;

  luarocksPackageNames = [
    # # keep-sorted start case=no
    "canola-nvim"
<<<<<<< HEAD
<<<<<<< HEAD
=======
<<<<<<< HEAD
=======
    "coop-nvim"
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
    "coop-nvim"
=======
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
    "fidget-nvim"
    "fzf-lua"
    "gitsigns-nvim"
    "grug-far-nvim"
    "haskell-tools-nvim"
    "image-nvim"
    "kulala-nvim"
    "lsp-progress-nvim"
    "lualine-nvim"
    "luasnip"
    "lush-nvim"
    "lz-n"
    "lze"
    "lzextras"
    "lzn-auto-require"
    "mega-cmdparse"
    "mega-logging"
    "middleclass"
    "mini-test"
    "neorg"
    "neorg-interim-ls"
    "neotest"
    "neotest-nix"
    "nui-nvim"
    "nvim-cmp"
    "nvim-nio"
    "nvim-web-devicons"
    "oil-nvim"
    "orgmode"
    "papis-nvim"
    "plenary-nvim"
    "rest-nvim"
    "rocks-config-nvim"
    "rocks-dev-nvim"
    "rocks-git-nvim"
    "rocks-lazy-nvim"
    "rocks-nvim"
    "rtp-nvim"
    "rustaceanvim"
    "telescope-manix"
    "telescope-nvim"
    # keep-sorted end
  ];
in
lib.genAttrs luarocksPackageNames (
  name:
  buildNeovimPlugin {
    luaAttr = luaPackages.${name};
  }
)
