use anyhow::bail;
use backoff::{ExponentialBackoff, retry};
use data_encoding::BASE64;
use digest::Digest;
use isahc::{
    Body, Request, RequestExt,
    config::{CaCertificate, Configurable, RedirectPolicy, SslOption},
};
use log::info;
use nix_nar::{Encoder, NarError};
use serde_json::{Map, Value};
use sha2::Sha256;
use std::{
    env,
    io::{self, Read},
    path::Path,
};
use url::Url;

pub fn get_url(url: &Url) -> Result<Body, anyhow::Error> {
    let url_ = url.clone();
    let mut url = url.clone();
    // Respect NIX_NPM_REGISTRY_OVERRIDES environment variable, which should be a JSON mapping in the shape of:
    // `{ "registry.example.com": "my-registry.local", ... }`
    if let Some(host) = url.host_str()
        && let Ok(npm_mirrors) = env::var("NIX_NPM_REGISTRY_OVERRIDES")
        && let Ok(mirrors) = serde_json::from_str::<Map<String, Value>>(&npm_mirrors)
        && let Some(mirror) = mirrors.get(host).and_then(serde_json::Value::as_str)
    {
        let mirror_url = Url::parse(mirror)?;
        url.set_path(&(mirror_url.path().to_owned() + url.path()));
        url.set_host(Some(mirror_url.host_str().unwrap_or_else(|| {
            panic!("Mirror URL without host part: {mirror_url}")
        })))?;
        eprintln!("Replaced URL {url_} with {url}");
    }

    let mut request = Request::get(url.as_str()).redirect_policy(RedirectPolicy::Limit(10));

    // Respect SSL_CERT_FILE if environment variable exists
    if let Ok(ssl_cert_file) = env::var("SSL_CERT_FILE") {
        if Path::new(&ssl_cert_file).exists() {
            // When file exists, use it. NIX_SSL_CERT_FILE will still override.
            request = request.ssl_ca_certificate(CaCertificate::file(ssl_cert_file));
        } else if env::var("outputHash").is_ok() {
            // When file does not exist, assume we are downloading in a FOD and
            // therefore do not need to check certificates, since the output is
            // already hashed.
            request = request.ssl_options(SslOption::DANGER_ACCEPT_INVALID_CERTS);
        }
    }

    // Respect NIX_NPM_TOKENS environment variable, which should be a JSON mapping in the shape of:
    // `{ "registry.example.com": "example-registry-bearer-token", ... }`
    if let Some(host) = url.host_str()
        && let Ok(npm_tokens) = env::var("NIX_NPM_TOKENS")
        && let Ok(tokens) = serde_json::from_str::<Map<String, Value>>(&npm_tokens)
        && let Some(token) = tokens.get(host).and_then(serde_json::Value::as_str)
    {
        info!("Found npm token for {host}. Adding authorization header to request.");
        request = request.header("Authorization", format!("Bearer {token}"));
    }

    let res = request.body(())?.send()?;
    if !res.status().is_success() {
        if res.status().is_client_error() {
            bail!("Client error: {}", res.status());
        }
        if res.status().is_server_error() {
            bail!("Server error: {}", res.status());
        }
        bail!("{}", res.status());
    }
    Ok(res.into_body())
}

fn is_retryable(err: &anyhow::Error) -> bool {
    err.downcast_ref::<isahc::Error>()
        .or_else(|| {
            // Body reads wrap the transport error in an io::Error.
            err.downcast_ref::<io::Error>()?.get_ref()?.downcast_ref()
        })
        .is_some_and(|e| e.is_network() || e.is_timeout())
}

pub fn get_url_body_with_retry(url: &Url) -> Result<Vec<u8>, anyhow::Error> {
    retry(ExponentialBackoff::default(), || {
        get_url(url)
            .and_then(|mut body| {
                let mut buf = Vec::new();

                body.read_to_end(&mut buf)?;

                Ok(buf)
            })
            .map_err(|err| {
                if is_retryable(&err) {
                    backoff::Error::transient(err)
                } else {
                    backoff::Error::permanent(err)
                }
            })
    })
    .map_err(|backoff_err| match backoff_err {
        backoff::Error::Permanent(err)
        | backoff::Error::Transient {
            err,
            retry_after: _,
        } => err,
    })
}

pub fn make_sri_hash(path: &Path) -> Result<String, NarError> {
    let mut encoder = Encoder::new(path)?;
    let mut hasher = Sha256::new();

    io::copy(&mut encoder, &mut hasher)?;

    Ok(format!("sha256-{}", BASE64.encode(&hasher.finalize())))
}

#[test]
fn retry_body_errors_only_for_transient_isahc_failures() {
    let network = isahc::Error::from(io::Error::from(io::ErrorKind::ConnectionReset));
    let timeout = isahc::Error::from(io::Error::from(io::ErrorKind::TimedOut));

    assert!(is_retryable(&io::Error::from(network).into()));
    assert!(is_retryable(&io::Error::from(timeout).into()));
    assert!(!is_retryable(&io::Error::other("unrelated").into()));
}
