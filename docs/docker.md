# Running with Docker

Build the image from the repository root:

```sh
docker build -t docker-lua .
```

Start an interactive shell with Lua 5.3 and the library dependencies installed:

```sh
docker run --rm -it docker-lua
```

To run the read-only example against the host Docker Engine on Linux, mount its
Unix socket into the container:

```sh
docker run --rm \
  -v /var/run/docker.sock:/var/run/docker.sock \
  docker-lua lua5.3 example/custom.lua
```

The image is also built and published to GitHub Container Registry when a
version tag (`v*`) is pushed. Use the corresponding version tag, for example:

```sh
docker pull ghcr.io/mstvb/docker-lua:1.0.0
```

**Security:** Access to the Docker socket is effectively root-equivalent on the
host. Only mount it into containers you trust.

