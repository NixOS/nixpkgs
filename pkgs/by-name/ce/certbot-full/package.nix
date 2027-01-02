{
  certbot,
}:

certbot.withPlugins (
  cp: with cp; [
    certbot-dns-cloudflare
    certbot-dns-google
    certbot-dns-inwx
    certbot-dns-ovh
    certbot-dns-rfc2136
    certbot-dns-route53
    certbot-dns-wedos
    certbot-nginx
  ]
)
