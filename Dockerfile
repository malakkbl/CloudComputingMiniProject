# Stage 1: Alpine Linux is very small. We only use its files as the
# root filesystem of our mini containers.
FROM alpine:3.20 AS rootfs

# Stage 2: the "Linux machine" where we run mini_container.
FROM debian:bookworm-slim

# procps gives us "ps". The other tools (unshare, mount, pivot_root) are
# already included in Debian.
RUN apt-get update \
    && apt-get install -y --no-install-recommends procps \
    && rm -rf /var/lib/apt/lists/*

COPY --from=rootfs / /opt/rootfs
COPY tests/ /opt/rootfs/usr/local/bin/
COPY mini_container /usr/local/bin/mini_container

# Remove Windows line endings (CRLF), then make the scripts executable.
RUN cd /usr/local/bin && sed -i 's/\r$//' mini_container \
    && chmod +x mini_container \
    && cd /opt/rootfs/usr/local/bin && sed -i 's/\r$//' cpu_test mem_test \
    && chmod +x cpu_test mem_test

# Keep the machine running so we can open terminals in it.
CMD ["sleep", "infinity"]
