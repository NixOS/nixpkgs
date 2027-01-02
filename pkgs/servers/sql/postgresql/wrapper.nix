{
  buildEnv,
  callPackage,
  lib,
  makeBinaryWrapper,
  postgresql,
}:
f:
let
  installedExtensions = f postgresql.pkgs;
  recurse = import ./wrapper.nix {
    # explicitly listed in case they were overridden
    inherit
      buildEnv
      callPackage
      lib
      makeBinaryWrapper
      postgresql
      ;
  };
in
buildEnv (finalAttrs: {
  pname = "${postgresql.pname}-and-plugins";
  inherit (postgresql) version;
  paths = installedExtensions ++ [
    # consider keeping in-sync with `postBuild` below
    postgresql
    postgresql.man # in case user installs this into environment
  ];

  pathsToLink = [
    "/"
    "/bin"
    "/share/postgresql/extension"
    # Unbreaks Omnigres' build system
    "/share/postgresql/timezonesets"
    "/share/postgresql/tsearch_data"
  ];

  derivationArgs = {
    strictDeps = true;
    nativeBuildInputs = [ makeBinaryWrapper ];
  };

  postBuild =
    let
      args = lib.concatMap (ext: ext.wrapperArgs or [ ]) installedExtensions;
    in
    ''
      wrapProgram "$out/bin/postgres" ${lib.concatStringsSep " " args}
    '';

  passthru = {
    inherit installedExtensions;
    inherit (postgresql)
      pkgs
      psqlSchema
      ;

    pg_config = postgresql.pg_config.override {
      outputs = {
        out = finalAttrs.finalPackage;
        man = finalAttrs.finalPackage;
      };
    };

    tests = lib.mapAttrs (
      _: test:
      if test.passthru or { } ? "override" then test.passthru.override finalAttrs.finalPackage else test
    ) postgresql.tests;

    withJIT = if postgresql ? jit then recurse (_: installedExtensions ++ [ postgresql.jit ]) else null;
    withoutJIT =
      if postgresql ? jit then
        recurse (_: lib.remove postgresql.jit installedExtensions)
      else
        finalAttrs.finalPackage;

    withPackages = f': recurse (ps: installedExtensions ++ f' ps);
  };

  meta = {
    inherit (postgresql.meta) platforms homepage;
    maintainers = postgresql.meta.nonTeamMaintainers;
    description = "${postgresql.meta.description} (with the following extensions: ${
      lib.join ", " (
        map (p: if postgresql ? jit && p == postgresql.jit then "JIT" else p.meta.name) installedExtensions
      )
    })";
    license = lib.licenses.AND (
      lib.unique (
        [
          # Postgres, since this requires Postgres + extensions.
          postgresql.meta.license
        ]
        ++ map (p: p.meta.license) installedExtensions
      )
    );
  }
  // lib.optionalAttrs (postgresql.meta ? teams) {
    inherit (postgresql.meta) teams;
  };
})
