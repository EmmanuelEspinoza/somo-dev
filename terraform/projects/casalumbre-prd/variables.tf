/* ------------------------------ Project-Wide ------------------------------ */
variable "project" {
  type = string
  default = "casalumbre-wayak-prd"
}

variable "project_name" {
  type = string
  default = "Casa Lumbre - Production"
}

variable "billing_account_id" {
  type = string
  default = "0135C1-97D02B-CB1DA2"
}

variable "location" {
  type = string
  default = "us-south1"
}

variable "project_folder_id" {
  type = string
  default = "154325051062"
}

variable "wayak_whitelabel_java_tag" {
  type = string
}

variable "wayak_whitelabel_python_tag" {
  type = string
}

variable "casa_lumbre_tag" {
  type = string
}

variable "deployment_trigger" {
  type    = string
  default = "default"
}