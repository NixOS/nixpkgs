{
  lib,
  stdenv,
  fetchFromGitHub,
  autoreconfHook,
}:

stdenv.mkDerivation (finalAttrs: {
  version = "1.5.0";
  pname = "tnef";

  src = fetchFromGitHub {
    owner = "verdammelt";
    repo = "tnef";
    tag = finalAttrs.version;
    hash = "sha256-VqFBzokavpdMgeTDTybuPs2V1fLuALq5iaIf4+W2CIQ=";
  };

  doCheck = true;

  nativeBuildInputs = [ autoreconfHook ];

  meta = {
    description = "Unpacks MIME attachments of type application/ms-tnef";
    longDescription = ''
      TNEF is a program for unpacking MIME attachments of type "application/ms-tnef". This is a Microsoft only attachment.

      Due to the proliferation of Microsoft Outlook and Exchange mail servers, more and more mail is encapsulated into this format.

      The TNEF program allows one to unpack the attachments which were encapsulated into the TNEF attachment. Thus alleviating the need to use Microsoft Outlook to view the attachment.
    '';
    homepage = "https://github.com/verdammelt/tnef";
    changelog = "https://github.com/verdammelt/tnef/blob/${finalAttrs.src.tag}/NEWS";
    license = lib.licenses.gpl2;
    maintainers = with lib.maintainers; [ peterhoeg ];
    platforms = lib.platforms.all;
    mainProgram = "tnef";
  };
})
