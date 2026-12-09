package = "docker"

version = "scm-1"

source = {
  url = "git://github.com/mstvb/docker-lua"
}

description = {
  summary = "Lua client for the Docker Engine API",
  detailed = [[
    This library provides a Lua client for the Docker Engine API.
    It exposes Docker operations as methods on a Docker class.
  ]],
  homepage = "https://github.com/mstvb/docker-lua",
  license = "MIT"
}

dependencies = {
  "lua >= 5.1",
  "lua-cjson",
  "basexx",
  "http"
}

build = {
  type = "builtin",
  modules = {
    docker = "code/docker.lua"
  }
}
