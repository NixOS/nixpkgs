{
  lib,
  appimageTools,
  fetchurl,
}:
appimageTools.wrapType2 (finalAttrs: {
  pname = "railway-wallet";
  version = "5.26.1";

  src = fetchurl {
    url = "https://github.com/Railway-Wallet/Railway-Wallet/releases/download/v${finalAttrs.version}/Railway.linux.x86_64.AppImage";
    hash = "sha256-M/omRjH2s13oUq2NNih418o5BszVNyFkCW8FNiKq0k4=";
  };

  meta = {
    description = "Private DeFi wallet for Linux";
    homepage = "https://www.railway.xyz";
    license = lib.licenses.agpl3Only;
    maintainers = with lib.maintainers; [ mitchmindtree ];
    platforms = [ "x86_64-linux" ];
  };
})
