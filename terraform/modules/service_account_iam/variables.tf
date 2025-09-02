variable "project" {
  type = string
}

variable "account_id" {
  type = string
}

variable "account_display_name" {
  type = string
}

variable "service_account_roles" {
  type    = list(string)
  default = [
    "roles/admin",
    ]
}