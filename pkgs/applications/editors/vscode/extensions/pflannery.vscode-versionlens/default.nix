{
  lib,
  vscode-utils,
}:

vscode-utils.buildVscodeMarketplaceExtension {
  mktplcRef = {
    name = "vscode-versionlens";
    publisher = "pflannery";
<<<<<<< HEAD
<<<<<<< HEAD
    version = "1.28.0";
    hash = "sha256-IZjTHE51hdrQpDndsz5bBCKre0zmWkCAJa/v8k4iLy0=";
=======
<<<<<<< HEAD
    version = "1.28.0";
    hash = "sha256-IZjTHE51hdrQpDndsz5bBCKre0zmWkCAJa/v8k4iLy0=";
=======
    version = "1.30.0";
    hash = "sha256-nk2Ri9D0C2HEfwSfbuur/YiDS7F7tzBV5moE96F+uao=";
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
    version = "1.30.0";
    hash = "sha256-nk2Ri9D0C2HEfwSfbuur/YiDS7F7tzBV5moE96F+uao=";
=======
    version = "1.28.0";
    hash = "sha256-IZjTHE51hdrQpDndsz5bBCKre0zmWkCAJa/v8k4iLy0=";
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
  };

  meta = {
    description = "Shows the latest version for each package using code lens";
    downloadPage = "https://marketplace.visualstudio.com/items?itemName=pflannery.vscode-versionlens";
    homepage = "https://gitlab.com/versionlens/vscode-versionlens";
    license = lib.licenses.isc;
    maintainers = with lib.maintainers; [ AlexAntonik ];
  };
}
