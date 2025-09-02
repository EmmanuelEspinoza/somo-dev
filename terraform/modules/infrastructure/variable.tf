variable "location" {
  type = string
}

variable "project_id" {
  type = string
}

variable "url_map_id" {
  type = string
}

variable "certificate_path" {
  type = string
  default = "../../.certs/fullchain.cer"
}

variable "certificate_key_path" {
  type = string
  default = "../../.certs/private.key"
}

variable "subnet_ip_range" {
  type = string
  default = "10.2.0.0/16"
}

variable "connector_ip_range" {
  type = string
  default = "10.3.0.0/28"
}