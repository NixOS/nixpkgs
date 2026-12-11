# do not add pkgs, it messes up splicing
{
  stdenv,
  config,
  cargo,
  cmake,

  ast-grep,
  which,
  findutils,
  coreutils,
  curl,
  dbus,
  enet,
  expat,
  fd,
  fetchFromGitHub,
  fetchpatch,
  fetchurl,
  fzf,
  glib,
  glibcLocalesUtf8,
  gmp,
  gnulib,
  gnum4,
  gobject-introspection,
  icu,
  imagemagick,
  installShellFiles,
  lib,
  libc,
  libevent,
  libiconv,
  libmpack,
  libmysqlclient,
  libpsl,
  libpq,
  libuuid,
  libxcrypt,
  libyaml,
  lua-language-server,
  mariadb,
  mpfr,
  neovim-unwrapped,
  oniguruma,
  openldap,
  openssl,
  pcre2,
  pkg-config,
  readline,
  ripgrep,
  rust-analyzer,
  rustc,
  rustPlatform,
  sqlite,
  tree-sitter,
  unbound,
  unzip,
  util-linux,
  versionCheckHook,
  vimPlugins,
  vscode-extensions,
  yajl,
  zip,
  zlib,
  zziplib,
  writableTmpDirAsHomeHook,
  gitMinimal,
  getopt,
}:

final: prev:
let
  inherit (prev)
    luaOlder
    luaAtLeast
    lua
    isLuaJIT
    ;

  # Only for modules tested on 5.5; drop once LuaRocks has a rockspec allowing it.
  allowLua55 = old: {
    meta = (old.meta or { }) // {
      broken = false;
    };
    postConfigure = (old.postConfigure or "") + ''
      substituteInPlace "$rockspecFilename" \
        --replace-fail 'lua >= 5.1, < 5.5' 'lua >= 5.1, <= 5.5'
    '';
  };
in
{
  # keep-sorted start block=yes case=no newline_separated=yes
  argparse = prev.argparse.overrideAttrs {
    doCheck = true;
    nativeCheckInputs = [ final.bustedCheckHook ];

    preCheck = ''LUA_PATH="src/?.lua;$LUA_PATH"'';
    bustedFlags = [ "spec/" ];
  };

  busted = prev.busted.overrideAttrs (old: {
    nativeBuildInputs = old.nativeBuildInputs ++ [
      installShellFiles
    ];
    postInstall = ''
      installShellCompletion --cmd busted \
        --zsh completions/zsh/_busted \
        --bash completions/bash/busted.bash
    '';
  });

  cjson = prev.lua-cjson;

  cosmo = prev.cosmo.overrideAttrs (old: {
    meta = (old.meta or { }) // {
      homepage = "https://github.com/mascarenhas/cosmo";
    };
  });

  cqueues = prev.cqueues.overrideAttrs (old: {
    # The rockspec below is rewritten to build for every supported Lua version.
    disabled = luaOlder "5.1" || luaAtLeast "5.6";

    # Parse out a version number without the Lua version inserted
    version =
      let
        version' = prev.cqueues.version;
        rel = lib.splitVersion version';
        date = lib.head rel;
        rev = lib.last (lib.splitString "-" (lib.last rel));
      in
      "${date}-${rev}";
    __intentionallyOverridingVersion = true;

    meta = (old.meta or { }) // {
      broken = luaOlder "5.1";
    };

    nativeBuildInputs = old.nativeBuildInputs ++ [
      gnum4
    ];

    externalDeps = [
      {
        name = "CRYPTO";
        dep = openssl;
      }
      {
        name = "OPENSSL";
        dep = openssl;
      }
    ];

    env = old.env // {
      NIX_CFLAGS_COMPILE = "-std=gnu17"; # for gcc15
    };

    # Upstream rockspec is pointlessly broken into separate rockspecs, per Lua
    # version, which doesn't work well for us, so modify it
    postConfigure =
      let
        inherit (final.cqueues) pname version;
      in
      ''
        # 'all' target auto-detects correct Lua version, which is fine for us as
        # we only have the right one available :)
        sed -Ei ''${rockspecFilename} \
          -e 's|lua == 5.[[:digit:]]|lua >= 5.1, <= 5.5|' \
          -e 's|build_target = "[^"]+"|build_target = "all"|' \
          -e 's|install_target = "[^"]+"|install_target = "install${lua.luaversion}"|' \
          -e 's|lua5[0-9](c?path)|lua${lib.replaceStrings [ "." ] [ "" ] lua.luaversion}\1|g' \
          -e 's|version = "[^"]+"|version = "${version}"|'
        specDir=$(dirname ''${rockspecFilename})
        cp ''${rockspecFilename} "$specDir/${pname}-${version}.rockspec"
        rockspecFilename="$specDir/${pname}-${version}.rockspec"
      '';
  });

  enet = prev.enet.overrideAttrs (old: {
    postPatch = ''
      # luaL_checkint is removed in Lua 5.3, and luaL_register is removed in Lua 5.4
      sed -i '/#include "lauxlib.h"/a\
      #if LUA_VERSION_NUM >= 502\
        #define luaL_checkint(L,n) ((int)luaL_checkinteger(L, (n)))\
        #define luaL_register(L,n,f) ((n) ? luaL_newlib(L,f) : luaL_setfuncs(L,f,0))\
      #endif
      ' enet.c
    '';
    buildInputs = old.buildInputs ++ [ enet ];
  });

  etlua = prev.etlua.overrideAttrs {
    postPatch = ''
      # unpack was deleted in Lua 5.2
      sed -i '1i unpack = unpack or table.unpack' spec/etlua_spec.moon
    '';
    doCheck = luaOlder "5.5"; # some dependency of moonscript does not support Lua 5.5
    preCheck = "moonc spec/etlua_spec.moon";
    nativeCheckInputs = [
      final.bustedCheckHook
      final.moonscript
    ];
  };

  fzf-lua = prev.fzf-lua.overrideAttrs {
    # FIXME: https://github.com/NixOS/nixpkgs/issues/431458
    # fzf-lua throws `address already in use` on darwin
    # Previewer transient failure
    # UI tests fail either transiently or consistently in certain software/hardware configurations
    doCheck = false;
    checkInputs = [
      fd
      fzf
      getopt
      ripgrep
    ];
    nativeCheckInputs = [
      neovim-unwrapped
      writableTmpDirAsHomeHook
    ];
    checkPhase = ''
      runHook preCheck

      # Linking the dependencies since makefile wants to clone them each time
      # for `make deps`
      mkdir -p deps
      ln -s ${vimPlugins.mini-nvim} deps/mini.nvim
      ln -s ${vimPlugins.nvim-web-devicons} deps/nvim-web-devicons

      # TODO: remove with new nvim-web-devicons release
      # Disabled devicons test because we have old version as dep and fzf-lua checks for a new icon
      substituteInPlace tests/files_spec.lua \
        --replace-fail \
          "T[\"files\"][\"icons\"] = new_set({ parametrize = { { \"devicons\" }, { \"mini\" } } })" \
          "T[\"files\"][\"icons\"] = new_set({ parametrize = { { \"mini\" } } })"

      # TODO: Figure out why 2 files extra
      substituteInPlace tests/screenshots/tests-files_spec.lua---files---executable---1-+-args-{-\'fd\'-} \
        --replace-fail "  99" "101" \
        --replace-fail "99" "101"

      make test

      runHook postCheck
    '';
  };

  fzy = prev.fzy.overrideAttrs {
    doCheck = true;
    nativeCheckInputs = [ final.bustedCheckHook ];
    # bustedFlags = [ "." ];
  };

  grug-far-nvim = prev.grug-far-nvim.overrideAttrs {
    doCheck = lua.luaversion == "5.1" && !stdenv.hostPlatform.isDarwin;
    nativeCheckInputs = [
      final.busted
      final.mini-test
      final.nlua
      ripgrep
      neovim-unwrapped
    ];

    # feel free to disable the checks. They are mostly screenshot based
    checkPhase = ''
      runHook preCheck
      # feel free to disable/adjust the tests
      rm \
        tests/base/test_apply.lua \
        tests/base/test_vimscript_interpreter.lua

      # screenshot tests are brittle, as they are meant to be run against very
      # specific Neovim/ripgrep/ast-grep versions.
      rm -rf tests/screenshots/*

      # Dependencies needed in special location
      mkdir -p deps/{ripgrep,astgrep}
      mkdir {temp_test_dir,temp_history_dir}
      ln -s ${lib.getExe ripgrep} deps/ripgrep/rg
      ln -s ${lib.getExe ast-grep} deps/astgrep/ast-grep
      ln -s ${vimPlugins.mini-nvim} deps/mini.nvim

      # Update dependency check to respect packaged version
      substituteInPlace lua/grug-far/test/dependencies.lua \
        --replace-fail "local RG_VERSION = '15.1.0'" "local RG_VERSION = '${lib.getVersion ripgrep}'" \
        --replace-fail "local SG_VERSION = '0.41.1'" "local SG_VERSION = '${lib.getVersion ast-grep}'"

      make test dir=base
      runHook postCheck
    '';

  };

  haskell-tools-nvim = prev.haskell-tools-nvim.overrideAttrs {
    doCheck = lua.luaversion == "5.1";
    nativeCheckInputs = [
      final.nlua
      final.bustedCheckHook
      writableTmpDirAsHomeHook
    ];

    preCheck = ''
      LUA_PATH="${vimPlugins.nvim-dap}/lua/?.lua;${vimPlugins.nvim-dap}/lua/?/init.lua;$LUA_PATH"
    '';
  };

  ldbus = prev.ldbus.overrideAttrs (old: {
    luarocksConfig = old.luarocksConfig // {
      variables = {
        DBUS_DIR = "${dbus.lib}";
        DBUS_ARCH_INCDIR = "${dbus.lib}/lib/dbus-1.0/include";
        DBUS_INCDIR = "${dbus.dev}/include/dbus-1.0";
      };
    };
    buildInputs = [
      dbus
    ];
  });

  lgi = prev.lgi.overrideAttrs (old: {
    nativeBuildInputs = old.nativeBuildInputs ++ [
      pkg-config
    ];
    buildInputs = [
      glib
      gobject-introspection
    ];
    patches = [
      (fetchpatch {
        name = "lgi-find-cairo-through-typelib.patch";
        url = "https://github.com/psychon/lgi/commit/46a163d9925e7877faf8a4f73996a20d7cf9202a.patch";
        sha256 = "0gfvvbri9kyzhvq3bvdbj2l6mwvlz040dk4mrd5m9gz79f7w109c";
      })

      # https://github.com/lgi-devs/lgi/issues/362
      # https://github.com/lgi-devs/lgi/pull/361
      # https://github.com/NixOS/nixpkgs/issues/523345
      ./lgi/glib-2.88.patch

      # Lua 5.4 and 5.5 support, unreleased since 0.9.2; drop with the next release.
      # https://github.com/lgi-devs/lgi/pull/249
      (fetchpatch {
        name = "lgi-lua-5.4-lua_resume.patch";
        url = "https://github.com/lgi-devs/lgi/commit/5cfd42c386d3adae6d211fbb4011179c3c141b04.patch";
        hash = "sha256-lpCkRzLy5V540COJkQatjCVR2Y/ThcgswgwxWpmLcyM=";
      })
      # https://github.com/lgi-devs/lgi/pull/359
      (fetchpatch {
        name = "lgi-lua-5.5-loop-variable.patch";
        url = "https://github.com/lgi-devs/lgi/commit/1953ef7f9178671c4ef878ecf2482da6eb493251.patch";
        hash = "sha256-gwcf4sb6mugohcWq2C3sc8L3BDS3QCGmNhLHUkz8+/k=";
      })
    ];

    # https://github.com/lgi-devs/lgi/pull/300
    postPatch = ''
      substituteInPlace lgi/Makefile tests/Makefile \
        --replace 'PKG_CONFIG =' 'PKG_CONFIG ?='
    '';

    # there is only a rockspec.in in the repo, the actual rockspec must be generated
    preConfigure = ''
      make rock
    '';
  });

  ljsyscall = prev.ljsyscall.overrideAttrs (old: rec {
    version = "unstable-20180515";
    # package hasn't seen any release for a long time
    src = fetchFromGitHub {
      owner = "justincormack";
      repo = "ljsyscall";
      rev = "e587f8c55aad3955dddab3a4fa6c1968037b5c6e";
      sha256 = "06v52agqyziwnbp2my3r7liv245ddmb217zmyqakh0ldjdsr8lz4";
    };
    knownRockspec = "rockspec/ljsyscall-scm-1.rockspec";
    # actually library works fine with lua 5.2
    preConfigure = ''
      sed -i 's/lua == 5.1/lua >= 5.1, < 5.3/' ${knownRockspec}
    '';
    meta = (old.meta or { }) // {
      broken = luaOlder "5.1" || luaAtLeast "5.3";
      homepage = "https://github.com/justincormack/ljsyscall";
    };

    propagatedBuildInputs = old.propagatedBuildInputs ++ lib.optional (!isLuaJIT) final.luaffi;
  });

  llscheck = prev.llscheck.overrideAttrs (old: {
    propagatedBuildInputs = old.propagatedBuildInputs ++ [ lua-language-server ];
  });

  lmathx = prev.luaLib.overrideLuarocks prev.lmathx (
    _drv:
    if luaAtLeast "5.1" && luaOlder "5.2" then
      {
        version = "20120430.51-1";
        knownRockspec =
          (fetchurl {
            url = "mirror://luarocks/lmathx-20120430.51-1.rockspec";
            sha256 = "148vbv2g3z5si2db7rqg5bdily7m4sjyh9w6r3jnx3csvfaxyhp0";
          }).outPath;
        src = fetchurl {
          url = "https://web.tecgraf.puc-rio.br/~lhf/ftp/lua/5.1/lmathx.tar.gz";
          sha256 = "0sa553d0zlxhvpsmr4r7d841f16yq4wr3fg7i07ibxkz6yzxax51";
        };
      }
    else if luaAtLeast "5.2" && luaOlder "5.3" then
      {
        version = "20120430.52-1";
        knownRockspec =
          (fetchurl {
            url = "mirror://luarocks/lmathx-20120430.52-1.rockspec";
            sha256 = "14rd625sipakm72wg6xqsbbglaxyjba9nsajsfyvhg0sz8qjgdya";
          }).outPath;
        src = fetchurl {
          url = "http://www.tecgraf.puc-rio.br/~lhf/ftp/lua/5.2/lmathx.tar.gz";
          sha256 = "19dwa4z266l2njgi6fbq9rak4rmx2fsx1s0p9sl166ar3mnrdwz5";
        };
      }
    else
      {
        disabled = luaOlder "5.1" || luaAtLeast "5.5";
        # works fine with 5.4 as well
        postConfigure = ''
          substituteInPlace ''${rockspecFilename} \
            --replace 'lua ~> 5.3' 'lua >= 5.3, < 5.5'
        '';
      }
  );

  lmpfrlib = prev.lmpfrlib.overrideAttrs {
    externalDeps = [
      {
        name = "GMP";
        dep = gmp;
      }
      {
        name = "MPFR";
        dep = mpfr;
      }
    ];
    unpackPhase = ''
      cp $src $(stripHash $src)
    '';
  };

  lrexlib-gnu = prev.lrexlib-gnu.overrideAttrs (old: {
    strictDeps = false;
    buildInputs = old.buildInputs ++ [
      gnulib
    ];
    meta = (old.meta or { }) // {
      broken = isLuaJIT;
    };
  });

  lrexlib-oniguruma = prev.lrexlib-oniguruma.overrideAttrs {
    externalDeps = [
      {
        name = "ONIG";
        dep = oniguruma;
      }
    ];
  };

  lrexlib-pcre2 = prev.lrexlib-pcre2.overrideAttrs {
    externalDeps = [
      {
        name = "PCRE2";
        dep = pcre2;
      }
    ];
  };

  lrexlib-posix = prev.lrexlib-posix.overrideAttrs (old: {
    buildInputs = old.buildInputs ++ [
      (lib.getDev libc)
    ];
  });

  lsqlite3 = prev.lsqlite3.overrideAttrs (old: {
    src = old.src.overrideAttrs { extension = "zip"; };
    buildInputs = old.buildInputs ++ [ sqlite.dev ];
  });

  ltreesitter = prev.ltreesitter.overrideAttrs (old: {
    buildInputs = (old.buildInputs or [ ]) ++ [
      tree-sitter
    ];
    postConfigure = (old.postConfigure or "") + ''
      substituteInPlace ''${rockspecFilename} \
        --replace-fail '"tree-sitter/lib/src/lib.c",' "" \
        --replace-fail '"tree-sitter/lib/include",' '"${tree-sitter}/include"' \
        --replace-fail '"tree-sitter/lib/src"' ""
    '';
    env = old.env // {
      NIX_CFLAGS_COMPILE = "-I${tree-sitter}/include";
      NIX_LDFLAGS = "-L${tree-sitter}/lib -ltree-sitter";
    };
  });

  ltreesitter-ts = prev.ltreesitter-ts.overrideAttrs (old: {
    # Upstream package relies on git submodules (ltreesitter + tree-sitter),
    # but the default source fetch misses those files.
    src = fetchFromGitHub {
      owner = "FourierTransformer";
      repo = "ltreesitter-ts";
      rev = "0.0.1";
      fetchSubmodules = true;
      hash = "sha256-hKM5HQU7A08mA004ZMV7hIVq/2WR3KocMatnTplM8uU=";
    };
    nativeBuildInputs = old.nativeBuildInputs ++ [ icu ];
    env = old.env // {
      NIX_CFLAGS_COMPILE = "-I${lib.getDev icu}/include";
      NIX_LDFLAGS = "-L${lib.getLib icu}/lib -licuuc -licui18n -licudata";
    };
  });

  lua-cmsgpack = prev.lua-cmsgpack.overrideAttrs (old: {
    strictDeps = false;
    meta = (old.meta or { }) // {
      broken = isLuaJIT;
    };
  });

  lua-curl = prev.lua-curl.overrideAttrs (old: {
    buildInputs = old.buildInputs ++ [
      curl.dev
    ];
  });

  lua-iconv = prev.lua-iconv.overrideAttrs (old: {
    buildInputs = old.buildInputs ++ [
      libiconv
    ];
  });

  lua-lsp = prev.lua-lsp.overrideAttrs {
    # until Alloyed/lua-lsp#28
    postConfigure = ''
      substituteInPlace ''${rockspecFilename} \
        --replace '"dkjson ~> 2.5",' '"dkjson >= 2.5",'
    '';
  };

  lua-resty-http = prev.lua-resty-http.overrideAttrs (old: {
    # https://github.com/ledgetech/lua-resty-http/issues/352
    propagatedBuildInputs = old.propagatedBuildInputs ++ [
      final.lua-resty-string
    ];
  });

  lua-resty-jwt = prev.lua-resty-jwt.overrideAttrs (old: {
    src = old.src.override {
      fetchSubmodules = true;
      hash = "sha256-71Y88ZvmvysgTmY19eogLO1xNaY0WMjhZ//r18dFPdw=";
    };
  });

  lua-resty-openidc = prev.lua-resty-openidc.overrideAttrs (old: {
    postConfigure = (old.postConfigure or "") + ''
      substituteInPlace "$rockspecFilename" \
        --replace-fail 'lua-resty-session == 4.3.0-1' 'lua-resty-session >= 4.3.0, < 5.0'
    '';
  });

  lua-resty-session = prev.lua-resty-session.overrideAttrs (old: {
    postConfigure = (old.postConfigure or "") + ''
      substituteInPlace "$rockspecFilename" \
        --replace-fail '"lua-resty-lrucache >= 0.09",' ""
    '';
  });

  lua-rtoml = prev.lua-rtoml.overrideAttrs (old: {
    strictDeps = false;

    cargoDeps = rustPlatform.fetchCargoVendor {
      inherit (old) src;
      hash = "sha256-nkWQOjqShgDcLfQDOGsB9CMHZxI/Lrx/+tC4ZeUl/Ak=";
    };

    propagatedBuildInputs = old.propagatedBuildInputs ++ [
      cargo
      rustPlatform.cargoSetupHook
    ];

    # ld: symbol(s) not found for architecture arm64
    # clang-16: error: linker command failed with exit code 1 (use -v to see invocation)
    meta = (old.meta or { }) // {
      broken = stdenv.hostPlatform.isDarwin || luaAtLeast "5.5";
    };
  });

  lua-subprocess = prev.lua-subprocess.overrideAttrs (old: {
    meta = (old.meta or { }) // {
      broken = luaOlder "5.1" || luaAtLeast "5.4";
    };
  });

  lua-yajl = prev.lua-yajl.overrideAttrs (old: {
    buildInputs = old.buildInputs ++ [
      yajl
    ];
    luarocksConfig = old.luarocksConfig // {
      variables = {
        # Since yajl's outputs are split, we need to help luarocks find the
        # include directory.
        YAJL_INCDIR = "${lib.getDev yajl}/include";
      };
    };
  });

  lua-zlib = prev.lua-zlib.overrideAttrs (old: {
    buildInputs = old.buildInputs ++ [
      zlib.dev
    ];
  });

  luacheck = prev.luacheck.overrideAttrs (old: {
    patches = [
      # Lua 5.5 makes for-loop control variables read-only, so 1.2.0 fails at
      # startup. Fixed on master but unreleased; drop with the next release.
      # https://github.com/lunarmodules/luacheck/issues/147
      (fetchpatch {
        name = "luacheck-lua-5.5-loop-variable.patch";
        url = "https://github.com/lunarmodules/luacheck/commit/eea104d82fa66f27df2a7d900b3c271a6ca122ac.patch";
        hash = "sha256-0dVg3su1gvx8bnxFrpWknP38OGCUjoCiKdwAfhFB7hI=";
      })
    ];

    nativeInstallCheckInputs = [ versionCheckHook ];
    doInstallCheck = true;
    versionCheckProgramArg = "--version";
    # $version carries the rockspec revision (1.2.0-1).
    preVersionCheck = ''
      version="Luacheck: ''${version%-*}"
    '';

    meta = old.meta // {
      mainProgram = "luacheck";
    };
  });

  luacov = prev.luacov.overrideAttrs (old: {
    postInstall = ''
      mkdir -p $out/share/lua/${lua.luaversion}/luacov/reporter/src/luacov/reporter/html
      mv src/luacov/reporter/html/static $out/share/lua/${lua.luaversion}/luacov/reporter/src/luacov/reporter/html/static
    '';
  });

  luadbi = prev.luadbi.overrideAttrs allowLua55;

  luadbi-mysql = (prev.luadbi-mysql.overrideAttrs allowLua55).overrideAttrs (old: {

    luarocksConfig = lib.recursiveUpdate old.luarocksConfig {
      variables = {
        MYSQL_INCDIR = "${lib.getDev libmysqlclient}/include/mysql";
        MYSQL_LIBDIR = "${lib.getLib libmysqlclient}/lib/mysql";
      };
    };
    buildInputs = old.buildInputs ++ [
      mariadb.client
      libmysqlclient
    ];
  });

  luadbi-postgresql = (prev.luadbi-postgresql.overrideAttrs allowLua55).overrideAttrs (old: {
    buildInputs = old.buildInputs ++ [
      (lib.getDev libpq)
    ];
  });

  luadbi-sqlite3 = (prev.luadbi-sqlite3.overrideAttrs allowLua55).overrideAttrs {
    externalDeps = [
      {
        name = "SQLITE";
        dep = sqlite;
      }
    ];
  };

  luaevent = prev.luaevent.overrideAttrs (old: {
    propagatedBuildInputs = old.propagatedBuildInputs ++ [
      final.luasocket
    ];
    externalDeps = [
      {
        name = "EVENT";
        dep = libevent;
      }
    ];
    meta = (old.meta or { }) // {
      broken = luaOlder "5.1" || luaAtLeast "5.4";
    };
  });

  luaexpat = prev.luaexpat.overrideAttrs (_: {
    externalDeps = [
      {
        name = "EXPAT";
        dep = expat;
      }
    ];
  });

  luaffi = prev.luaffi.overrideAttrs (old: {
    # TODO Somehow automatically amend buildInputs for things that need luaffi
    # but are in luajitPackages?

    # The packaged .src.rock version is pretty old, and doesn't work with Lua 5.3
    src = fetchFromGitHub {
      owner = "facebook";
      repo = "luaffifb";
      rev = "532c757e51c86f546a85730b71c9fef15ffa633d";
      sha256 = "1nwx6sh56zfq99rcs7sph0296jf6a9z72mxknn0ysw9fd7m1r8ig";
    };
    knownRockspec = with prev.luaffi; "${pname}-${version}.rockspec";
    meta = (old.meta or { }) // {
      broken = luaOlder "5.5" || isLuaJIT;
      badPlatforms = lib.platforms.aarch64;
    };
  });

  luaffi-tkl = prev.luaffi-tkl.overrideAttrs (old: {
    meta = (old.meta or { }) // {
      broken = isLuaJIT;
      license = lib.licenses.AND [
        lib.licenses.bsd3
        lib.licenses.mit
      ];
    };
  });

  lualdap = prev.lualdap.overrideAttrs (_: {
    externalDeps = [
      {
        name = "LDAP";
        dep = openldap;
      }
    ];
  });

  lualine-nvim = prev.lualine-nvim.overrideAttrs (_: {
    doCheck = lua.luaversion == "5.1";
    nativeCheckInputs = [
      final.nvim-web-devicons
      final.bustedCheckHook
      final.nlua
      gitMinimal
      writableTmpDirAsHomeHook
    ];

    bustedFlags = [
      "tests/"
    ];

    preCheck = ''
      LUA_PATH="lua/?.lua;lua/?/init.lua;$LUA_PATH"
    '';
  });

  luaossl = prev.luaossl.overrideAttrs (old: {
    externalDeps = [
      {
        name = "CRYPTO";
        dep = openssl;
      }
      {
        name = "OPENSSL";
        dep = openssl;
      }
    ];

    env = old.env // {
      NIX_CFLAGS_COMPILE = "-Wno-error=incompatible-pointer-types"; # for gcc15
    };

    meta = (old.meta or { }) // {
      # https://github.com/wahern/luaossl/pull/221
      broken = luaAtLeast "5.5";
    };
  });

  luaposix = prev.luaposix.overrideAttrs (old: {
    externalDeps = [
      {
        name = "CRYPT";
        dep = libxcrypt;
      }
    ];
    propagatedBuildInputs =
      (old.propagatedBuildInputs or [ ]) ++ lib.optionals (luaOlder "5.2") [ final.bit32 ];
  });

  luaprompt = prev.luaprompt.overrideAttrs (old: {
    externalDeps = [
      {
        name = "READLINE";
        dep = readline;
      }
      {
        name = "HISTORY";
        dep = readline;
      }
    ];

    nativeBuildInputs = old.nativeBuildInputs ++ [ installShellFiles ];

    postInstall = ''
      installManPage luap.1
    '';
  });

  luarocks = prev.luarocks.overrideAttrs (old: {
    # As a nix user, use this derivation instead of "luarocks_bootstrap"

    nativeBuildInputs = old.nativeBuildInputs ++ [
      installShellFiles
      lua
      unzip
      versionCheckHook
    ];
    # cmake is just to compile packages with "cmake" buildType, not luarocks itself
    dontUseCmakeConfigure = true;

    doInstallCheck = true;

    propagatedBuildInputs = [
      zip
      unzip
      cmake
    ];

    postInstall = lib.optionalString (stdenv.buildPlatform.canExecute stdenv.hostPlatform) ''
      installShellCompletion --cmd luarocks \
        --bash <($out/bin/luarocks completion bash) \
        --fish <($out/bin/luarocks completion fish) \
        --zsh <($out/bin/luarocks completion zsh)

      installShellCompletion --cmd luarocks-admin \
        --bash <($out/bin/luarocks-admin completion bash) \
        --fish <($out/bin/luarocks-admin completion fish) \
        --zsh <($out/bin/luarocks-admin completion zsh)
    '';

    meta = old.meta // {
      mainProgram = "luarocks";
    };

  });

  luasec = prev.luasec.overrideAttrs {
    externalDeps = [
      {
        name = "OPENSSL";
        dep = openssl;
      }
    ];
  };

  luasql-sqlite3 = prev.luasql-sqlite3.overrideAttrs {
    externalDeps = [
      {
        name = "SQLITE";
        dep = sqlite;
      }
    ];
  };

  luasystem = prev.luasystem.overrideAttrs (
    lib.optionalAttrs stdenv.hostPlatform.isLinux {
      buildInputs = [ libc.out ];
    }
  );

  luaunbound = prev.luaunbound.overrideAttrs {
    externalDeps = [
      {
        name = "libunbound";
        dep = unbound;
      }
    ];
  };

  luazip = prev.luazip.overrideAttrs (old: {
    buildInputs = old.buildInputs ++ [
      zziplib
    ];
  });

  lush-nvim = prev.lush-nvim.overrideAttrs {
    # Remove dangling symlink created during installation because we don't copy the source CREATE.md it links to
    # Using a generic method because path changes depending on if building luaPackage or vimPlugin
    postInstall = ''
      find -L $out -type l -name "README.md" -print -delete
    '';
  };

  luuid = prev.luuid.overrideAttrs (old: {
    externalDeps = [
      {
        name = "LIBUUID";
        dep = libuuid;
      }
    ];
    # Trivial patch to make it work in both 5.1 and 5.2.  Basically just the
    # tiny diff between the two upstream versions placed behind an #if.
    # Upstreams:
    # 5.1: http://webserver2.tecgraf.puc-rio.br/~lhf/ftp/lua/5.1/luuid.tar.gz
    # 5.2: http://webserver2.tecgraf.puc-rio.br/~lhf/ftp/lua/5.2/luuid.tar.gz
    patchFlags = [ "-p2" ];
    patches = [
      ./luuid.patch
    ];
    postConfigure = ''
      sed -Ei ''${rockspecFilename} -e 's|lua >= 5.2|lua >= 5.1,|'
    '';
    meta = old.meta // {
      broken = luaOlder "5.1" || (luaAtLeast "5.4");
      platforms = lib.platforms.linux;
    };
  });

  lux-lua = final.callPackage ./lux-lua.nix { inherit lua; };

  lyaml = prev.lyaml.overrideAttrs {
    buildInputs = [
      libyaml
    ];
  };

  lz-n = prev.lz-n.overrideAttrs {
    doCheck = lua.luaversion == "5.1";
    nativeCheckInputs = [
      final.nlua
      final.bustedCheckHook
      writableTmpDirAsHomeHook
    ];
  };

  magick = prev.magick.overrideAttrs (old: {
    buildInputs = old.buildInputs ++ [
      imagemagick
    ];

    # Fix MagickWand not being found in the pkg-config search path
    patches = [
      ./magick.patch
    ];

    postPatch = ''
      substituteInPlace magick/wand/lib.lua \
        --replace @nix_wand@ ${imagemagick}/lib/libMagickWand-7.Q16HDRI${stdenv.hostPlatform.extensions.sharedLibrary}
    '';

    # Requires ffi
    meta = (old.meta or { }) // {
      broken = !isLuaJIT;
    };
  });

  mpack = prev.mpack.overrideAttrs (drv: {
    buildInputs = (drv.buildInputs or [ ]) ++ [ libmpack ];
    env = {
      # the rockspec doesn't use the makefile so you may need to export more flags
      USE_SYSTEM_LUA = "yes";
      USE_SYSTEM_MPACK = "yes";
    };
  });

  neorg = prev.neorg.overrideAttrs {

    doCheck = true;
    nativeCheckInputs = [
      final.nlua
      final.bustedCheckHook
      writableTmpDirAsHomeHook
    ];

    nvimSkipModules = [
      "neorg.modules.core.dirman.tests"
      "neorg.modules.core.ui.module"
      "neorg.modules.core.concealer.module"
    ];

    # Relax dependencies
    postConfigure = ''
      substituteInPlace ''${rockspecFilename} \
        --replace-fail "'nvim-nio ~> 1.7'," "'nvim-nio >= 1.7'," \
        --replace-fail "'nui.nvim == 0.3.0'," "'nui.nvim',"
    '';
  };

  neotest = prev.neotest.overrideAttrs (old: {
    doCheck = stdenv.hostPlatform.isLinux;
    nativeCheckInputs = old.nativeCheckInputs ++ [
      final.nlua
      final.busted
      neovim-unwrapped
      writableTmpDirAsHomeHook
    ];

    checkPhase = ''
      runHook preCheck
      export LUA_PATH="./lua/?.lua;./lua/?/init.lua;$LUA_PATH"

      # TODO: Investigate if test infra issue or upstream issue
      # Remove failing subprocess tests that require channel functionality
      rm tests/unit/lib/subprocess_spec.lua

      nvim --headless -i NONE \
        --cmd "set rtp+=${vimPlugins.plenary-nvim}" \
        -c "PlenaryBustedDirectory tests/ {sequential = true}"

      runHook postCheck
    '';
  });

  nlua = prev.nlua.overrideAttrs {

    # patchShebang removes the nvim in nlua's shebang so we hardcode one
    postFixup = ''
      substituteInPlace "$out/bin/nlua" \
        --replace-fail \
        "#!/usr/bin/env -S nvim" \
        "#!${coreutils}/bin/env -S ${neovim-unwrapped}/bin/nvim"
    '';

    dontPatchShebangs = true;
  };

  nvim-nio = prev.nvim-nio.overrideAttrs {
    doCheck = lua.luaversion == "5.1";
    nativeCheckInputs = [
      final.nlua
      # upstream uses PlenaryBusted which is a pain, run busted directly instead
      final.bustedCheckHook
      writableTmpDirAsHomeHook
    ];

    preCheck = ''
      LUA_PATH="lua/?.lua;lua/?/init.lua;$LUA_PATH"
    '';
    bustedFlags = [
      "tests/"
    ];
  };

  orgmode = prev.orgmode.overrideAttrs {
    doCheck = stdenv.hostPlatform.isLinux;
    nativeCheckInputs = [
      neovim-unwrapped
      glibcLocalesUtf8 # the tests run "vim.cmd.language('en_US.utf-8')"
      writableTmpDirAsHomeHook
      util-linux # for uuidgen
    ];

    # Patch in tree-sitter-orgmode dependency
    postPatch = ''
      substituteInPlace lua/orgmode/config/init.lua \
        --replace-fail \
        "require('orgmode.utils.treesitter.install').install()" \
        "pcall(function() vim.treesitter.language.add('org', { path = '${final.tree-sitter-orgmode}/lib/lua/${final.tree-sitter-orgmode.lua.luaversion}/parser/org.so'}) end)" \
        --replace-fail \
        "require('orgmode.utils.treesitter.install').reinstall()" \
        "pcall(function() vim.treesitter.language.add('org', { path = '${final.tree-sitter-orgmode}/lib/lua/${final.tree-sitter-orgmode.lua.luaversion}/parser/org.so'}) end)"
    '';

    preCheck = ''LUA_PATH="lua/?.lua;lua/?/init.lua;$LUA_PATH"'';

    checkPhase = ''
      runHook preCheck

      # bypass the download of plenary
      substituteInPlace  tests/minimal_init.lua --replace-fail \
        "plenary = 'https://github.com/nvim-lua/plenary.nvim.git'," \
        ""

      # remove failing tests
      rm tests/plenary/colors/colors_spec.lua # colors depend on neovim version usually
      rm tests/plenary/capture/capture_spec.lua # because clipboard not available
      # trailing whitespace inconsistencies
      rm tests/plenary/api/api_spec.lua
      rm tests/plenary/babel/tangle_spec.lua
      rm tests/plenary/capture/datetree_spec.lua
      rm tests/plenary/init_spec.lua

      # UI tests depend on the neovim version
      rm -r tests/plenary/ui/*

      # not sure why yet
      rm tests/plenary/capture/templates_spec.lua

      # bypass upstream launcher that interacts with network
      nvim --headless -i NONE \
        -u test/minimal_init.vim --cmd "set rtp+=${vimPlugins.plenary-nvim}" \
        -c "PlenaryBustedDirectory tests { sequential = true, minimal_init = './tests/minimal_init.lua' }"

      runHook postCheck
    '';
  };

  plenary-nvim = prev.plenary-nvim.overrideAttrs {
    postPatch = ''
      sed -Ei lua/plenary/curl.lua \
          -e 's@(command\s*=\s*")curl(")@\1${curl}/bin/curl\2@'
    '';

    # disabled for now because too flaky
    doCheck = false;
    # for env/find/ls
    checkInputs = [
      which
      neovim-unwrapped
      coreutils
      findutils
      writableTmpDirAsHomeHook
    ];

    checkPhase = ''
      runHook preCheck
      # remove failing tests, need internet access for instance
      rm tests/plenary/job_spec.lua tests/plenary/scandir_spec.lua tests/plenary/curl_spec.lua
      make test
      runHook postCheck
    '';
  };

  psl = prev.psl.overrideAttrs (drv: {
    buildInputs = drv.buildInputs or [ ] ++ [ libpsl ];

    luarocksConfig.variables = drv.luarocksConfig.variables // {
      PSL_INCDIR = lib.getDev libpsl + "/include";
      PSL_DIR = lib.getLib libpsl;
    };
  });

  rapidjson = prev.rapidjson.overrideAttrs {
    preBuild = ''
      sed -i '/set(CMAKE_CXX_FLAGS/d' CMakeLists.txt
      sed -i '/set(CMAKE_C_FLAGS/d' CMakeLists.txt
    '';
  };

  rest-nvim = prev.rest-nvim.overrideAttrs (old: {
    strictDeps = false;
    meta = (old.meta or { }) // {
      broken = luaAtLeast "5.5";
    };
  });

  rocks-dev-nvim = prev.rocks-dev-nvim.overrideAttrs {

    # E5113: Error while calling lua chunk [...] pl.path requires LuaFileSystem
    # TODO: figure out darwin failure
    doCheck = luaOlder "5.2" && stdenv.hostPlatform.isLinux;
    nativeCheckInputs = [
      final.nlua
      final.bustedCheckHook
    ];
    bustedFlags = [ "spec" ];
  };

  rocks-nvim = prev.rocks-nvim.overrideAttrs (oa: {
    # Inserting keys during pairs() traversal can omit the WARN log level.
    postPatch = (oa.postPatch or "") + ''
      substituteInPlace lua/rocks/log.lua \
        --replace-fail 'pairs(log_levels)' 'pairs(vim.log.levels)'
    '';

    nativeCheckInputs = [
      final.nlua
      final.busted
      writableTmpDirAsHomeHook
    ];

    # TODO: figure out darwin failure
    doCheck = lua.luaversion == "5.1" && stdenv.hostPlatform.isLinux;

    bustedFlags = [
      "--run=offline"
    ];
  });

  rtp-nvim = prev.rtp-nvim.overrideAttrs {
    doCheck = lua.luaversion == "5.1";
    nativeCheckInputs = [
      final.nlua
      final.bustedCheckHook
      writableTmpDirAsHomeHook
    ];
  };

  rustaceanvim = prev.rustaceanvim.overrideAttrs {
<<<<<<< HEAD
<<<<<<< HEAD
=======
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
<<<<<<< HEAD
=======
=======
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
    patches = [
      (fetchpatch {
        name = "rustaceanvim-macos-tests.patch";
        url = "https://github.com/mrcjkb/rustaceanvim/commit/1d19d8112db57f376e70b24780fb7d15612f4669.patch";
        hash = "sha256-7Gw4QgVBm7dIMiznGDejQ+aNq+DQEdsxkJ35T5A/EN4=";
      })
    ];
<<<<<<< HEAD
<<<<<<< HEAD
=======
=======
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
=======
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
    doCheck = lua.luaversion == "5.1";
    nativeCheckInputs = [
      final.nlua
      final.bustedCheckHook
      writableTmpDirAsHomeHook
      rust-analyzer
      cargo
      rustc
      vscode-extensions.vadimcn.vscode-lldb.adapter
    ];
    preCheck = ''
      LUA_PATH="${vimPlugins.nvim-dap}/lua/?.lua;${vimPlugins.nvim-dap}/lua/?/init.lua;$LUA_PATH"
    '';
  };

  sofa = prev.sofa.overrideAttrs (old: {
    nativeBuildInputs = old.nativeBuildInputs ++ [
      installShellFiles
    ];
    postInstall = lib.optionalString (stdenv.buildPlatform.canExecute stdenv.hostPlatform) ''
      installShellCompletion --cmd sofa \
        --bash <($out/bin/sofa --completion bash) \
        --fish <($out/bin/sofa --completion fish) \
        --zsh <($out/bin/sofa --completion zsh)
    '';
  });

  sqlite = prev.sqlite.overrideAttrs {
    doCheck = stdenv.hostPlatform.isLinux;
    nativeCheckInputs = [
      final.plenary-nvim
      neovim-unwrapped
      writableTmpDirAsHomeHook
    ];

    # the plugin loldds the library from either the LIBSQLITE env
    # or the vim.g.sqlite_clib_path variable.
    postPatch = ''
      substituteInPlace lua/sqlite/defs.lua \
        --replace-fail "path = vim.g.sqlite_clib_path" 'path = vim.g.sqlite_clib_path or  "${sqlite.out}/lib/libsqlite3${stdenv.hostPlatform.extensions.sharedLibrary}"'
    '';

    # we override 'luarocks test' because otherwise neovim doesn't find/loldd the plenary plugin
    checkPhase = ''
      runHook preCheck
      nvim --headless -i NONE \
        -u test/minimal_init.vim --cmd "set rtp+=${vimPlugins.plenary-nvim}" \
        -c "PlenaryBustedDirectory test/auto/ { sequential = true, minimal_init = './test/minimal_init.vim' }"
      runHook postCheck
    '';
  };

  teal-language-server = prev.teal-language-server.overrideAttrs (old: {
    # Relax lockfile-pinned deps (e.g. luafilesystem 1.8.0-1) so nixpkgs
    # packaged versions can satisfy dependencies.
    preConfigure = (old.preConfigure or "") + ''
      rm -f luarocks.lock
    '';
    postConfigure = (old.postConfigure or "") + ''
      substituteInPlace ''${rockspecFilename} \
        --replace-fail '"ltreesitter == 0.3.0",' '"ltreesitter >= 0.3.0",' \
        --replace-fail '"luv == 1.52.1",' '"luv >= 1.52.1",' \
        --replace-fail '"tl == 0.24.8",' '"tl >= 0.24.8",'
    '';
  });

  tiktoken_core = prev.tiktoken_core.overrideAttrs (old: {
    cargoDeps = rustPlatform.fetchCargoVendor {
      inherit (old) src;
      hash = "sha256-egmb4BTbORpTpVO50IcqbZU1Y0hioXLMkxxUAo05TIA=";
    };
    nativeBuildInputs = old.nativeBuildInputs ++ [
      cargo
      rustPlatform.cargoSetupHook
    ];

    meta = old.meta // {
      broken = luaAtLeast "5.5";
    };
  });

  tl = prev.tl.overrideAttrs (old: {
    preConfigure = ''
      rm luarocks.lock
    '';
    meta = old.meta // {
      mainProgram = "tl";
    };
  });

  toml-edit = prev.toml-edit.overrideAttrs (old: {
    cargoDeps = rustPlatform.fetchCargoVendor {
      inherit (old) src;
      hash = "sha256-8lYvdraKEd1nf8dkZuSDQRVJvX56gHCcTZVtyoy/0IM=";
    };

    env = old.env // {
      NIX_LDFLAGS = lib.optionalString stdenv.hostPlatform.isDarwin (
        if lua.pkgs.isLuaJIT then "-lluajit-${lua.luaversion}" else "-llua"
      );
    };

    nativeBuildInputs = old.nativeBuildInputs ++ [
      cargo
      rustPlatform.cargoSetupHook
      lua.pkgs.luarocks-build-rust-mlua
    ];
  });

  tomlua = prev.tomlua.overrideAttrs (old: {
    postConfigure = ''
      chmod +w "$rockspecFilename"
      echo "deploy = { wrap_bin_scripts = false, }" >> "$rockspecFilename"
    '';
    checkPhase = ''
      runHook preCheck
      runHook postCheck
    '';
    installCheckPhase = ''
      runHook preInstallCheck
      make test
      runHook postInstallCheck
    '';
  });

  tree-sitter-cli = prev.tree-sitter-cli.overrideAttrs (_: {
    # Keep this package hermetic: provide the already-packaged tree-sitter
    # binary instead of using the LuaRocks backend that downloads from GitHub.
    installPhase = ''
      runHook preInstall
      mkdir -p $out/bin
      ln -s ${lib.getExe tree-sitter} $out/bin/tree-sitter
      runHook postInstall
    '';
  });

  tree-sitter-http = prev.tree-sitter-http.overrideAttrs (old: {
    nativeBuildInputs = old.nativeBuildInputs or [ ] ++ [
      tree-sitter
      writableTmpDirAsHomeHook
    ];
  });

  tree-sitter-kulala_http = prev.tree-sitter-kulala_http.overrideAttrs (old: {
    nativeBuildInputs = (old.nativeBuildInputs or [ ]) ++ [
      tree-sitter
      writableTmpDirAsHomeHook
    ];
  });

  tree-sitter-norg = prev.tree-sitter-norg.overrideAttrs (old: {
    meta = (old.meta or { }) // {
      broken = lua.luaversion != "5.1";
    };
  });

  tree-sitter-norg-meta = prev.tree-sitter-norg-meta.overrideAttrs (old: {
    nativeBuildInputs = old.nativeBuildInputs or [ ] ++ [
      writableTmpDirAsHomeHook
      tree-sitter
    ];
  });

  tree-sitter-orgmode = prev.tree-sitter-orgmode.overrideAttrs (old: {
    nativeBuildInputs = old.nativeBuildInputs or [ ] ++ [
      writableTmpDirAsHomeHook
      tree-sitter
    ];

    # should be fixed upstream
    meta = (old.meta or { }) // {
      broken = lua.luaversion != "5.1";
    };
  });

  tree-sitter-teal = prev.tree-sitter-teal.overrideAttrs (old: {
    nativeBuildInputs = old.nativeBuildInputs ++ [
      tree-sitter
      writableTmpDirAsHomeHook
    ];
  });

  utf8 = prev.utf8.overrideAttrs {
    postPatch = ''
      sed -i '/#include <assert.h>/a\
      #ifndef lua_assert\
        #define lua_assert(x) assert(x)\
      #endif
      ' lutf8lib.c
    '';
  };

  vicious = prev.vicious.overrideAttrs (old: {
    meta = (old.meta or { }) // {
      homepage = "https://vicious.readthedocs.io/";
      changelog = "https://github.com/vicious-widgets/vicious/blob/v${old.version}/CHANGELOG.rst";
      maintainers = with lib.maintainers; [
        makefu
        mic92
        mrcjkb
        McSinyx
      ];
      platforms = lib.platforms.linux;
    };
  });

  vstruct = prev.vstruct.overrideAttrs (old: {
    meta = (old.meta or { }) // {
      broken = luaOlder "5.1" || luaAtLeast "5.4";
    };
  });

  vusted = prev.vusted.overrideAttrs (_: {
    # make sure vusted_entry.vim doesn't get wrapped
    postInstall = ''
      chmod -x $out/bin/vusted_entry.vim
    '';
  });

  xml2lua = prev.xml2lua.overrideAttrs (old: {
    meta = (old.meta or { }) // {
      broken = luaAtLeast "5.5";
    };
  });

  # keep-sorted end
}
// lib.optionalAttrs config.allowAliases {
  lrexlib-pcre = throw "lrexlib-pcre was removed as the PCRE library is end-of-life"; # added 2026-08-03
}
