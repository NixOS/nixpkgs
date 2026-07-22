{
  sway,
  scroll-unwrapped,
  withBaseWrapper ? true,
  extraSessionCommands ? "",
  withGtkWrapper ? false,
  extraOptions ? [ ], # E.g.: [ "--verbose" ]
  # Used by the NixOS module:
  isNixOS ? false,

  enableXWayland ? true,
  dbusSupport ? true,
}:
(sway.override {
  sway-unwrapped = scroll-unwrapped;

  inherit
    withBaseWrapper
    extraSessionCommands
    withGtkWrapper
    extraOptions
    isNixOS
    enableXWayland
    dbusSupport
    ;
}).overrideAttrs
  {
    __structuredAttrs = true;
    strictDeps = true;
  }
