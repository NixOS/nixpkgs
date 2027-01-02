{ lib, ... }:

{
  name = "zotero-translation-server";

  nodes.machine =
    { pkgs, ... }:
    {
      services.zotero-translation-server.enable = true;

      systemd.services.test-http = {
        description = "Local HTTP server for /web translation tests";
        after = [ "network.target" ];
        wantedBy = [ "multi-user.target" ];
        serviceConfig = {
          ExecStart =
            let
              script = pkgs.writeText "test-http.py" ''
                import http.server
                import pathlib

                HTML = b"""<!doctype html>
                <html>
                  <head>
                    <title>NixOS Test Article</title>
                    <meta name="citation_title" content="NixOS Test Article" />
                    <meta name="citation_author" content="Doe, Jane" />
                    <meta name="citation_publication_date" content="2026/01/01" />
                  </head>
                  <body><p>Test content</p></body>
                </html>
                """

                class Handler(http.server.BaseHTTPRequestHandler):
                    def do_GET(self):
                        pathlib.Path("/tmp/last-user-agent").write_text(
                            self.headers.get("User-Agent", "")
                        )
                        self.send_response(200)
                        self.send_header("Content-Type", "text/html; charset=utf-8")
                        self.end_headers()
                        self.wfile.write(HTML)

                http.server.HTTPServer(("127.0.0.1", 8081), Handler).serve_forever()
              '';
            in
            "${lib.getExe pkgs.python3} ${script}";
        };
      };

      specialisation.customSettings.configuration = {
        services.zotero-translation-server.settings = {
          port = 1970;
          allowPrivateAddresses = true;
          allowedOrigins = [ "https://example.org" ];
          userAgent = "nixos-test-translation-server/1.0";
        };
      };
    };

  testScript =
    { nodes, ... }:
    ''
      import json

      machine.start()
      machine.wait_for_unit("zotero-translation-server.service")
      machine.wait_for_open_port(1969)
      machine.wait_for_unit("test-http.service")
      machine.wait_for_open_port(8081)

      with subtest("Listens on localhost only by default"):
          machine.succeed("ss -tlnH 'sport = :1969' | grep -F '127.0.0.1:1969'")
          machine.fail("ss -tlnH 'sport = :1969' | grep -vF '127.0.0.1:1969'")

      with subtest("Exports Zotero JSON to BibTeX"):
          payload = json.dumps([
              {
                  "key": "JZMIXKUW",
                  "version": 0,
                  "itemType": "webpage",
                  "url": "http://example.com/",
                  "title": "Example Page",
                  "accessDate": "2026-01-01T00:00:00Z",
              }
          ])
          bibtex = machine.succeed(
              f"curl -fsS -X POST -H 'Content-Type: application/json' -d '{payload}' 'http://127.0.0.1:1969/export?format=bibtex'"
          )
          assert "@misc{" in bibtex, f"Unexpected BibTeX output: {bibtex}"
          assert "Example {Page}" in bibtex, f"Title missing from BibTeX output: {bibtex}"
          assert "urldate = {2026-01-01}" in bibtex, f"Access date missing from BibTeX output: {bibtex}"

      with subtest("Imports BibTeX to Zotero JSON"):
          bib = "@article{doe2026, author={Jane Doe}, title={NixOS Test}, year={2026}}"
          imported = json.loads(
              machine.succeed(
                  f"curl -fsS -X POST -H 'Content-Type: text/plain' --data-raw '{bib}' http://127.0.0.1:1969/import"
              )
          )
          assert len(imported) == 1, f"Unexpected import count: {imported}"
          assert imported[0]["title"] == "NixOS Test", f"Unexpected title: {imported}"

      with subtest("Blocks private addresses by default on /web"):
          machine.fail(
              "curl -fsS -X POST -H 'Content-Type: text/plain' -d 'http://127.0.0.1:8081/' http://127.0.0.1:1969/web"
          )

      with subtest("Applies custom settings via node-config"):
          machine.succeed(
              "${nodes.machine.system.build.toplevel}/specialisation/customSettings/bin/switch-to-configuration test"
          )
          machine.wait_for_unit("zotero-translation-server.service")
          machine.wait_for_open_port(1970)

          headers = machine.succeed(
              "curl -fsSI -X OPTIONS -H 'Origin: https://example.org' http://127.0.0.1:1970/web"
          )
          assert "access-control-allow-origin: https://example.org" in headers.lower(), (
              f"Missing CORS header: {headers}"
          )

          translated = json.loads(
              machine.succeed(
                  "curl -fsS -X POST -H 'Content-Type: text/plain' -d 'http://127.0.0.1:8081/' http://127.0.0.1:1970/web"
              )
          )
          assert len(translated) == 1, f"Unexpected web translation result: {translated}"
          assert translated[0]["title"] == "NixOS Test Article", f"Unexpected title: {translated}"
          ua = machine.succeed("cat /tmp/last-user-agent").strip()
          assert ua == "nixos-test-translation-server/1.0", f"Unexpected User-Agent: {ua}"
    '';

  meta.maintainers = with lib.maintainers; [ gs-101 ];
}
