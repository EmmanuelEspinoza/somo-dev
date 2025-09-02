terraform {
  backend "gcs" {
    bucket = "terraform-backend-wayak-system"
    prefix = "casalumbre-prd"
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

/* --------------------------- Casa Lumbre - Prod --------------------------- */
resource "google_project" "casalumbre_prd" {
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
  depends_on = [google_project.casalumbre_prd]
}

/* ------------------------------ Load Balancer ----------------------------- */
resource "google_compute_url_map" "cloud_run_url_map" {
  name            = "cloud-run-url-map"
  default_service = module.java_service.google_compute_backend_service_id

  host_rule {
    hosts        = ["*"]
    path_matcher = "path-matcher-1"
  }

  path_matcher {
    name            = "path-matcher-1"
    default_service = module.java_service.google_compute_backend_service_id

    path_rule {
      paths   = ["/api/chat/*", "/api/agents/*", "/healthcheck", "/api/ontology/*"]
      service = module.python_service.google_compute_backend_service_id
    }
    path_rule {
      paths   = ["/api/reports/*"]
      service = module.casa_lumbre_service.google_compute_backend_service_id
    }
  }
}

/* ---------------------------------- Utils --------------------------------- */
module "utils" {
  source = "../../modules/utils"
}

/* ----------------------------- Python Service ----------------------------- */
module "python_service" {
  source                         = "../../modules/cloud_run"
  image                          = "europe-west2-docker.pkg.dev/artifact-registry-wayak-system/wayak-system/wayak-whitelabel-python"
  image_tag                      = var.wayak_whitelabel_python_tag
  service_name                   = "wayak-whitelabel-python"
  port                           = 8000
  location                       = var.location
  all_users_ingress_tag_value_id = module.infrastructure.all_users_ingress_tag_value_id
  vpc_access_connector_id        = module.infrastructure.vpc_access_connector_id
  project_id                     = google_project.casalumbre_prd.project_id
  secret_names                   = module.utils.wayak_whitelabel_python_secrets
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
  depends_on = [google_project.casalumbre_prd]
}

/* ------------------------------ Java Service ------------------------------ */
module "java_service" {
  source                         = "../../modules/cloud_run"
  image                          = "europe-west2-docker.pkg.dev/artifact-registry-wayak-system/wayak-system/wayak-whitelabel-java"
  image_tag                      = var.wayak_whitelabel_java_tag
  service_name                   = "wayak-whitelabel-java"
  port                           = 8000
  location                       = var.location
  all_users_ingress_tag_value_id = module.infrastructure.all_users_ingress_tag_value_id
  vpc_access_connector_id        = module.infrastructure.vpc_access_connector_id
  project_id                     = google_project.casalumbre_prd.project_id
  secret_names                   = module.utils.wayak_whitelabel_java_secrets
  probe = {
    failure_threshold     = 5
    initial_delay_seconds = 30
    timeout_seconds       = 15
    period_seconds        = 5
    path                  = "/actuator/health"
  }
  envs = {
    deployment_trigger = { value = var.deployment_trigger }
  }
  depends_on = [google_project.casalumbre_prd]
}

/* ----------------------------- Casa Lumbre Service ----------------------------- */
module "casa_lumbre_service" {
  source                         = "../../modules/cloud_run"
  image                          = "europe-west2-docker.pkg.dev/artifact-registry-wayak-system/wayak-system/casa-lumbre-python"
  image_tag                      = var.casa_lumbre_tag
  service_name                   = "casa-lumbre-python"
  port                           = 8000
  location                       = var.location
  all_users_ingress_tag_value_id = module.infrastructure.all_users_ingress_tag_value_id
  vpc_access_connector_id        = module.infrastructure.vpc_access_connector_id
  project_id                     = google_project.casalumbre_prd.project_id
  secret_names                   = module.utils.casa_lumbre_secrets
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
}