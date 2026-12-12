# superficially change the packaged web UI
{ config, pkgs, ... }:

let
  stalwart = config.services.stalwart;
in
{
  environment.systemPackages = [ stalwart.provision.package ];

  specialisation.changed-webui.configuration = {
    services.stalwart.provision.objects.Application.objects.webui.resourceUrl =
      let
        changed =
          pkgs.runCommand "changed-webui"
            {
              nativeBuildInputs = [
                pkgs.unzip
                pkgs.zip
              ];
            }
            ''
              mkdir $out
              unzip -q ${stalwart.package.webui}/webui.zip -d webui
              cd webui
              substituteInPlace index.html --replace-fail "<title>Portal</title>" "<title>Changed</title>"
              zip -qr $out/webui.zip .
            '';
      in
      "file://${changed}/webui.zip";
  };
}
