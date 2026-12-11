{
  fetchurl,
  lib,
}:
fetchurl rec {
  pname = "virtualbox-extpack";
<<<<<<< HEAD
<<<<<<< HEAD
  version = "7.2.22";
=======
<<<<<<< HEAD
  version = "7.2.22";
=======
  version = "7.2.24";
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
  version = "7.2.24";
=======
  version = "7.2.22";
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
  name = "Oracle_VirtualBox_Extension_Pack-${version}.vbox-extpack";
  url = "https://download.virtualbox.org/virtualbox/${version}/${name}";
  sha256 =
    # Manually sha256sum the extensionPack file, must be hex!
    # Thus do not use `nix-prefetch-url` but instead plain old `sha256sum`.
    # Checksums can also be found at https://download.virtualbox.org/virtualbox/${version}/SHA256SUMS
    let
<<<<<<< HEAD
<<<<<<< HEAD
      value = "cd5fb32cac59157dc361c90be68ccef1404831aac48ec8377569620afbc9d207";
=======
<<<<<<< HEAD
      value = "cd5fb32cac59157dc361c90be68ccef1404831aac48ec8377569620afbc9d207";
=======
      value = "2af06b09d5d573488f0eaa07d33ba4de074cd3ac9efbd26546f9c7c7039088e6";
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
      value = "2af06b09d5d573488f0eaa07d33ba4de074cd3ac9efbd26546f9c7c7039088e6";
=======
      value = "cd5fb32cac59157dc361c90be68ccef1404831aac48ec8377569620afbc9d207";
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
    in
    assert (builtins.stringLength value) == 64;
    value;

  meta = {
    description = "Oracle Extension pack for VirtualBox";
    license = lib.licenses.virtualbox-puel;
    homepage = "https://www.virtualbox.org/";
    maintainers = with lib.maintainers; [
      friedrichaltheide
    ];
    platforms = [ "x86_64-linux" ];
  };
}
