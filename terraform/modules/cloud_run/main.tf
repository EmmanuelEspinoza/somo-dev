data "google_project" "project" {
  project_id = var.project_id
}


/* -------------------------------------------------------------------------- */
/*                         Service Account Definition                         */
/* -------------------------------------------------------------------------- */
resource "google_service_account" "cloud_run_service_account" {
  project      = var.project_id
  account_id   = "sa-cr-${var.service_name}"
  display_name = "Cloud Run Service Account for ${var.service_name}"
}

output "sa" {
  value = google_service_account.cloud_run_service_account.email
}