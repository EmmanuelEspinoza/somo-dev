/* ------------------------------ Project-Wide ------------------------------ */
variable "project" {
  type = string
  default = "general-stg"
}

variable "project_name" {
  type = string
  default = "General - Staging"
}

variable "billing_account_id" {
  type = string
  default = "0135C1-97D02B-CB1DA2"
}

variable "location" {
  type = string
  default = "europe-west2"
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

variable "iqom_tariffs_tag" {
  type = string
}

variable "casa_lumbre_tag" {
  type = string
}

variable "secret_names_python" {
  type = list(string)
  default   = []
}

variable "secret_names_java" {
  type = list(string)
  default   = []
}

variable "deployment_trigger" {
  type = string
  default = "default"
}
