/* ---------------------------- Artifact Registry --------------------------- */
resource "google_project" "artifact_registry" {
  name            = "Artifact Registry Wayak System"
  project_id      = "artifact-registry-wayak-system"
  folder_id       = google_folder.wayak_projects.name
  billing_account = var.billing_account_id
}

resource "google_project_service" "artefact_registry" {
  service = "artifactregistry.googleapis.com"
  project = google_project.artifact_registry.id

  disable_on_destroy = false
}

resource "google_artifact_registry_repository" "wayak" {
  location      = var.location
  repository_id = "wayak-system"
  description   = "Docker Registry for all Wayak images"
  format        = "DOCKER"
  project       = google_project.artifact_registry.project_id

  depends_on = [google_project_service.artefact_registry]

  docker_config {
    immutable_tags = false
  }
}

