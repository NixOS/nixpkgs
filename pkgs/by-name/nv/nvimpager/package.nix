{
  fetchFromGitHub,
  lib,
  stdenv,
  bash,
  ncurses,
  neovim-unwrapped,
  procps,
  scdoc,
  util-linux,
  writableTmpDirAsHomeHook,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "nvimpager";
  version = "0.14.0";

  src = fetchFromGitHub {
    owner = "lucc";
    repo = "nvimpager";
    rev = "v${finalAttrs.version}";
    sha256 = "sha256-hwUI0DlkXveE+m4BkO8xEF/IARqSVk2E6tw07+UtnbA=";
  };

  buildInputs = [
    bash
  ];
  nativeBuildInputs = [ scdoc ];

  strictDeps = true;

  makeFlags = [ "PREFIX=$(out)" ];
  buildFlags = [
    "nvimpager.configured"
    "nvimpager.1"
  ];
  preBuild = ''
    patchShebangs nvimpager
    substituteInPlace nvimpager --replace-fail ':-nvim' ':-${lib.getExe neovim-unwrapped}'
  '';

  doCheck = true;
  nativeCheckInputs = [
    # we want to use the same version of lua as neovim because we will load
    # part of the lua code of nvimpager during the tests
    neovim-unwrapped.lua.pkgs.busted
    ncurses # for tput
    neovim-unwrapped
    procps # for nvim_get_proc() which uses ps(1)
    util-linux
    # Newer neovim versions seem to create the log file unconditionally so the
    # test fail if it can not be written.
    writableTmpDirAsHomeHook
  ];
  # filter out one test that fails in the sandbox of nix or with neovim v0.10
  # or on macOS
<<<<<<< HEAD
<<<<<<< HEAD
=======
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
<<<<<<< HEAD
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
  preCheck = ''
    checkFlagsArray+=('BUSTED=busted --output TAP --exclude-tags=${
      "nix,v10" + lib.optionalString stdenv.hostPlatform.isDarwin ",mac"
    }')
<<<<<<< HEAD
=======
=======
=======
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
  # Also, "parent detection detects git correctly" fails since neovim 0.13.0
  preCheck = ''
    checkFlagsArray+=('BUSTED=busted --output TAP --exclude-tags=${
      "nix,v10" + lib.optionalString stdenv.hostPlatform.isDarwin ",mac"
    } --filter-out=parent%sdetection%sdetects')
<<<<<<< HEAD
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
=======
  preCheck = ''
    checkFlagsArray+=('BUSTED=busted --output TAP --exclude-tags=${
      "nix,v10" + lib.optionalString stdenv.hostPlatform.isDarwin ",mac"
    }')
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
  '';

  postFixup = ''
    patchShebangs --update --host $out/bin/nvimpager
  '';

  meta = {
    description = "Use neovim as pager";
    longDescription = ''
      Use neovim as a pager to view manpages, diffs, etc with nvim's syntax
      highlighting.  Includes a cat mode to print highlighted files to stdout
      and a ansi esc mode to highlight ansi escape sequences in neovim.
    '';
    homepage = "https://github.com/lucc/nvimpager";
    license = lib.licenses.bsd2;
    platforms = lib.platforms.unix;
    maintainers = [ lib.maintainers.lucc ];
    mainProgram = "nvimpager";
  };
})
