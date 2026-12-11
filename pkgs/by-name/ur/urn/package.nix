{
  lib,
  stdenv,
  fetchFromGitLab,
  buildEnv,
  makeWrapper,
  lua5_2_compat,
  luajit,
  readline,
  useLuaJit ? false,
  extraLibraries ? [ ],
}:

let
  lua = lua5_2_compat;
  version = "0.7.2";
  # Build a sort of "union package" with all the native dependencies we
  # have: Lua (or LuaJIT), readline, etc. Then, we can depend on this
  # and refer to ${urn-rt} instead of ${lua}, ${readline}, etc.
  urn-rt = buildEnv {
    name = "urn-rt-${version}";
    ignoreCollisions = true;
    paths =
      if useLuaJit then
        [
          luajit
          readline
        ]
      else
        [ lua ];
  };

  inherit (lib) optionalString concatMapStringsSep;
in

stdenv.mkDerivation {
  pname = "urn${optionalString (extraLibraries != [ ]) "-with-libraries"}";
  inherit version;

  src = fetchFromGitLab {
    owner = "urn";
    repo = "urn";
    rev = "v${version}";
    hash = "sha256-/rJpjLiozlOWES75I3CpJjLc3iPvRDMeKx5chdrIlFk=";
  };

  strictDeps = true;
  __structuredAttrs = true;

  nativeBuildInputs = [
    makeWrapper
    urn-rt # Lua runs bin/urn.lua during the build
  ];
  # Any packages that depend on the compiler have a transitive
  # dependency on the Urn runtime support.
  propagatedBuildInputs = [ urn-rt ];

  makeFlags = [ "-B" ];

  installPhase = ''
    mkdir -p $out/bin $out/lib
    install -m 0755 bin/urn.lua $out/bin/urn
    cp -r lib $out/lib/urn
    wrapProgram $out/bin/urn \
      --add-flags "-i $out/lib/urn --prelude $out/lib/urn/prelude.lisp" \
      --add-flags "${concatMapStringsSep " " (x: "-i ${x.libraryPath}") extraLibraries}" \
      --prefix PATH : ${urn-rt}/bin/ \
      --prefix LD_LIBRARY_PATH : ${urn-rt}/lib/
  '';

  meta = {
    homepage = "https://urn-lang.com";
    description = "Yet another Lisp variant which compiles to Lua";
    mainProgram = "urn";
    license = lib.licenses.bsd3;
    maintainers = [ ];
    platforms = lib.platforms.all;
  };

  passthru = {
    inherit urn-rt;
  };
}
