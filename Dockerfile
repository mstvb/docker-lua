FROM debian:bookworm-slim

ENV DEBIAN_FRONTEND=noninteractive

RUN apt-get update \
    && apt-get install -y --no-install-recommends \
        ca-certificates \
        build-essential \
        git \
        m4 \
        libev-dev \
        liblua5.3-dev \
        libssl-dev \
        lua5.3 \
        luarocks \
    && rm -rf /var/lib/apt/lists/*

WORKDIR /app

COPY docker-scm-1.rockspec ./
COPY code/ ./code/
COPY example/ ./example/

RUN ln -sf /usr/bin/lua5.3 /usr/local/bin/lua \
    && luarocks --lua-version=5.3 --lua-dir=/usr make docker-scm-1.rockspec \
    && luarocks --lua-version=5.3 --lua-dir=/usr install serpent

CMD ["/bin/bash"]
