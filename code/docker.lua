local client = require 'http.client'
local headers = require 'http.headers'
local util = require 'http.util'

local cjson = require 'cjson.safe'
local basexx = require 'basexx'


local Docker = {}
Docker.__index = Docker


local function handle_response_body(body)
  if type(body) == 'string' then
    local res = cjson.decode(body)
    return res ~= nil and res or body
  end

  return nil
end


function Docker:validate()
  if type(self) ~= 'table' then
    return nil, "not a table"
  end

  if self.host == nil then
    return nil, "missing host"
  end

  if self.path == nil then
    return nil, "missing path"
  end

  if self.version == nil then
    return nil, "missing version"
  end

  return true
end


function Docker:perform_request(method, endpoint, query, authority, body)
  local instance_check, err, errn = self:validate()

  if instance_check == nil then
    return instance_check, err
  end

  if endpoint == nil then
    return nil, "endpoint not defined"
  end

  if type(endpoint) ~= 'string' then
    return nil, "endpoint should be a string"
  end

  local connection
  connection, err, errn = client.connect {
    host = self.host,
    path = self.path,
    version = 1.1,
    sendname = true,
    port = 80,
    tls = false
  }

  if connection == nil then
    return connection, err, errn
  end

  local stream = connection:new_stream()

  if stream == nil then
    return stream, err, errn
  end

  local h = headers.new()

  h:append(':method', method or 'GET')
  h:append(':authority', '')
  h:append(':path', string.format(
    '/%s%s%s',
    self.version,
    endpoint,
    type(query) == 'table' and '?' .. util.dict_to_query(query) or ''
  ))
  h:append('content-type', body and 'application/json' or 'text/plain')
  h:append('user-agent', 'lua-docker')

  if authority then
    local json_authority, encode_error = cjson.encode(authority)
    if json_authority == nil then
      return nil, encode_error, nil
    end
    h:append('X-Registry-Auth', basexx.to_base64(json_authority))
  end

  local encoded_body

  if body ~= nil then
    if type(body) == 'table' then
      local encode_error
      encoded_body, encode_error = cjson.encode(body)
      if encoded_body == nil then
        return nil, encode_error, nil
      end
    else
      encoded_body = tostring(body)
    end
    h:append('content-length', tostring(#encoded_body))
  end

  local ok
  ok, err, errn = stream:write_headers(h, body == nil)
  if ok == nil then
    return ok, err, errn
  end

  if body ~= nil then
    ok, err, errn = stream:write_body_from_string(encoded_body)
    if ok == nil then
      return ok, err, errn
    end
  end

  local response_headers
  response_headers, err, errn = stream:get_headers()
  if response_headers == nil then
    return response_headers, err, errn
  end

  local response_body
  response_body, err, errn = stream:get_body_as_string()
  if response_body == nil then
    return response_body, err, errn
  end

  return {
    body = handle_response_body(response_body),
    headers = response_headers,
    status = tonumber(response_headers:get(':status'))
  }
end


function Docker:custom(method, endpoint, query, authority, body)
  return self:perform_request(method, endpoint, query, authority, body)
end


function Docker:get_version()
  return self:perform_request('GET', '/version')
end

function Docker:list_containers(query)
  return self:perform_request('GET', '/containers/json', query)
end

function Docker:create_container(query, body)
  return self:perform_request('POST', '/containers/create', query, nil, body)
end

function Docker:update_container(name_or_id, body)
  return self:perform_request(
    'POST',
    string.format('/containers/%s/update', name_or_id),
    nil, nil, body
  )
end

function Docker:delete_stopped_containers(query)
  return self:perform_request('POST', '/containers/prune', query)
end

function Docker:list_images(query)
  return self:perform_request('GET', '/images/json', query)
end

function Docker:delete_builder_cache()
  return self:perform_request('POST', '/build/prune')
end

function Docker:create_image(query, auth, body)
  return self:perform_request('POST', '/images/create', query, auth, body)
end

function Docker:search_image(query)
  return self:perform_request('GET', '/images/search', query)
end

function Docker:delete_unused_images(query)
  return self:perform_request('POST', '/images/prune', query)
end

function Docker:create_image_from_container(query, body)
  return self:perform_request('POST', '/commit', query, nil, body)
end

function Docker:list_networks(query)
  return self:perform_request('GET', '/networks', query)
end

function Docker:create_network(body)
  return self:perform_request('POST', '/networks/create', nil, nil, body)
end

function Docker:delete_unused_networks(query)
  return self:perform_request('POST', '/networks/prune', query)
end

function Docker:list_volumes(query)
  return self:perform_request('GET', '/volumes', query)
end

function Docker:create_volume(body)
  return self:perform_request('POST', '/volumes/create', nil, nil, body)
end

function Docker:delete_unused_volumes(query)
  return self:perform_request('POST', '/volumes/prune', query)
end

function Docker:inspect_swarm()
  return self:perform_request('GET', '/swarm')
end

function Docker:initialize_swarm(body)
  return self:perform_request('POST', '/swarm/init', nil, nil, body)
end

function Docker:join_swarm(body)
  return self:perform_request('POST', '/swarm/join', nil, nil, body)
end

function Docker:leave_swarm(query)
  return self:perform_request('POST', '/swarm/leave', query)
end

function Docker:update_swarm(query, body)
  return self:perform_request('POST', '/swarm/update', query, nil, body)
end

function Docker:get_swarm_unlockkey()
  return self:perform_request('GET', '/swarm/unlockkey')
end

function Docker:unlock_swarm_manager(body)
  return self:perform_request('POST', '/swarm/unlock', nil, nil, body)
end

function Docker:list_nodes(query)
  return self:perform_request('GET', '/nodes', query)
end

function Docker:list_services(query)
  return self:perform_request('GET', '/services', query)
end

function Docker:create_service(auth, body)
  return self:perform_request('POST', '/services/create', nil, auth, body)
end

function Docker:list_tasks(query)
  return self:perform_request('GET', '/tasks', query)
end

function Docker:list_secrets(query)
  return self:perform_request('GET', '/secrets', query)
end

function Docker:create_secret(body)
  return self:perform_request('POST', '/secrets/create', nil, nil, body)
end

function Docker:list_configs(query)
  return self:perform_request('GET', '/configs', query)
end

function Docker:create_config(body)
  return self:perform_request('POST', '/configs/create', nil, nil, body)
end

function Docker:list_plugins(query)
  return self:perform_request('GET', '/plugins', query)
end

function Docker:get_plugin_privileges(query)
  return self:perform_request('GET', '/plugins/privileges', query)
end

function Docker:install_plugin(query, auth, body)
  return self:perform_request('POST', '/plugins/pull', query, auth, body)
end

function Docker:create_plugin(query, body)
  return self:perform_request('POST', '/plugins/create', query, nil, body)
end

function Docker:check_auth_config(body)
  return self:perform_request('POST', '/auth', nil, nil, body)
end

function Docker:get_system_info()
  return self:perform_request('GET', '/info')
end

function Docker:ping_server()
  return self:perform_request('GET', '/_ping')
end

function Docker:get_usage()
  return self:perform_request('GET', '/system/df')
end


local function add_entity_endpoints(endpoint_data, group)
  for name, endpoint in pairs(endpoint_data) do
    Docker[name] = function (self, name_or_id, query, authority, body)
      return self:perform_request(
        endpoint.method,
        string.format(
          '/%s/%s%s', group, name_or_id,
          endpoint.endpoint and ('/' .. endpoint.endpoint) or ''
        ),
        query,
        authority,
        body
      )
    end
  end
end

add_entity_endpoints({
  ['list_container_processes'] = { method = 'GET', endpoint = 'top' },
  ['inspect_container'] = { method = 'GET', endpoint = 'json' },
  ['get_container_logs'] = { method = 'GET', endpoint = 'logs' },
  ['get_container_fs_changes'] = { method = 'GET', endpoint = 'changes' },
  ['resize_container_tty'] = { method = 'POST', endpoint = 'resize' },
  ['start_container'] = { method = 'POST', endpoint = 'start' },
  ['stop_container'] = { method = 'POST', endpoint = 'stop' },
  ['restart_container'] = { method = 'POST', endpoint = 'restart' },
  ['kill_container'] = { method = 'POST', endpoint = 'kill' },
  ['rename_container'] = { method = 'POST', endpoint = 'rename' },
  ['pause_container'] = { method = 'POST', endpoint = 'pause' },
  ['resume_container'] = { method = 'POST', endpoint = 'unpause' },
  ['wait_for_container'] = { method = 'POST', endpoint = 'wait' },
  ['remove_container'] = { method = 'DELETE' },
  ['get_container_resource_info'] = { method = 'HEAD', endpoint = 'archive' },
  ['get_container_resource_archive'] = { method = 'GET', endpoint = 'archive' },
  ['create_exec_instance'] = { method = 'POST', endpoint = 'exec' },
}, 'containers')

add_entity_endpoints({
  ['inspect_image'] = { method = 'GET', endpoint = 'json' },
  ['get_image_history'] = { method = 'GET', endpoint = 'history' },
  ['push_image'] = { method = 'POST', endpoint = 'push' },
  ['tag_image'] = { method = 'POST', endpoint = 'tag' },
  ['remove_image'] = { method = 'DELETE' },
}, 'images')

add_entity_endpoints({
  ['inspect_network'] = { method = 'GET' },
  ['remove_network'] = { method = 'DELETE' },
  ['connect_container_to_network'] = { method = 'POST', endpoint = 'connect' },
  ['disconnect_container_from_network'] = { method = 'POST', endpoint = 'disconnect' },
}, 'networks')

add_entity_endpoints({
  ['inspect_volume'] = { method = 'GET' },
  ['remove_volume'] = { method = 'DELETE' },
}, 'volumes')

add_entity_endpoints({
  ['start_exec_instance'] = { method = 'POST', endpoint = 'start' },
  ['resize_exec_instance'] = { method = 'POST', endpoint = 'resize' },
  ['inspect_exec_instance'] = { method = 'GET', endpoint = 'json' },
}, 'exec')

add_entity_endpoints({
  ['inspect_node'] = { method = 'GET' },
  ['delete_node'] = { method = 'DELETE' },
  ['update_node'] = { method = 'POST', endpoint = 'update' },
}, 'nodes')

add_entity_endpoints({
  ['inspect_service'] = { method = 'GET' },
  ['delete_service'] = { method = 'DELETE' },
  ['update_service'] = { method = 'POST', endpoint = 'update' },
  ['get_service_logs'] = { method = 'GET', endpoint = 'logs' },
}, 'services')

add_entity_endpoints({
  ['inspect_task'] = { method = 'GET' },
}, 'tasks')

add_entity_endpoints({
  ['inspect_secret'] = { method = 'GET' },
  ['delete_secret'] = { method = 'DELETE' },
  ['update_secret'] = { method = 'POST', endpoint = 'update' },
}, 'secrets')

add_entity_endpoints({
  ['inspect_config'] = { method = 'GET' },
  ['delete_config'] = { method = 'DELETE' },
  ['update_config'] = { method = 'POST', endpoint = 'update' },
}, 'configs')

add_entity_endpoints({
  ['inspect_plugin'] = { method = 'GET', endpoint = 'json' },
  ['remove_plugin'] = { method = 'DELETE' },
  ['enable_plugin'] = { method = 'POST', endpoint = 'enable' },
  ['disable_plugin'] = { method = 'POST', endpoint = 'disable' },
  ['upgrade_plugin'] = { method = 'POST', endpoint = 'upgrade' },
  ['push_plugin'] = { method = 'POST', endpoint = 'push' },
  ['configure_plugin'] = { method = 'POST', endpoint = 'set' },
}, 'plugins')

add_entity_endpoints({
  ['get_registry_image_info'] = { method = 'GET', endpoint = 'json' },
}, 'distribution')


function Docker:new(host, path, version)
  -- Supports both Docker:new(...) and Docker.new(...) for compatibility.
  if self ~= Docker then
    version = path
    path = host
    host = self
  end

  local instance = setmetatable({
    host = host or 'localhost',
    path = path or '/var/run/docker.sock',
    version = version or 'v1.40'
  }, Docker)

  return instance
end

Docker.new = Docker.new

setmetatable(Docker, {
  __call = function (_, host, path, version)
    return Docker:new(host, path, version)
  end
})

return Docker
