{
  lib,
  fetchFromGitHub,
  qbittorrent,
  guiSupport ? true,
}:

(qbittorrent.override { inherit guiSupport; }).overrideAttrs (old: rec {
  pname = "qbittorrent-enhanced" + lib.optionalString (!guiSupport) "-nox";
  version = "5.3.1.10";

  src = fetchFromGitHub {
    owner = "c0re100";
    repo = "qBittorrent-Enhanced-Edition";
    rev = "release-${version}";
    hash = "sha256-vq9Ph8twVvC51mYP2cObw/m/2q6zCB1I9JRWlY7I9fA=";
  };

  postPatch = (old.postPatch or "") + ''
    substituteInPlace src/gui/log/loglistview.cpp src/gui/optionsdialog.cpp \
      --replace-fail "#ifdef Q_OS_MAC" "#ifdef Q_OS_MACOS"
  '';

  meta = old.meta // {
    description = "Unofficial enhanced version of qBittorrent, a BitTorrent client";
    homepage = "https://github.com/c0re100/qBittorrent-Enhanced-Edition";
    changelog = "https://github.com/c0re100/qBittorrent-Enhanced-Edition/blob/release-${version}/Changelog";
    maintainers = with lib.maintainers; [ ByteSudoer ];
  };
})
