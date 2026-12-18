{ mkKdeDerivation }:
mkKdeDerivation {
  pname = "oxygen-icons";

  dontStrip = true;

  # Delete broken copies of icons that make gtk-icon-cache fail
  # This is fixed upstream in 6.33, but that will not be backported to NixOS 26.11
  postInstall = ''
    find $out -name "go-first copy.svg" -delete
  '';
}
