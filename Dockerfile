# About Caddy 2.11.7 with the Porkbun DNS provider 0.3.1 and the
# mholt/caddy-ratelimit HTTP rate-limit module (pinned commit 5625512f).
#
# This is packaging, not a fork. The official runtime image is used as-is and
# only /usr/bin/caddy is replaced with a binary compiled by xcaddy that has the
# Porkbun DNS and rate-limit modules linked in. Both base images are
# digest-pinned so a rebuild from the same commit produces the same inputs.
#
# The image contains no configuration, certificates or credentials. Secrets are
# supplied at runtime. Nothing here is private: every component is open source
# (Caddy Apache-2.0, caddy-dns/porkbun MIT, mholt/caddy-ratelimit Apache-2.0,
# xcaddy Apache-2.0).

ARG CADDY_BUILDER_IMAGE=caddy:2.11.7-builder@sha256:c4cd20eaa0b69112fd5d4f721ffc9671687e1d5d0b155c8620cf7546dbef94c0
ARG CADDY_RUNTIME_IMAGE=caddy:2.11.7@sha256:36c24ad91a7ff7bc4c87fe22bfa8df3c4b18da0773d73fc12ee2c52b98c0bb7e

FROM --platform=$BUILDPLATFORM ${CADDY_BUILDER_IMAGE} AS builder
ARG TARGETOS
ARG TARGETARCH
ENV CGO_ENABLED=0 GOTOOLCHAIN=local GOMAXPROCS=2 GOMEMLIMIT=1GiB GOFLAGS=-p=2
RUN GOOS="$TARGETOS" GOARCH="$TARGETARCH" xcaddy build v2.11.7 \
      --with github.com/caddy-dns/porkbun@v0.3.1 \
      --with github.com/mholt/caddy-ratelimit@5625512f24f6f59d6f64fb3aafe5eecff0b286db \
      --output /usr/bin/caddy.porkbun \
    && version="$(/usr/bin/caddy.porkbun version)" \
    && test "${version%% *}" = v2.11.7 \
    && /usr/bin/caddy.porkbun list-modules --versions | grep -Eq '^dns\.providers\.porkbun[[:space:]]+v0\.3\.1$' \
    && /usr/bin/caddy.porkbun list-modules --versions | grep -Eq '^http\.handlers\.rate_limit([[:space:]]|$)'

FROM ${CADDY_RUNTIME_IMAGE}
ARG SOURCE_COMMIT=unrecorded
COPY --from=builder /usr/bin/caddy.porkbun /usr/bin/caddy
# Replacing the upstream binary must retain its one required file capability.
RUN setcap cap_net_bind_service=+ep /usr/bin/caddy && command -v curl >/dev/null
LABEL org.opencontainers.image.source="https://github.com/levest28/caddy-porkbun" \
      org.opencontainers.image.title="caddy-porkbun" \
      org.opencontainers.image.description="Caddy 2.11.7 with Porkbun DNS provider 0.3.1 and rate-limit module" \
      org.opencontainers.image.version="2.11.7-porkbun0.3.1-ratelimit5625512" \
      org.opencontainers.image.revision="${SOURCE_COMMIT}" \
      org.opencontainers.image.licenses="Apache-2.0"
USER 1000:1000
ENTRYPOINT ["caddy"]
CMD ["run", "--config", "/etc/caddy/Caddyfile", "--adapter", "caddyfile"]
HEALTHCHECK --interval=10s --timeout=5s --start-period=15s --retries=12 \
  CMD curl -fsS http://127.0.0.1:2019/config/ >/dev/null || exit 1
