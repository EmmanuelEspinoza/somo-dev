resource "google_secret_manager_secret" "secret" {
  for_each  = toset(var.secret_names)
  secret_id = "${replace(var.service_name, "-", "_")}_${each.value}"
  replication {
    auto {}
  }
}

resource "google_secret_manager_secret_iam_member" "secret-access" {
  for_each = toset(var.secret_names)

  secret_id = google_secret_manager_secret.secret[each.key].id
  role      = "roles/secretmanager.secretAccessor"
  member    = "serviceAccount:${google_service_account.cloud_run_service_account.email}"
}