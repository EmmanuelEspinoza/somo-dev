terraform {
  backend "gcs" {
    bucket = "terraform-backend-wayak-system"
    prefix = "wayak-client-xignux-prd"
  }
  required_version = ">= 1.3"

  required_providers {
    google = ">= 6.0"
  }
}

provider "google" {
  project = var.project
  region  = var.location
}

/* --------------------------- Xignux - Production --------------------------- */
resource "google_project" "xignux_prd" {
  name            = var.project_name
  project_id      = var.project
  folder_id       = var.project_folder_id
  billing_account = var.billing_account_id
}

/* ----------------------------- Infrastructure ----------------------------- */
module "infrastructure" {
  source     = "../../modules/infrastructure"
  location   = var.location
  url_map_id = google_compute_url_map.cloud_run_url_map.id
  project_id = var.project
  depends_on = [google_project.xignux_prd]
}

/* ------------------------------ Load Balancer ----------------------------- */
resource "google_compute_url_map" "cloud_run_url_map" {
  name            = "cloud-run-url-map"
  default_service = module.xignux_service.google_compute_backend_service_id

  host_rule {
    hosts        = ["*"]
    path_matcher = "path-matcher-1"
  }

  path_matcher {
    name            = "path-matcher-1"
    default_service = module.xignux_service.google_compute_backend_service_id
  }
}

/* ---------------------------------- Utils --------------------------------- */
module "utils" {
  source = "../../modules/utils"
}

/* ----------------------------- Xignux Service ----------------------------- */
module "xignux_service" {
  source                         = "../../modules/cloud_run"
  image                          = "europe-west2-docker.pkg.dev/artifact-registry-wayak-system/wayak-system/xignux-innovation-python"
  image_tag                      = var.xignux_tag
  service_name                   = "xignux-innovation-python"
  port                           = 8000
  location                       = var.location
  all_users_ingress_tag_value_id = module.infrastructure.all_users_ingress_tag_value_id
  vpc_access_connector_id        = module.infrastructure.vpc_access_connector_id
  project_id                     = google_project.xignux_prd.project_id
  secret_names                   = module.utils.xignux_secrets
  probe = {
    failure_threshold     = 3
    initial_delay_seconds = 15
    timeout_seconds       = 15
    period_seconds        = 3
    path                  = "/healthcheck"
  }
  envs = {
    deployment_trigger = { value = var.deployment_trigger }
  }
  depends_on = [google_project.xignux_prd]
}
