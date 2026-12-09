FROM debian:bookworm-slim

ENV DEBIAN_FRONTEND=noninteractive

RUN apt-get update \
    && apt-get install -y --no-install-recommends \
        ca-certificates \
        build-essential \
        libev-dev \
        liblua5.4-dev \
        libssl-dev \
        lua5.4 \
        luarocks \
    && rm -rf /var/lib/apt/lists/*

WORKDIR /app

COPY docker-scm.rockspec ./
COPY code/ ./code/
COPY example/ ./example/

RUN luarocks --lua-version=5.4 make docker-scm.rockspec \
    && luarocks --lua-version=5.4 install serpent

CMD ["lua5.4"]
