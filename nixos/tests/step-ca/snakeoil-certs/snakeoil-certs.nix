{
  root = {
    cert = ./root_ca.crt;
    key = ./root_ca.key;
    password = ./root-password.txt;
  };
  intermediate = {
    cert = ./intermediate_ca.crt;
    key = ./intermediate_ca.key;
    password = ./intermediate-password.txt;
  };
}
