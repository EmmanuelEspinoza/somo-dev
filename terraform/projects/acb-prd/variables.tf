/* ------------------------------ Project-Wide ------------------------------ */
variable "project" {
  type    = string
  default = "acb-prd"
}

variable "project_name" {
  type    = string
  default = "ACB - Production"
}

variable "billing_account_id" {
  type    = string
  default = "0135C1-97D02B-CB1DA2"
}

variable "location" {
  type    = string
  default = "us-central1"
}

variable "project_folder_id" {
  type    = string
  default = "154325051062"
}

variable "wayak_whitelabel_java_tag" {
  type = string
}

variable "wayak_whitelabel_python_tag" {
  type = string
}

variable "wayak_acb_analytics_tag" {
  type = string
}

variable "wayak_acb_tag" {
  type = string
}

variable "deployment_trigger" {
  type    = string
  default = "default"
}

variable "vpn_pre_shared_key" {
  type = string
}