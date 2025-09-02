resource "google_tags_tag_key" "all_users_ingress_tag_key" {
  parent      = "projects/${var.project_id}"
  short_name  = "allUsersIngress"
  description = "Applicable when setting if allUsers are enabled for internal Cloud Run services"
}

resource "google_tags_tag_value" "all_users_ingress_tag_value" {
  parent      = google_tags_tag_key.all_users_ingress_tag_key.id
  short_name  = "True"
  description = "Allow for allUsers for internal Cloud Run services"
}