# Changelog

## [1.2.0](https://github.com/mstvb/docker-lua/releases/tag/v1.2.0) - 17/12/26

### Added

> `CHANGELOG.md`
- Add `CHANGELOG.md` for Release Notes

> `create.lua` 
- Add `create.lua` as Example for Pull Images and Create a Container

> `format.lua`
- Add `format.lua` to Format Fields from Output (Lua Tables) from Docker

### Changed

> `.gitignore`
- Removed Content `example/traefik.lua` from `.gitignore`

> `docker.md`
> Update `example/custom.lua` to `example/create.lua` and change to `pull ghcr.io/mstvb/docker-lua:1.2.0` not `1.0.0`

> `README.md`
- Update Content from Examples and Repository Structure

### Removed

> `custom.lua`
- Removed `custom.lua` not longer needed (outdated) and bad documentation

> `example.lua`
- Removed `example.lua` not longer needed (outdated) and bad documentation

> `utils.lua`
- Removed `utils.lua` replaced by `format.lua` for better Formatting from Output (Lua Tables) from Docker

## [1.1.0](https://github.com/mstvb/docker-lua/releases/tag/v1.1.0) - 09/12/26

### Added

> `Dockerfile`
- Add a `Dockerfile` and [`docs/docker.md`](docs/docker.md) with instructions
  for building and running the project in Docker.

> `.dockerignore`
- Add `.dockerignore` Files and Directorys to ignore for Docker

> `README.md`
- Expand `README.md` with installation, API usage, platform, security,
  development, and known-limitations documentation.

> `CONTRIBUTING.md`
- Add `CONTRIBUTING.md` Contributing Guide for Developers and Contributers

> `LICENSE`
- Add `LICENSE` MIT License for Usage and Rights

### Changed

> Docker Engine API Version
- Update Version in `example.lua` from `v1.38` to `v1.40`
- Update Version in `custom.lua` from `v1.38` to `v1.40` 

> `.github/workflows/release.yml`
- Removed `Busted-Tests` and `Dependency-Installation` from Workflow

> `docker-scm-1.rockspec`
- Rename from `docker-scm.rockspec` to `docker-scm-1.rockspec`
- Update Package Metadata

## [1.0.0](https://github.com/mstvb/docker-lua/releases/tag/v1.0.0) - 03/12/26

### Added

> Lua Client
- Publish a Lua client for Docker Engine API operations covering containers,
  images, networks, volumes, exec, Swarm resources, plugins, and system
  endpoints.

> Custom API 
- Add custom API requests and Docker response/error handling.

> `SECURITY.md`
- Add `SECURITY.md` Security Guide for Project (Docker) what Security Issues and Problems can happen.

> `.github/workflows/release.yml`
- Add `release.yml` Workflow for Github Releases