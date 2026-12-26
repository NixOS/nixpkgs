{
  lib,
  stdenv,
  perl,
  toPerlModule,
}:

{
  buildInputs ? [ ],
  nativeBuildInputs ? [ ],
  outputs ? [
    "out"
    "devdoc"
  ],

  # enabling or disabling does nothing for perl packages so set it explicitly
  # to false to not change hashes when enableParallelBuildingByDefault is enabled
  enableParallelBuilding ? false,

  doCheck ? true,
  checkTarget ? "test",

  # Prevent CPAN downloads.
  PERL_AUTOINSTALL ? "--skipdeps",

  # From http://wiki.cpantesters.org/wiki/CPANAuthorNotes: "allows
  # authors to skip certain tests (or include certain tests) when
  # the results are not being monitored by a human being."
  AUTOMATED_TESTING ? true,

  # current directory (".") is removed from @INC in Perl 5.26 but many old libs rely on it
  # https://metacpan.org/pod/release/XSAWYERX/perl-5.26.0/pod/perldelta.pod#Removal-of-the-current-directory-%28%22.%22%29-from-@INC
  PERL_USE_UNSAFE_INC ? "1",

  env ? { },

  postPatch ? "patchShebangs .",

  strictDeps ? true,

  __structuredAttrs ? true,

  ...
}@attrs:

lib.throwIf (attrs ? name)
  "buildPerlPackage: `name` (\"${attrs.name}\") is deprecated, use `pname` and `version` instead"

  (
    let
      inherit (lib) warn;

      defaultMeta = {
        homepage = "https://metacpan.org/dist/${attrs.pname}";
        inherit (perl.meta) platforms;
        identifiers.purlParts = {
          type = "cpan";
          spec = "${attrs.pname}@${attrs.version}";
        };
      };

      package = stdenv.mkDerivation (
        attrs
        // {
          name = "perl${perl.version}-${attrs.pname}-${attrs.version}";

          builder = ./builder.sh;

          buildInputs = buildInputs ++ [ perl ];
          nativeBuildInputs = nativeBuildInputs ++ [
            (
              if stdenv.buildPlatform.canExecute stdenv.hostPlatform then
                perl.__spliced.hostTarget or perl
              else
                perl.mini
            )
          ];

          __structuredAttrs =
            if attrs.__structuredAttrs or false then
              warn "Explicitly setting `__structuredAttrs = true;` for Perl package ${attrs.pname}-${attrs.version} is redundant" __structuredAttrs
            else
              __structuredAttrs;

          strictDeps =
            if attrs.strictDeps or false then
              warn "Explicitly setting `strictDeps = true;` for Perl package ${attrs.pname}-${attrs.version} is redundant" strictDeps
            else
              strictDeps;

          inherit
            outputs
            doCheck
            checkTarget
            enableParallelBuilding
            postPatch
            ;
          env = {
            inherit PERL_AUTOINSTALL AUTOMATED_TESTING PERL_USE_UNSAFE_INC;
            fullperl =
              if stdenv.buildPlatform.canExecute stdenv.hostPlatform then
                perl.__spliced.hostTarget or perl
              else
                perl.__spliced.buildHost or perl;
          }
          // env;

          meta = defaultMeta // (attrs.meta or { });
        }
      );

    in
    toPerlModule package
  )
