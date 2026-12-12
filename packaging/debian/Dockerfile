FROM debian:sid-slim AS builder
COPY packaging/debian/*-depends /deps/
# Use native Qt/KDE generators. Extract the target packages without installing
# them into the builder or executing their maintainer scripts.
ARG TARGETARCH
ENV LANG=C.UTF-8
RUN --mount=type=cache,id=fllm-${TARGETARCH},target=/archives,sharing=locked \
    apt-get update && DEBIAN_FRONTEND=noninteractive apt-get -o Dir::Cache::archives=/archives \
    install -y --no-install-recommends \
    g++-riscv64-linux-gnu rustc $(cat /deps/build-depends)
RUN --mount=type=cache,id=fllm-riscv64,target=/rv-debs,sharing=locked \
    set -eu; mkdir -p /rv /rv-lists/partial /rv-debs/partial; \
    apt_rv() { apt-get -o APT::Architecture=riscv64 -o Dir::State::status=/dev/null \
        -o Dir::State::lists=/rv-lists -o Dir::Cache::archives=/rv-debs "$@"; }; \
    apt_rv update; apt_rv autoclean; \
    apt_rv -y --no-install-recommends --download-only install libstd-rust-dev $(cat /deps/*-depends); \
    for deb in /rv-debs/*.deb; do dpkg-deb -x "$deb" /rv; done; \
    ln -s usr/lib /rv/lib; \
    ln -s /rv/usr/lib/rustlib/riscv64gc-unknown-linux-gnu /usr/lib/rustlib/
WORKDIR /src
COPY . .
ARG JOBS=4
RUN CMAKE_TOOLCHAIN_FILE=/src/packaging/debian/riscv64.cmake JOBS="$JOBS" ./packaging/debian/build
FROM scratch
COPY --from=builder /src/build-debian/fllm-debian.tar.gz /fllm-debian-riscv64.tar.gz
