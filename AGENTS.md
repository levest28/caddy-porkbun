# caddy-porkbun

Packaging repo (not a fork): source for the Caddy image with the Porkbun
DNS-01 provider linked in. Built on `build-server` and served from the hub
registry; contains no config or credentials.

- The image is consumed by the homelab and hub Caddy stacks in `ansible/`.
  After a new build, bump the digest in those Ansible stacks — never the tag.
