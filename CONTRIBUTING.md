# Contributing

Thank you for considering a contribution to `docker-lua`.

## Development prerequisites

- Lua 5.1 or later
- LuaRocks
- Docker Engine or Docker Desktop
- Git

Install the library dependencies and the example-only formatter:

```sh
luarocks make docker-scm-1.rockspec
luarocks install serpent
```

## Making changes

1. Fork the repository and create a focused branch.
2. Make the smallest change that solves one problem.
3. Keep Lua code compatible with Lua 5.1 unless compatibility is intentionally expanded.
4. Add or update documentation and examples for public API changes.
5. Run smoke checks against a Docker Engine before opening a pull request.

## Smoke testing

With Docker running, verify that the client can reach the Engine:

```sh
lua -e "local D=require('code.docker'); local d=D:new(); local r,e=d:get_version(); assert(r,e); print(r.body.Version)"
```

Test destructive or state-changing operations only in a disposable Docker environment:

```sh
lua example/create.lua
lua -e "package.path=package.path..';./?.lua'; local D=require('code.docker'); local d=D:new(); local r,e=d:get_version(); assert(r,e); print(r.body.Version)"
```

The basic example pulls `alpine:latest`, creates a container, starts it, waits for it, reads logs, and does not remove the container. Use it only when those operations are safe.

## API changes

When adding or changing an Engine API wrapper:

- Follow the existing `Docker:perform_request(method, endpoint, query, authority, body)` structure.
- Use Docker Engine API v1.40 or later, and keep the API version prefix in `Docker.version`; do not hard-code API versions in endpoints.
- Pass query parameters as Lua tables.
- Pass JSON request bodies as Lua tables.
- Encode registry authentication data as a Lua table through `authority`.
- Check both transport failures and HTTP status codes in examples.
- Document the method and endpoint in `README.md`.

## Pull requests

A pull request should include:

- A clear description of the problem and solution
- Any relevant Docker Engine version or Lua version
- Steps to reproduce the old behavior
- Commands and results for smoke tests
- Documentation updates where behavior or usage changes
- Screenshots only when useful for a documentation change

Keep unrelated fixes separate. Do not commit credentials, Docker socket files, generated rocks, local configuration, or container data.

## Security reports

Please do not open a public issue for a vulnerability. Follow the instructions in [`SECURITY.md`](./SECURITY.md).

## Style

The existing source uses two-space Lua indentation and descriptive snake-case method names. Follow the surrounding file and preserve readability.

Small documentation improvements and typo fixes are welcome.
