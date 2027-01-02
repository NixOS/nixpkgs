{ ... }:
{
  name = "dolibarr";
  meta.maintainers = [ ];

  nodes = {
    nginx_mysql =
      { ... }:
      {
        services.dolibarr = {
          enable = true;
          domain = "localhost";
          nginx = {
            forceSSL = false;
            enableACME = false;
          };
          database.type = "mysql";
        };

        networking.firewall.allowedTCPPorts = [ 80 ];
      };
    h2o_postgresql =
      { ... }:
      {
        services.dolibarr = {
          enable = true;
          domain = "localhost";
          h2o = {
            acme.enable = false;
          };
          database.type = "postgresql";
        };

        networking.firewall.allowedTCPPorts = [ 80 ];
      };
  };

  testScript = # python
    ''
      from html.parser import HTMLParser
      start_all()

      class TokenParser(HTMLParser):
        csrf_token = None
        def handle_starttag(self, tag, attrs):
          attrs = dict(attrs) # attrs is an assoc list originally
          if tag == 'input' and attrs.get('name') == 'token':
              self.csrf_token = attrs.get('value')
              print(f'[+] Caught CSRF token: {self.csrf_token}')
        def handle_endtag(self, tag): pass
        def handle_data(self, data): pass

      # wait for app
      for machine in (nginx_mysql, h2o_postgresql):
        machine.wait_for_unit("phpfpm-dolibarr.service")

      # wait for web servers
      nginx_mysql.wait_for_unit("nginx.service")
      nginx_mysql.wait_for_open_port(80)
      h2o_postgresql.wait_for_unit("h2o.service")
      h2o_postgresql.wait_for_open_port(80)

      for machine in (nginx_mysql, h2o_postgresql):
        # Perform installation.
        machine.succeed('curl -fL -X POST http://localhost/install/check.php -F selectlang=auto')
        machine.succeed('curl -fL -X POST http://localhost/install/fileconf.php -F selectlang=auto')
        # First time is to write the configuration file correctly.
        machine.succeed('curl -fL -X POST http://localhost/install/step1.php -F "testpost=ok" -F "action=set" -F "selectlang=auto"')
        # Now, we have a proper conf.php in $stateDir.
        assert 'nixos' in machine.succeed("cat /var/lib/dolibarr/conf.php")
        machine.succeed('curl -fL -X POST http://localhost/install/step2.php --data "testpost=ok&action=set&dolibarr_main_db_character_set=utf8&dolibarr_main_db_collation=utf8_unicode_ci&selectlang=auto"')
        machine.succeed('curl -fL -X POST http://localhost/install/step4.php --data "testpost=ok&action=set&selectlang=auto"')
        machine.succeed('curl -fL -X POST http://localhost/install/step5.php --data "testpost=ok&action=set&login=root&pass=hunter2&pass_verif=hunter2&selectlang=auto"')
        # Now, we have installed the machine, let's verify we still have the right configuration.
        assert 'nixos' in machine.succeed("cat /var/lib/dolibarr/conf.php")
        # We do not want any redirect now as we have installed the machine.
        machine.succeed('curl -f -X GET http://localhost')
        # Test authentication to the webservice.
        cookie_jar = '/tmp/dolibarr-cookies.txt'
        parser = TokenParser()
        login_page = machine.succeed(f'curl -f -c {cookie_jar} -X GET http://localhost/index.php?mainmenu=login&username=root')
        parser.feed(login_page)
        assert parser.csrf_token is not None
        login_response = machine.succeed(
          f'curl -fL -b {cookie_jar} -c {cookie_jar} '
          f'--data "token={parser.csrf_token}&actionlogin=login&loginfunction=loginfunction&username=root&password=hunter2" '
          'http://localhost/index.php?mainmenu=login'
        )
        assert '/user/logout.php' in login_response
    '';
}
