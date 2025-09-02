resource "google_cloud_run_v2_service" "cloud_run_service" {
  name                = var.service_name
  location            = var.location
  deletion_protection = false
  ingress             = "INGRESS_TRAFFIC_INTERNAL_LOAD_BALANCER"

  depends_on = [google_project_iam_member.artifact_registry_access]
  timeouts {
    create = "5m"
    delete = "5m"
    update = "5m"
  }

  template {
    service_account = google_service_account.cloud_run_service_account.email
    containers {
      image = "${var.image}:${var.image_tag}"
      ports {
        container_port = var.port
      }
      resources {
        limits = {
          cpu    = var.resources.cpu
          memory = var.resources.memory
        }
      }
      # Env Secrets 
      dynamic "env" {
        for_each = toset(var.secret_names)

        content {
          name = upper(env.value)
          value_source {
            secret_key_ref {
              secret  = google_secret_manager_secret.secret[env.value].id
              version = "latest"
            }
          }
        }
      }
      # Env non-Secrets
      dynamic "env" {
        for_each = var.envs

        content {
          name  = upper(env.key)
          value = var.envs[env.key].value
        }
      }
      startup_probe {
        failure_threshold     = var.probe.failure_threshold
        initial_delay_seconds = var.probe.initial_delay_seconds
        timeout_seconds       = var.probe.timeout_seconds
        period_seconds        = var.probe.period_seconds

        http_get {
          path = var.probe.path
        }
      }

      liveness_probe {
        failure_threshold     = var.probe.failure_threshold
        initial_delay_seconds = var.probe.initial_delay_seconds
        timeout_seconds       = var.probe.timeout_seconds
        period_seconds        = var.probe.period_seconds

        http_get {
          path = var.probe.path
        }
      }
    }
    vpc_access {
      connector = var.vpc_access_connector_id
      egress    = "ALL_TRAFFIC"
    }

    scaling {
      min_instance_count = var.scaling.min_instance_count
      max_instance_count = var.scaling.max_instance_count
    }
  }
}

resource "google_compute_backend_service" "backend_service" {
  name                  = "${var.service_name}-backend-service"
  protocol              = "HTTP"
  load_balancing_scheme = "EXTERNAL"

  backend {
    group = google_compute_region_network_endpoint_group.neg.id
  }
}

resource "google_compute_region_network_endpoint_group" "neg" {
  name                  = "${var.service_name}-neg"
  network_endpoint_type = "SERVERLESS"
  region                = google_cloud_run_v2_service.cloud_run_service.location

  cloud_run {
    service = google_cloud_run_v2_service.cloud_run_service.name
  }
}

# Remove the CloudRun-level authentication form the cloud run service
# This should be fine as they are not public.
resource "google_cloud_run_service_iam_binding" "service_iam_binding" {
  depends_on = [google_tags_location_tag_binding.service_all_users_tags_binding]
  location   = google_cloud_run_v2_service.cloud_run_service.location
  service    = google_cloud_run_v2_service.cloud_run_service.name
  role       = "roles/run.invoker"
  members = [
    "allUsers"
  ]
}


# Assign the allUsers tag so that all users service iam binding can be done
# and the service can receive public requests without CloudRun-level authentication 
resource "google_tags_location_tag_binding" "service_all_users_tags_binding" {
  parent    = "//run.googleapis.com/projects/${data.google_project.project.number}/locations/${var.location}/services/${google_cloud_run_v2_service.cloud_run_service.name}"
  tag_value = var.all_users_ingress_tag_value_id
  location  = var.location
}

resource "google_project_iam_member" "artifact_registry_access" {
  project = var.artifact_registry_project_id
  role    = "roles/artifactregistry.reader"
  member  = "serviceAccount:service-${data.google_project.project.number}@serverless-robot-prod.iam.gserviceaccount.com"

}

resource "google_project_iam_member" "cloud_run_iam" {
  project = var.project_id
  role    = "roles/aiplatform.user"
  member  = "serviceAccount:${google_service_account.cloud_run_service_account.email}"
}
