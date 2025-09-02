/* -------------------------------------------------------------------------- */
/*                                  Terraform                                 */
/* -------------------------------------------------------------------------- */
resource "google_service_account" "terraform_service_account" {
  account_id   = "service-account-terraform"
  display_name = "Service Account Used for Terraform Operations"
  project      = var.project
}

/* ------------------------- Attach necessary roles ------------------------- */
resource "google_folder_iam_member" "terraform_sa_folder_membership_admin" {
  folder = "folders/${google_folder.wayak_projects.folder_id}"
  role   = "roles/admin"
  member = "serviceAccount:${google_service_account.terraform_service_account.email}"
}
resource "google_folder_iam_member" "terraform_sa_folder_membership_owner" {
  folder = "folders/${google_folder.wayak_projects.folder_id}"
  role   = "roles/owner"
  member = "serviceAccount:${google_service_account.terraform_service_account.email}"
}
resource "google_project_iam_member" "terraform_sa_folder_membership_service_usage_admin1" {
  project = "projects/${var.project}"
  role    = "roles/admin"
  member  = "serviceAccount:${google_service_account.terraform_service_account.email}"
}
resource "google_project_iam_member" "terraform_sa_folder_membership_service_usage_consumer1" {
  project = "projects/${var.project}"
  role    = "roles/owner"
  member  = "serviceAccount:${google_service_account.terraform_service_account.email}"
}
resource "google_folder_iam_member" "terraform_sa_folder_membership_project_creator" {
  folder = "folders/${google_folder.wayak_projects.folder_id}"
  role    = "roles/resourcemanager.projectCreator"
  member = "serviceAccount:${google_service_account.terraform_service_account.email}"
}

/* ------------------------ Enable necessary services ----------------------- */
resource "google_project_service" "service" {
  for_each = toset([
    "cloudresourcemanager.googleapis.com", # Resource Manager
    "orgpolicy.googleapis.com",            # Organisation Policy
    "iamcredentials.googleapis.com",       # IAM
    "iam.googleapis.com",                  # IAM
    "serviceusage.googleapis.com",         # Service Usage
    "cloudbilling.googleapis.com",         # Cloud Billing
    "certificatemanager.googleapis.com",   # Certificate Manager
    "monitoring.googleapis.com",           # Project Monitoring
  ])
  service = each.key
  project = var.project

  disable_on_destroy = false
}

/* ------ Make sure it is possible to retrieve the service account keys ----- */
resource "google_org_policy_policy" "disable_service_account_key_creation" {
  parent   = "projects/${var.project}"
  name     = "projects/${var.project}/policies/iam.disableServiceAccountKeyCreation"
  provider = google.google_user_project_override

  spec {
    rules {
      enforce = "FALSE"
    }
  }
}


/* -------------------------------------------------------------------------- */
/*                              Artifact Registry                             */
/* -------------------------------------------------------------------------- */
resource "google_service_account" "artifact_registry_service_account" {
  account_id   = "artifact-registry-sa"
  display_name = "Service Account Used for Pushing Docker Images"
  project      = var.project
}

/* ------------------------- Attach necessary roles ------------------------- */
resource "google_project_iam_member" "docker_image_pusher" {
  project = "projects/${google_project.artifact_registry.project_id}"
  role    = "roles/artifactregistry.writer"
  member  = "serviceAccount:${google_service_account.artifact_registry_service_account.email}"
}


/* -------------------------------------------------------------------------- */
/*                                  New Relic                                 */
/* -------------------------------------------------------------------------- */
resource "google_service_account" "new_relic_service_account" {
  account_id   = "new-relic-service-account"
  display_name = "Service Account Used for New Relic Monitoring"
  project      = var.project
}

/* ------------------------- Attach necessary roles ------------------------- */
resource "google_folder_iam_member" "new_relic_sa_folder_membership_admin" {
  folder = "folders/${google_folder.wayak_projects.folder_id}"
  role   = "roles/viewer"
  member = "serviceAccount:${google_service_account.new_relic_service_account.email}"
}
resource "google_folder_iam_member" "new_relic_sa_folder_membership_owner" {
  folder = "folders/${google_folder.wayak_projects.folder_id}"
  role   = "roles/serviceusage.serviceUsageConsumer"
  member = "serviceAccount:${google_service_account.new_relic_service_account.email}"
}
resource "google_project_iam_member" "new_relic_sa_folder_membership_service_usage_admin1" {
  project = "projects/${var.project}"
  role    = "roles/viewer"
  member  = "serviceAccount:${google_service_account.new_relic_service_account.email}"
}
resource "google_project_iam_member" "new_relic_sa_folder_membership_service_usage_consumer1" {
  project = "projects/${var.project}"
  role    = "roles/serviceusage.serviceUsageConsumer"
  member  = "serviceAccount:${google_service_account.new_relic_service_account.email}"
}
