variable "service_name" {
  type = string
}

variable "location" {
  type = string
}

variable "project_id" {
  type = string
}

variable "vpc_access_connector_id" {
  type = string
}

variable "all_users_ingress_tag_value_id" {
  type = string
}

variable "artifact_registry_project_id" {
  type = string
  default = "artifact-registry-wayak-system"
}

variable "secret_names" {
  type = list(string)
  default   = []
}

variable "envs" {
  type = map(object({
    value = string
  }))
  default = {}
}

variable "image" {
  type    = string
  default = "us-docker.pkg.dev/cloudrun/container/hello"
}

variable "image_tag" {
  type = string
  default = "latest"
}

variable "port" {
  type = number
}

variable "resources" {
  type = object({
    cpu    = string
    memory = string
  })
  default = {
    cpu    = "2"
    memory = "1024Mi"
  }
}

variable "probe" {
  type = object({
    path                  = string
    failure_threshold     = string
    initial_delay_seconds = string
    timeout_seconds       = string
    period_seconds        = string
  })
}

variable "scaling" {
  type = object({
    min_instance_count = number
    max_instance_count = number
  })
  default = {
    max_instance_count = 1
    min_instance_count = 1
  }

}