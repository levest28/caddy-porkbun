# caddy-porkbun

Caddy **2.11.7** with the **Porkbun DNS provider 0.3.1**, published as a public
container image at `ghcr.io/levest28/caddy-porkbun`.

## What this is

Packaging, not a fork. The official `caddy:2.11.7` runtime image is used
unchanged; only `/usr/bin/caddy` is replaced with a binary built by `xcaddy`
that has the Porkbun DNS module linked in. DNS-01 is required for hostnames
whose records point at private addresses, which HTTP-01 cannot reach.

Both base images are digest-pinned. The build asserts the compiled binary
reports `v2.11.7` and that `dns.providers.porkbun` is `v0.3.1`, and restores
`cap_net_bind_service` on the replacement binary.

The image contains **no configuration, certificates, or credentials**. Every
component is open source (Caddy Apache-2.0, `caddy-dns/porkbun` MIT, `xcaddy`
Apache-2.0), which is why this repository and its package are public.

## Usage

Pin by digest, never by `stable`:

```yaml
services:
  caddy:
    image: ghcr.io/levest28/caddy-porkbun@sha256:<digest>
    pull_policy: always
    user: "1000:1000"
    read_only: true
```

Merge the digest from the build output (`docker/build-push-action` prints it at
the end of the run) or from `docker buildx imagetools inspect`:

```sh
docker buildx imagetools inspect ghcr.io/levest28/caddy-porkbun:stable
```

Tags published: `stable`, the full commit SHA, and `v*` for tagged releases.
Anonymous pulls work because the package is public.

## Layout expected by the image

The image is generic; mounts are the consumer's choice. The homelab stack
mounts:

| Container path | Purpose |
|---|---|
| `/etc/caddy` | Caddyfile (read-only directory bind) |
| `/data` | ACME certificates and state |
| `/config` | Caddy autosave |
| `/run/secrets/porkbun_api_key` | Porkbun API key (read-only file bind) |
| `/run/secrets/porkbun_secret_api_key` | Porkbun secret API key (read-only file bind) |

DNS-01 is configured in the Caddyfile:

```caddyfile
(dns01) {
	tls {
		dns porkbun {
			api_key {file./run/secrets/porkbun_api_key}
			api_secret_key {file./run/secrets/porkbun_secret_api_key}
		}
	}
}
```

## Building

GitHub Actions builds `linux/amd64` on every push to `main` and publishes with
`GITHUB_TOKEN` — no PAT or repository secret is needed. Pull requests build
without pushing. `SOURCE_COMMIT` is passed so the image's
`org.opencontainers.image.revision` label names the commit it came from.

Local build (optional, any arch for testing only):

```sh
docker build --platform linux/amd64 -t caddy-porkbun:test .
```

## Updating

1. Change the Caddy version or provider version in `Dockerfile` (both base
   digests and both version assertions).
2. Push to `main`; the workflow publishes a new digest.
3. Roll the consumer to the new digest.

Rollback is repointing the consumer at the previous digest.

## License

Repository contents: MIT. The image contains Caddy (Apache-2.0) and the
Porkbun provider (MIT); see those projects for their terms.
