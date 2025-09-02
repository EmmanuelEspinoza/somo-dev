variable "location" {
  type = string
}

variable "project" {
  type = string
}

variable "vpc_id" {
  type = string
}

variable "vpn_name" {
  type = string
}

variable "peer_vpn_ip" {
type = string
}

# variable "peer_vpn_subnet_mask" {
#   type = string
#   default = 24
# }

variable "peer_subnet_range" {
  type = string
}

variable "peer_subnet_range_two" {
  type = string
}

variable "shared_secret" {
  type = string
  sensitive = true
}

# variable "on_premise_gateway_ip" {
#   type = string
# }

# variable "pre_shared_key" {
#   type      = string
#   sensitive = true
# }
