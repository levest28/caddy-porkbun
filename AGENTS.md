# caddy-porkbun

Packaging repo (not a fork): source for the Caddy image with the Porkbun
DNS-01 provider (`v0.3.1`) and the `mholt/caddy-ratelimit` HTTP rate-limit
module (pinned commit `5625512f24f6f59d6f64fb3aafe5eecff0b286db`) linked in.
Built by GitHub Actions and published to private GHCR package
`ghcr.io/levest28/caddy-porkbun`; contains no config or credentials.

- `.github/workflows/publish-image.yml` builds linux/amd64 on `main` pushes
  (or manual dispatch) and prints
  `IMAGE_REF=ghcr.io/levest28/caddy-porkbun@sha256:...`.
- After a push, copy `source` and `IMAGE_REF` into
  `ansible/builds/pins/caddy-porkbun.json`, run `scripts/check-pins`, commit,
  and apply the consumer scope (`homelab`, `hub_caddy`,
  `memorialogy_vps_caddy`). Consumed by the homelab, hub and Memorialogy VPS
  Caddy stacks; never pin by tag.
