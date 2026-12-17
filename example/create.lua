--[[

  This example demonstrates how to create a Docker image and container using the Docker module.
  It pulls the 'alpine:latest' image from Docker Hub, creates a container named 'test-container',
  and runs a simple command inside the container. After execution, it removes both the container
  and the image from Docker.

]]--

-- Import the Docker module
local Docker = require 'code.docker'

-- Create a new Docker instance
local d = Docker:new('localhost', '/var/run/docker.sock', 'v1.40')
local image_name = 'alpine:latest'
local container_name = 'test-container'
local volume_name = 'test-volume'

-- Pull the Docker image from Docker Hub
local image_response, image_error = d:create_image({
  fromImage = image_name
})

-- Check if the image was pulled successfully
if not image_response then
  error(image_error or string.format('Pulling %s from Docker Hub failed', image_name))
end

-- Check if the image pull response indicates an error
if image_response.status >= 400 then
  error(string.format('Error Status %d from %s', image_response.status, image_name))
end

-- Create a new container using the pulled image
local container_response, container_error = d:create_container({
  name = container_name
}, {
  Image = image_name,
  Cmd = { 'echo', 'hello human' }
})

-- Check if the container was created successfully
if not container_response then
  error(container_error or string.format('Failed creating %s', container_name))
end

-- Check if the container creation response indicates an error
if container_response.status >= 400 then
  error(string.format('Response %d from %s', container_response.status, container_name))
end

-- Create Volume
local volume_response, volume_error = d:create_volume({
  Name = volume_name,
  Status = 'available'
})

if not volume_response then
  error(volume_error or string.format('Failed creating %s', volume_name))
end

if volume_response.status >= 400 then
  error(string.format('Response %d from %s', volume_response.status, volume_name))
end

-- Print creation messages
print(string.format('+ %s to Docker', image_name))
print(string.format('+ %s to Docker', container_name))
print(string.format('+ %s to Docker', volume_name))

-- Format and print the responses using the format module
local format = require 'example.format'

format.format_container(container_response.body)
format.format_volume(volume_response.body)
format.format_image(image_response.body)

-- Remove the container and image after the example is done
d:remove_container(container_name)
d:remove_image(image_name)
d:remove_volume(volume_name)

-- Print removal messages
print(string.format('- %s from Docker', image_name))
print(string.format('- %s from Docker', container_name))
print(string.format('- %s from Docker', volume_name))