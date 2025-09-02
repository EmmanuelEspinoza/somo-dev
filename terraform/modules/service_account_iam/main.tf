resource "google_service_account" "sa" {
  account_id   = var.account_id
  display_name = var.account_display_name
}

resource "google_project_iam_member" "viewer" {
  for_each = toset(var.service_account_roles)

  project = var.project
  role    = each.key
  member  = "serviceAccount:${google_service_account.sa.email}"
}