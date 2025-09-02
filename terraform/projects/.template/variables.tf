/* ------------------------------ Project-Wide ------------------------------ */
variable "project" {
  type = string
  default = "<update_value>"
}

variable "project_name" {
  type = string
  default = "<update_value>"
}

variable "billing_account_id" {
  type = string
  default = "<update_value>"
}

variable "location" {
  type = string
  default = "<update_value>"
}

variable "project_folder_id" {
  type = string
  default = "<update_value>"
}

variable "wayak_whitelabel_java_tag" {
  type = string
}

variable "wayak_whitelabel_python_tag" {
  type = string
}

variable "deployment_trigger" {
  type    = string
  default = "default"
}
