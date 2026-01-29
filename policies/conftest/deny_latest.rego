package main

# Deny container images that use the :latest tag
deny[msg] {
  input.kind == "Deployment"
  some i
  c := input.spec.template.spec.containers[i]
  endswith(c.image, ":latest")
  msg = sprintf("container %s uses :latest image (%s)", [c.name, c.image])
}
