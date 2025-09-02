terraform {
  backend "gcs" {
    bucket = "terraform-backend-wayak-system"
    prefix = "acb-prd"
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

data "google_project" "project" {
  project_id = var.project
}

/* ---------------------------------- Utils --------------------------------- */
module "utils" {
  source = "../../modules/utils"
}


/* --------------------------- ACB - Production --------------------------- */
resource "google_project" "acb_prd" {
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
  subnet_ip_range = "10.4.0.0/16"
  connector_ip_range = "10.6.0.0/28"
}

module "tempe_vpn" {
  source = "../../modules/vpn"
  project = var.project
  location = var.location
  vpc_id = module.infrastructure.vpc_id
  peer_vpn_ip = "63.239.217.2"
  peer_subnet_range = "10.5.18.0/24"
  peer_subnet_range_two = "10.5.19.0/24"
  shared_secret = var.vpn_pre_shared_key
  vpn_name = "tempe-vpn"
}

module "memphis_vpn" {
  source = "../../modules/vpn"
  project = var.project
  location = var.location
  vpc_id = module.infrastructure.vpc_id
  peer_vpn_ip = "173.226.4.196"
  peer_subnet_range = "10.30.1.0/24"
  peer_subnet_range_two = "10.30.4.0/24"
  shared_secret = var.vpn_pre_shared_key
  vpn_name = "memphis-vpn"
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
      paths   = ["/api/acb/*"]
      service = module.acb_service.google_compute_backend_service_id
    }

    path_rule {
      paths   = ["/acb/external/*"]
      service = module.acb_analytics_python_service.google_compute_backend_service_id
    }
  }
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
  project_id                     = data.google_project.project.project_id
  secret_names                   = module.utils.wayak_whitelabel_java_secrets
  probe = {
    failure_threshold     = 5
    initial_delay_seconds = 30
    timeout_seconds       = 15
    period_seconds        = 5
    path                  = "/actuator/health"
  }
  resources = {
    cpu     = "4"
    memory  = "4096Mi"
  }
  envs = {
    acb_project_id     = { value = var.project }
    deployment_trigger = { value = var.deployment_trigger }
  }

}

/* ---------------------------- ACB Java Service ---------------------------- */
module "acb_service" {
  source                         = "../../modules/cloud_run"
  image                          = "europe-west2-docker.pkg.dev/artifact-registry-wayak-system/wayak-system/wayak-acb"
  image_tag                      = var.wayak_acb_tag
  service_name                   = "wayak-acb"
  port                           = 9000
  location                       = var.location
  all_users_ingress_tag_value_id = module.infrastructure.all_users_ingress_tag_value_id
  vpc_access_connector_id        = module.infrastructure.vpc_access_connector_id
  project_id                     = data.google_project.project.project_id
  secret_names                   = module.utils.wayak_whitelabel_acb_secrets
  resources = {
    cpu     = "4"
    memory  = "4096Mi"
  }
  probe = {
    failure_threshold     = 5
    initial_delay_seconds = 30
    timeout_seconds       = 15
    period_seconds        = 5
    path                  = "/actuator/health"
  }
  envs = {
    acb_wayak_service_url = { value = "https://wayak-whitelabel-java-${data.google_project.project.number}.${var.location}.run.app" }
    deployment_trigger    = { value = var.deployment_trigger }
  }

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
  project_id                     = data.google_project.project.project_id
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
}


/* ----------------------------- ACB Analytics Python Service ----------------------------- */
module "acb_analytics_python_service" {
  source                         = "../../modules/cloud_run"
  image                          = "europe-west2-docker.pkg.dev/artifact-registry-wayak-system/wayak-system/acb-analytics-python"
  image_tag                      = var.wayak_acb_analytics_tag
  service_name                   = "acb-analytics-python"
  port                           = 8000
  location                       = var.location
  all_users_ingress_tag_value_id = module.infrastructure.all_users_ingress_tag_value_id
  vpc_access_connector_id        = module.infrastructure.vpc_access_connector_id
  project_id                     = data.google_project.project.project_id
  secret_names                   = module.utils.acb_analytics_secrets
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