# docker-lua

[![Lua](https://img.shields.io/badge/language-Lua-blue.svg)](https://www.lua.org/) [![License: MIT](https://img.shields.io/badge/license-MIT-green.svg)](#license)

A Lua client for the Docker Engine API. It provides methods for containers, images, networks, volumes, Swarm, nodes, services, plugins, secrets, configs, exec instances, registry authentication, and general system operations.

## Table of contents

- [Status](#status)
- [Prerequisites](#prerequisites)
- [Installation](#installation)
- [Connecting to Docker](#connecting-to-docker)
- [Response format and error handling](#response-format-and-error-handling)
- [Common operations](#common-operations)
- [Custom API requests](#custom-api-requestss)
- [API methods](#api-methods)
- [Running the examples](#running-the-examples)
- [Platform notes](#platform-notes)
- [Security](#security)
- [Development](#development)
- [Known limitations](#known-limitations)
- [License](#license)

## Status

The library is a small HTTP client around Docker Engine endpoints. It includes a Lua test suite for constructor and HTTP behavior, while Docker Engine compatibility should also be validated against your installed Engine version.

The default API version is `v1.40` (the minimum supported API version for current Docker Engines). Docker compatibility varies by Engine release: use an API version supported by the installed Engine, and choose a newer version if that Engine requires it.

## Prerequisites

- Lua 5.1 or later
- LuaRocks
- A running Docker Engine
- Access to a Docker Unix socket or another connection supported by `lua-http`

Lua dependencies:

- `lua >= 5.1`
- `lua-cjson`
- `basexx`
- `http`

The example utilities additionally require `serpent`, but the library itself does not.

## Installation

Clone the repository and install it locally:

```sh
git clone https://github.com/mstvb/docker-lua.git
cd docker-lua
luarocks make docker-scm-1.rockspec
luarocks install serpent  # Required by the files in example/
```

Alternatively, keep the repository on `LUA_PATH` and load `code.docker` directly:

```lua
local Docker = require('code.docker')
```

After LuaRocks installation, the module is available as:

```lua
local Docker = require('docker')
```

## Connecting to Docker

Construct a client with the Docker host, Unix socket path, and API version:

```lua
local Docker = require('code.docker')

local docker = Docker:new(
  'localhost',
  '/var/run/docker.sock',
  'v1.40'
)

local response, err = docker:ping_server()
if not response then
  error(err)
end

print(response.body) -- Usually "OK"
print(response.status) -- Usually 200
```

Defaults are:

| Argument | Default | Description |
|---|---|---|
| `host` | `localhost` | HTTP authority/host name |
| `path` | `/var/run/docker.sock` | Unix socket path |
| `version` | `v1.40` | Docker Engine API prefix |

An empty or omitted constructor is also possible:

```lua
local docker = Docker:new()
```

All of these constructor forms are supported:

```lua
Docker:new('localhost', '/var/run/docker.sock', 'v1.40')
Docker.new('localhost', '/var/run/docker.sock', 'v1.40')
Docker('localhost', '/var/run/docker.sock', 'v1.40')
```

## Response format and error handling

A successful HTTP request returns a table:

```lua
{
  body = ...,     -- Decoded Lua value for JSON, or the original string
  headers = ...,  -- lua-http header object
  status = 200    -- Numeric HTTP status code
}
```

JSON response bodies are decoded with `cjson.safe`. Invalid or non-JSON bodies are returned unchanged as strings.

A failed connection or request normally returns `nil`, an error message, and, when available, an errno value:

```lua
local response, err, errno = docker:get_system_info()

if not response then
  error(string.format('Docker request failed: %s (%s)', err or 'unknown', errno or 'no errno'))
end

if response.status >= 400 then
  error(string.format('Docker returned HTTP %d: %s', response.status, response.body))
end
```

Important: HTTP error responses generally arrive as a response table, not as `nil`. Always check `response.status` where the call can receive a Docker API error.

## Common operations

### System information and ping

```lua
local version = docker:get_version()
local info = docker:get_system_info()
local ping = docker:ping_server()
local usage = docker:get_usage()
```

### Containers

```lua
local containers = docker:list_containers({ all = 'true' })

local created = docker:create_container({ name = 'demo' }, {
  Image = 'alpine:latest',
  Cmd = { 'echo', 'hello' }
})

local id = created.body.Id

docker:start_container(id)
docker:get_container_logs(id, { stdout = 'true', stderr = 'true' })
docker:stop_container(id)
docker:remove_container(id)
```

Pull an image and set registry credentials with `create_image`:

```lua
local response = docker:create_image({
  fromImage = 'alpine',
  tag = 'latest'
})

if not response or response.status >= 400 then
  error('Unable to pull image')
end
```

### Images

```lua
local images = docker:list_images({ all = 'true' })
docker:inspect_image('alpine:latest')
docker:get_image_history('alpine:latest')
docker:tag_image('alpine:latest', { repo = 'example/alpine', tag = 'latest' })
docker:remove_image('alpine:latest')
docker:delete_unused_images({ dangling = 'true' })
```

### Networks and volumes

```lua
local network = docker:create_network({
  Name = 'app-network',
  Driver = 'bridge'
})

local volume = docker:create_volume({
  Name = 'app-data'
})

docker:list_networks()
docker:list_volumes()
```

### Swarm and services

```lua
local swarm = docker:inspect_swarm()
local nodes = docker:list_nodes({})
local services = docker:list_services({})

docker:create_service(nil, {
  Name = 'web',
  TaskTemplate = {
    ContainerSpec = { Image = 'nginx:latest' }
  }
})
```

## Custom API requests

Use `custom` for endpoints that do not yet have a convenience method:

```lua
local response, err = docker:custom(
  'GET',
  '/containers/json',
  { all = 'true' },
  nil,
  nil
)

if not response then
  error(err)
end
```

Argument order:

```lua
docker:custom(method, endpoint, query, authority, body)
```

- `method`: HTTP method, such as `GET`, `POST`, or `DELETE`
- `endpoint`: API path without the `/v1.x` prefix, for example `/version`
- `query`: Lua table converted to a URL query string
- `authority`: optional registry authentication table
- `body`: optional Lua table or string converted to JSON or text

For registry authentication:

```lua
local response = docker:create_image(
  { fromImage = 'private/image', tag = 'latest' },
  {
    username = 'USER',
    password = 'TOKEN',
    serveraddress = 'registry.example.com'
  }
)
```

The library encodes the authority table as JSON and sends it as Base64 in `X-Registry-Auth`.

## API methods

### General

| Method | Docker endpoint |
|---|---|
| `get_version()` | `/version` |
| `get_system_info()` | `/info` |
| `ping_server()` | `/_ping` |
| `get_usage()` | `/system/df` |
| `check_auth_config(body)` | `/auth` |

### Containers

| Method pattern | Docker endpoint |
|---|---|
| `list_containers(query)` | `/containers/json` |
| `create_container(query, body)` | `/containers/create` |
| `update_container(name, body)` | `/containers/{id}/update` |
| `inspect_container(name, query, authority, body)` | `/containers/{id}/json` |
| `list_container_processes(name, query, ...)` | `/containers/{id}/top` |
| `get_container_logs(name, query, ...)` | `/containers/{id}/logs` |
| `get_container_fs_changes(name, ...)` | `/containers/{id}/changes` |
| `start_container(name, ...)` | `/containers/{id}/start` |
| `stop_container(name, ...)` | `/containers/{id}/stop` |
| `restart_container(name, ...)` | `/containers/{id}/restart` |
| `kill_container(name, ...)` | `/containers/{id}/kill` |
| `pause_container(name, ...)` | `/containers/{id}/pause` |
| `resume_container(name, ...)` | `/containers/{id}/unpause` |
| `wait_for_container(name, ...)` | `/containers/{id}/wait` |
| `remove_container(name, ...)` | `/containers/{id}` |

### Images

| Method pattern | Docker endpoint |
|---|---|
| `list_images(query)` | `/images/json` |
| `create_image(query, auth, body)` | `/images/create` |
| `search_image(query)` | `/images/search` |
| `inspect_image(name, ...)` | `/images/{id}/json` |
| `get_image_history(name, ...)` | `/images/{id}/history` |
| `push_image(name, query, auth, body)` | `/images/{id}/push` |
| `tag_image(name, query, ...)` | `/images/{id}/tag` |
| `remove_image(name, ...)` | `/images/{id}` |
| `delete_unused_images(query)` | `/images/prune` |
| `delete_builder_cache()` | `/build/prune` |
| `create_image_from_container(query, body)` | `/commit` |

### Networks and volumes

| Method pattern | Docker endpoint |
|---|---|
| `list_networks(query)` | `/networks` |
| `create_network(body)` | `/networks/create` |
| `delete_unused_networks(query)` | `/networks/prune` |
| `inspect_network(name, ...)` | `/networks/{id}` |
| `remove_network(name, ...)` | `/networks/{id}` |
| `connect_container_to_network(name, query, auth, body)` | `/networks/{id}/connect` |
| `disconnect_container_from_network(name, query, auth, body)` | `/networks/{id}/disconnect` |
| `list_volumes(query)` | `/volumes` |
| `create_volume(body)` | `/volumes/create` |
| `delete_unused_volumes(query)` | `/volumes/prune` |
| `inspect_volume(name, ...)` | `/volumes/{id}` |
| `remove_volume(name, ...)` | `/volumes/{id}` |

### Swarm

| Method pattern | Docker endpoint |
|---|---|
| `inspect_swarm()` | `/swarm` |
| `initialize_swarm(body)` | `/swarm/init` |
| `join_swarm(body)` | `/swarm/join` |
| `leave_swarm(query)` | `/swarm/leave` |
| `update_swarm(query, body)` | `/swarm/update` |
| `get_swarm_unlockkey()` | `/swarm/unlockkey` |
| `unlock_swarm_manager(body)` | `/swarm/unlock` |

### Nodes, services, tasks, secrets, and configs

The library also exposes:

- `list_nodes`, `inspect_node`, `delete_node`, `update_node`
- `list_services`, `create_service`, `inspect_service`, `delete_service`, `update_service`, `get_service_logs`
- `list_tasks`, `inspect_task`
- `list_secrets`, `create_secret`, `inspect_secret`, `delete_secret`, `update_secret`
- `list_configs`, `create_config`, `inspect_config`, `delete_config`, `update_config`

### Exec, plugins, and distribution

The library exposes exec operations under `start_exec_instance`, `resize_exec_instance`, and `inspect_exec_instance`, plugin operations for list, inspect, install, enable, disable, upgrade, remove, and configure, plus `get_registry_image_info` for distribution metadata.

## Running the examples

Install `serpent` and the library dependencies, then run from the repository root:

```sh
luarocks install serpent
lua example/create.lua
```

The basic example creates and starts an Alpine container, so Docker must have permission to pull or already contain `alpine:latest`. It uses `assert()`, meaning a Docker or API failure stops execution.

To avoid modifying Docker state, begin with:

```sh
lua -e "package.path=package.path..';./?.lua'; local D=require('code.docker'); local d=D:new(); print(d:get_version().body.Version)"
```

## Platform notes

### Linux

Grant the current user access to `/var/run/docker.sock`. Many distributions expose it through the `docker` group:

```lua
local Docker = require('code.docker')
local docker = Docker:new('localhost', '/var/run/docker.sock', 'v1.40')
```

Docker group membership is effectively root-equivalent for host security. Prefer socket access controls or dedicated administrative environments when appropriate.

### macOS

Docker Desktop must be running. The standard socket is usually available as `/var/run/docker.sock`:

```lua
local docker = Docker:new('localhost', '/var/run/docker.sock', 'v1.40')
```

If Docker Desktop exposes a custom socket path, pass that path to `Docker:new`.

### Windows

Native Windows named pipes such as `//./pipe/docker_engine` are not currently supported by this implementation, which is designed around `lua-http` socket connections.

Docker Desktop with WSL 2 is supported when Docker integration is enabled for the WSL distribution:

```lua
local Docker = require('code.docker')
local docker = Docker:new('localhost', '/var/run/docker.sock', 'v1.40')
```

Verify the integration inside WSL:

```sh
docker version
lua -e "local D=require('code.docker'); print(D:new():ping_server().body)"
```

## Security

- Never grant this library untrusted network access to a Docker socket.
- Do not expose Docker API credentials or registry passwords in source files.
- Be cautious with `authority` data and environment variables; registry passwords are sensitive.
- Docker socket access can permit host-level compromise.
- Containers can consume disk, memory, CPU, or network resources without extra safeguards.
- Review the Docker Engine API response status and body for each destructive operation.

See [`SECURITY.md`](./SECURITY.md) for the project's vulnerability reporting policy.

## Development

### Repository layout

```text
code/docker.lua                 # Library implementation
example/create.lua              # Container, Volume and Image example
example/format.lua              # Format Output from (Lua Tables)
docker-scm-1.rockspec           # LuaRocks package definition
.github/workflows/release.yml   # Tag-based release workflow
SECURITY.md                     # Security policy
CHANGELOG.md                    # Release Notes
.gitignore                      # Files and Directories to Ignore with Git
.dockerignore                   # Files and Directories to Ignore with Docker 
```

### Manual smoke check

With Docker running:

```sh
lua -e "local D=require('code.docker'); local d=D:new(); local r,e=d:get_version(); assert(r,e); print(r.body.Version)"
```

### Releasing

The tag workflow expects a `v*` tag and may build/push a GHCR image, create a GitHub release, and package the rockspec:

```sh
git tag v1.0.0
git push origin v1.0.0
```

Use a prerelease tag such as `v1.0.0-beta.1` for GitHub prereleases.

The workflow installs project dependencies, runs Lua syntax checks and the Lua test suite, and only then builds and publishes the Docker image.

## Known limitations

- Uses Unix socket paths with `lua-http`; native Windows named pipes are unsupported.
- Defaults to Docker API `v1.40`; use a newer version if required by the installed Engine.
- HTTP status codes and JSON/streaming response bodies are not fully abstracted.
- The test suite covers core request behavior, but does not yet provide complete method coverage.
- Container archive operations, streaming output, and large binary bodies may require additional handling.
- The package is marked as Lua 5.1-compatible, but Lua dependencies and Docker Engine versions may impose additional constraints.

## License

The LuaRocks metadata identifies the project as MIT licensed. Consult the repository history and metadata if you need a machine-readable license file for distribution compliance.
