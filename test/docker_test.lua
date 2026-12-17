local tests_run = 0

local function assert_equal(actual, expected, message)
  if actual ~= expected then
    error(string.format(
      "%s: expected %s, got %s",
      message,
      tostring(expected),
      tostring(actual)
    ), 2)
  end
end

local last_request
local last_headers
local response_body = '{"ok":true}'

package.preload['http.client'] = function ()
  return {
    connect = function (options)
      last_request = { options = options }
      return {
        new_stream = function ()
          return {
            write_headers = function (_, headers, end_stream)
              last_headers = headers
              last_request.end_stream = end_stream
              return true
            end,
            write_body_from_string = function (_, body)
              last_request.body = body
              return true
            end,
            get_headers = function ()
              return {
                get = function (_, name)
                  if name == ':status' then
                    return '200'
                  end
                  return nil
                end
              }
            end,
            get_body_as_string = function ()
              return response_body
            end
          }
        end
      }
    end
  }
end

package.preload['http.headers'] = function ()
  return {
    new = function ()
      return {
        fields = {},
        append = function (self, name, value)
          self.fields[name] = value
        end
      }
    end
  }
end

package.preload['http.util'] = function ()
  return {
    dict_to_query = function (query)
      local parts = {}
      for key, value in pairs(query) do
        parts[#parts + 1] = tostring(key) .. '=' .. tostring(value)
      end
      table.sort(parts)
      return table.concat(parts, '&')
    end
  }
end

package.preload['cjson.safe'] = function ()
  return {
    decode = function (body)
      if body == '{"ok":true}' then
        return { ok = true }
      end
      return nil, 'invalid JSON'
    end,
    encode = function (value)
      if type(value) ~= 'table' then
        return nil, 'value should be a table'
      end
      return '{}'
    end
  }
end

package.preload['basexx'] = function ()
  return {
    to_base64 = function (value)
      return 'base64:' .. value
    end
  }
end

local Docker = require 'code.docker'

local function test(name, fn)
  fn()
  tests_run = tests_run + 1
  io.write(string.format('ok - %s\n', name))
end

test('constructor forms', function ()
  local a = Docker:new('host', '/socket', 'v1.44')
  local b = Docker.new('host', '/socket', 'v1.44')
  local c = Docker('host', '/socket', 'v1.44')

  assert_equal(a.host, 'host', 'Docker:new host')
  assert_equal(a.path, '/socket', 'Docker:new path')
  assert_equal(a.version, 'v1.44', 'Docker:new version')
  assert_equal(b.host, 'host', 'Docker.new host')
  assert_equal(b.path, '/socket', 'Docker.new path')
  assert_equal(b.version, 'v1.44', 'Docker.new version')
  assert_equal(c.host, 'host', 'Docker() host')
  assert_equal(c.path, '/socket', 'Docker() path')
  assert_equal(c.version, 'v1.44', 'Docker() version')
end)

test('default constructor', function ()
  local docker = Docker:new()
  assert_equal(docker.host, 'localhost', 'default host')
  assert_equal(docker.path, '/var/run/docker.sock', 'default path')
  assert_equal(docker.version, 'v1.40', 'default version')
  assert_equal(docker:validate(), true, 'default validation')
end)

test('GET request path and JSON response', function ()
  local docker = Docker:new('localhost', '/var/run/docker.sock', 'v1.44')
  response_body = '{"ok":true}'
  local response, err = docker:custom('GET', '/containers/json', { all = 'true' })

  assert_equal(err, nil, 'GET error')
  assert_equal(response.status, 200, 'GET status')
  assert_equal(response.body.ok, true, 'GET decoded body')
  assert_equal(last_headers.fields[':method'], 'GET', 'GET method')
  assert_equal(
    last_headers.fields[':path'],
    '/v1.44/containers/json?all=true',
    'GET path'
  )
  assert_equal(last_request.end_stream, true, 'GET end_stream')
end)

test('POST request body', function ()
  local docker = Docker:new()
  response_body = '{"ok":true}'
  local response, err = docker:create_container({ name = 'test' }, { Image = 'alpine' })

  assert_equal(err, nil, 'POST error')
  assert_equal(response.status, 200, 'POST status')
  assert_equal(last_headers.fields[':method'], 'POST', 'POST method')
  assert_equal(last_headers.fields['content-type'], 'application/json', 'POST content type')
  assert_equal(last_headers.fields['content-length'], '2', 'POST content length')
  assert_equal(last_request.body, '{}', 'POST body')
  assert_equal(last_request.end_stream, false, 'POST end_stream')
end)

test('registry authority header', function ()
  local docker = Docker:new()
  response_body = '{"ok":true}'
  local response, err = docker:create_image(
    { fromImage = 'alpine' },
    { username = 'test', password = 'secret', serveraddress = 'registry.test' }
  )

  assert_equal(err, nil, 'authority error')
  assert_equal(response.status, 200, 'authority status')
  assert_equal(
    last_headers.fields['X-Registry-Auth'],
    'base64:{}',
    'registry authority header'
  )
end)

test('plain text response', function ()
  local docker = Docker:new()
  response_body = 'OK'
  local response, err = docker:ping_server()

  assert_equal(err, nil, 'plain text error')
  assert_equal(response.status, 200, 'plain text status')
  assert_equal(response.body, 'OK', 'plain text body')
end)

test('entity endpoint path', function ()
  local docker = Docker:new()
  response_body = '{}'
  docker:remove_container('test-container')
  assert_equal(
    last_headers.fields[':path'],
    '/v1.40/containers/test-container',
    'entity endpoint path'
  )
  assert_equal(last_headers.fields[':method'], 'DELETE', 'entity endpoint method')
end)

test('missing endpoint', function ()
  local docker = Docker:new()
  local response, err = docker:custom('GET', nil)
  assert_equal(response, nil, 'missing endpoint response')
  assert_equal(err, 'endpoint not defined', 'missing endpoint error')
end)

print(string.format('1..%d', tests_run))
