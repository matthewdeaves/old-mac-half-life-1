# Build environment for the Linux dedicated server release.
#
# Debian 11 on purpose, not something current. glibc symbol versioning only
# works one way: a binary built against 2.31 runs on 2.35, never the reverse.
# Debian 11 gives glibc 2.31, so the release runs on Ubuntu 20.04 and anything
# newer, which covers every distro likely to end up on a VPS.
#
# This is the same argument as the 10.6 floor on the Intel Mac slice, and the
# 10.3.9 floor on the PowerPC ones: build against the oldest thing you intend
# to support, and everything above it comes free. docs/adr/0010.
# Pinned on purpose: the base by index digest (debian:11, 11.11), apt by a dated
# snapshot (bullseye is EOL, so the live mirrors no longer serve its security
# pool), and each package by exact version. A rebuild is the same toolchain.
# Refresh digest, snapshot date and versions together, on purpose.
FROM debian:11@sha256:6f519a81440354a85eb592c5f32109ab80605f6b892455983a6f618bf87fabe9

ARG SNAPSHOT=20260801T000000Z
RUN printf 'deb [check-valid-until=no] http://snapshot.debian.org/archive/debian/%s/ bullseye main\ndeb [check-valid-until=no] http://snapshot.debian.org/archive/debian-security/%s/ bullseye-security main\n' "$SNAPSHOT" "$SNAPSHOT" > /etc/apt/sources.list \
 && apt-get update && apt-get install -y --no-install-recommends \
      build-essential=12.9 \
      ca-certificates=20230311+deb12u1~deb11u1 \
      file=1:5.39-3+deb11u1 \
      python3=3.9.2-3 \
      pkg-config=0.29.2-1 \
      procps=2:3.3.17-5 \
      iproute2=5.10.0-4 \
 && rm -rf /var/lib/apt/lists/*
