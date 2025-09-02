# Disable Domain restricted sharing on CloudRun instances with allUsersIngress=True tag
# In order to make them public
# resource "google_org_policy_policy" "enable_all_users_ingress_on_cloud_run" {
#   name     = "organizations/${data.google_organization.org.org_id}/policies/iam.allowedPolicyMemberDomains"
#   parent   = "organizations/${data.google_organization.org.org_id}"
#   provider = google.google_user_project_override
#   spec {
#     rules {
#       values {
#         allowed_values = ["${data.google_organization.org.directory_customer_id}"]
#       }
#     }
#     rules {
#       allow_all = "TRUE"
#       condition {
#         expression = "resource.matchTag(\"${data.google_organization.org.org_id}/allUsersIngress\", \"True\")"
#         title      = "allowAllUsersIngress"
#       }
#     }
#   }
# }

# Disable Domain restricted sharing on CloudRun instances with allUsersIngress=True tag
# In order to make them public
# resource "google_org_policy_policy" "enable_all_users_ingress_on_cloud_run" {
#   name   = "projects/${data.google_project.project.project_id}/policies/iam.allowedPolicyMemberDomains"
#   parent = "projects/${data.google_project.project.project_id}"
#   spec {
#     rules {
#       values {
#         allowed_values = ["${data.google_organization.org.directory_customer_id}"]
#       }
#     }
#     rules {
#       allow_all = "TRUE"
#       condition {
#         expression = "resource.matchTag(\"${data.google_project.project.project_id}/allUsersIngress\", \"True\")"
#         title      = "allowAllUsersIngress"
#       }
#     }
#   }
# }


# Prevent disabling Domain restricted sharing on CloudRun instances with 
# allUsersIngress=True tag that are also Public
# resource "google_org_policy_policy" "prevent_all_users_ingress_tag_with_unrestricted_ingress_on_cloud_run" {
#   name = "organizations/${data.google_organization.org.org_id}/policies/run.allowedIngress"
#   parent = "organizations/${data.google_organization.org.org_id}"
#   spec {
#     inherit_from_parent = "true"
#     rules {
#       values {
#         denied_values = [ "all" ]
#       }
#       condition {
#         expression = "resource.matchTag(\"ORGANIZATION_ID/allUsersIngress\", \"True\")"
#         title = "allowAllUsersIngress"
#       }
#     }
#   }
# }

