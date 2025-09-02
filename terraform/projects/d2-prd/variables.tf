/* ------------------------------ Project-Wide ------------------------------ */
variable "project" {
  type = string
  default = "d2-prd"
}

variable "project_name" {
  type = string
  default = "Diligence Square - Production"
}

variable "billing_account_id" {
  type = string
  default = "0135C1-97D02B-CB1DA2"
}

variable "location" {
  type = string
  default = "us-central1"
}

variable "project_folder_id" {
  type = string
  default = "154325051062"
}

variable "deployment_trigger" {
  type    = string
  default = "default"
}
