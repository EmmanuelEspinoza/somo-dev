# Wayak Infrastructure 
This project is responsible for managing the cloud infrastructure of Wayak and for deploying any changes to the code.

## Setting up the Organisation
1. Authenticate using a personal account
1. Set the backend in `/terraform/organisation/main.tf` as local
1. Set the corresponding variables in the `terraform.tfvars`
1. Create a certificate for the `api.wayak.io`, `*.api.wayak.io`, `wayak.io`, and `*.wayak.io` domains. You can use [acme.sh](https://github.com/acmesh-official/acme.sh) and follow its instructions for this: `acme.sh --issue --dns -d api.wayak.io -d '*.api.wayak.io' -d wayak.io -d '*.wayak.io' --yes-I-know-dns-manual-mode-enough-go-ahead-please`
1. Copy the fullchain into `terraform/.certs/fullchain.cer` and the certificate key into `terraform/.certs/privte.key` and assign permissions to them so that terraform can write it (usually `sudo chmod a+r <file_name>`)
1. `terraform init`
1. `terraform apply`
1. Once successfully applied, change the backend to Google Cloud Storage as defined by the apply. Note that the CLI version must be the same. (TODO: Specify needed values in the output)
1. `terraform init -migrate-state`
1. `terraform apply`
1. Set up the GitHub secrets in the infra repo to be able to run everything using GitHub Actions
    1. `SSL_CERTIFICATE`: Copy over the contents of the `fullchain.cer`
    1. `SSL_CERTIFICATE_KEY`: Copy over the contents of the `private.key`
    1. `GCP_TERRAFORM_SA_KEY`: Create and copy a key under the `wayak-system-bootstrap` project IAM > Service Accounts > service-account-terraform@wayak-system-bootstrap.iam.gserviceaccount.com > keys. This is used for running terraform.
    1. `GCP_ARTIFACT_REGISTRY_SA_KEY`: Create and copy a key under the `wayak-system-bootstrap` project IAM > Service Accounts > artifact-registry-sa@wayak-system-bootstrap.iam.gserviceaccount.com > keys. This is used for pushing new docker images the the Artifact Registry.
    1. `GH_ROMA_DEPLOYMENT_TOKEN`: Create a github access token with adequate permissions to allow GH actions in other repositories to trigger this workflow, as described in the [GH REST docs](https://docs.github.com/en/rest/repos/repos?apiVersion=2022-11-28#create-a-repository-dispatch-event)
1. Java (wayak-ai-backend-java), Python (wayak-ai-whitelabel), and acb (wayak-acb) repositories should be set up with github actions to push the image to the Artifact Registry and trigger the deployments, but for any new repositories that should push images:
    1. Add a new type to the `deploy_new_image.yml` action in this repository under `on` > `repository_dispatch` > `types` and adjust the steps accordingly
    1. Replicate and adjust the `build_gar_image.yml` from one of the three aforementioned existing projects as a starting point


## Setting up a new Project
This section assumes a Wayak General setup of one Java (wayak-ai-backend-java) and one Python (wayak-ai-whitelabel) Cloud Run instance. For anything else, please go through this to gain understanding and then make adjustments. The main differences will be in the Cloud Map and corresponding services. 

The infrastructure should be relatively the same. If any changes are needed to the modules in order to facilitate ne functionality or requirements, please update the modules themselves so that they remain backwards compatible without breaking changes wherever possible.
1. Copy the template project found in `terraform/projects/.template`
1. Adjust the `variables.tf` and replace all occurrences of `<update_value>`
1. Adjust the `main.tf` and replace all occurences of `<update_value>`. Make sure that `terrafrom` > `backend gcs` the prefix value is set as it is the prefix that will hold the terraform state for this project and needs to be unique across projects. Usually, this will be the same as the name of the project, but the value does not allow for variables to be used here.
1. Search the folder for any other `<update_value>` placeholders and replace them.
1. [TODO: Edit this step on next creation of a project and remove if not needed] If needed and project creation fails with corresponding error, apply the Domain Resource Sharing Policy specified in the `drs-policy.yaml` using `gcloud org-policies set-policy drs-policy.yaml` as per the instructions in this readme under the Cloud Run Auth section within the Corresponding Topics below. This should be implemented using terraform, but if not, make sure to do so.
1. When defining the services in `main.tf`, leave the `image` and `image_tag` values empty. This will spin up the cloud run instance using google's default image, and you will be able to fill in the secrets on the Secrets Manager without images failing
1. `terraform apply` from the project
1. Fill in the secrets on the GCP Secrets Manager
1. Enter the correct `image` and `image_tag` (you can use latest for the first run or check the tag in the artifact registry under the `artifact-registry-wayak-system` GCP project)
1. `terraform apply`
1. Update the tracking of the tags if the project is to add any new tags. The file `tags_version.json` is used to keep track of the active tags for each service among revisions. This file will initially be created by `update_tags.yml` GH action. If any new services are added that depend on other images or require a different tag to be kept track of, please adjust the github actions files accordingly.
1. Add the necessary lines to github actions. If the project is whitelabel, it will need only an update to the [`deploy_to_production.yml`](.github/workflows/deploy_to_production.yml) GH Action. In it, under `deploy_whitelabel` job, you will find the variables that need to be added - `strategy` > `matrix` > `include` > `tag-json-path` and `terraform-directory` that need to be added into the list. The first signals the path of the json file containing the tags of the newest image, while the latter is the directory where the terrafrom should be run from. In case it is a custom project, you will need to add both a staging and production GH Actions file depending on the needs.  

N.B. Due to some dependencies between terraform and GCP resources that could not be explicitly managed, If the terraform run fails, please first try re-applying it.


## Open Issues
  - [ ] Services taking longer to be enabled and race conditions forming
  - [ ] First deploy failing as Cloud Run does not have the image
  - [ ] Setting tagging policy through terraform
  - [ ] Initial project setup might need several re-runs as some dependencies cannot be modelled
  - [ ] The permissions on the terraform service account are currently admin. This should be tightened.

---

## Corresponding Topics
### Re-deploying a CloudRun instance
In order to run a workflow manually:
1. Go to the GitHub Actions page for the corresponding service and workflow
    1. [`deploy_to_staging.yml`](https://github.com/wayak-ventures/wayak-cloud-infrastructure/actions/workflows/deploy_to_staging.yml)
    1. [`deploy_to_production.yml`](https://github.com/wayak-ventures/wayak-cloud-infrastructure/actions/workflows/deploy_to_production.yml)
1. Open the `Run workflow` dropdown,
1. Select which service ou would like to deploy
1. Enter the string to force a new deployment for the corresponding selected service, which will be written to the `deployment_trigger` env variable of the corresponding services
1. Press `Run workflow`, 
1. If the workflow doesn't appear, refresh the page before re-running it.

It is worth noting that on the next push which triggers the manually ran workflow, the cloud run services will be changed regardless if they have any changes. This is since the env variable that triggers the manual change relies on a terraform variable that has a default value of `default`. So this would be equivalent of changing the env variable again. Although this does seem slightly undesired, for the reason of unexpected edge cases, it might be good to have the service run as a part of the broader workflow after a manual trigger.

### Deploying new images
When deploying new code in `wayak-ai-whitelabel`, `wayak-ai-backend-java`, and `wayak-acb` repositories, GH Actions will be triggered on code being pushed or merged into the main branch. This will build the image and push it into the GCP Artifact Registry. Straight after, it will trigger the [`deploy_new_image.yml`](https://github.com/wayak-ventures/wayak-cloud-infrastructure/actions/workflows/deploy_new_image.yml) action which will trigger the corresponding deployment to staging. 

### Deploying into production
In order to deploy into production, you need to trigger the [`deploy_to_production.yml`](https://github.com/wayak-ventures/wayak-cloud-infrastructure/actions/workflows/deploy_to_production.yml) action. On the `Run workflow` dropdown, select which service ou would like to deploy, after which the service will be deployed.

Keep in mind that as all whitelabel production services rely on the same staging instance, they are deployed all together.

### Certificate Life
Current certificates expire on **Nov 23, 2025** (renewed Aug 25, 2025). Next renewal should be started by **Oct 23, 2025** to allow 30-day buffer.

It is more convenient to follow the process from the beginning and issue new certificate to replace the old ones. The certificate renewal functionality of the mentioned `acme.sh` tool has been tested, but it was not successful. However, in the future, please feel free to follow the `acme.sh` tutorials to examine this alternative.

1. Use a trusted computer for this. There is no authentication involved, so it can be any machine.
1. Create a certificate for the `api.wayak.io`, `*.api.wayak.io`, `wayak.io`, and `*.wayak.io` domains. You can use [acme.sh](https://github.com/acmesh-official/acme.sh) and follow its instructions for manual certificate issuing as seen [here](https://github.com/acmesh-official/acme.sh?tab=readme-ov-file#9-use-dns-manual-mode). Once you are confident you are aware of the underlying documentation at a given point in time when you are extending the certificates, as this can change over time, you can issue the certificates. At the time of writing this would mean running the following command: `acme.sh --issue --dns -d api.wayak.io -d '*.api.wayak.io' -d wayak.io -d '*.wayak.io' --yes-I-know-dns-manual-mode-enough-go-ahead-please`
1. Follow the prompts on screen that will take you to edit the DNS records on the DNS register. Add the required TXT records to your DNS.
1. **CRITICAL**: Verify DNS propagation before proceeding. Wait 15-30 minutes and verify TXT records are visible globally:
   ```bash
   dig TXT _acme-challenge.api.wayak.io @8.8.8.8
   dig TXT _acme-challenge.wayak.io @8.8.8.8
   dig TXT _acme-challenge.api.wayak.io @1.1.1.1
   dig TXT _acme-challenge.wayak.io @1.1.1.1
   ```
   Ensure you can see all required TXT values from multiple DNS servers before continuing.
1. Run the followup command as instructed by acme.sh (typically `acme.sh --renew -d api.wayak.io -d '*.api.wayak.io' -d wayak.io -d '*.wayak.io' --yes-I-know-dns-manual-mode-enough-go-ahead-please --force`)
1. The output from the previous step will show the certificate locations. Please locate the certificates and make sure you can copy their content.
1. Copy the values under the Organisational Secrets Settings available [here](https://github.com/wayak-ventures/wayak-cloud-infrastructure/settings/secrets/actions#:~:text=4%20months%20ago-,Organization%20secrets,-Manage%20organization%20secrets)
   	1. `SSL_CERTIFICATE`: Copy over the contents of the `fullchain.cer`
   	1. `SSL_CERTIFICATE_KEY`: Copy over the contents of the `private.key`
1. **Test on staging first**: Deploy to staging environments before production:
   1. Go to [GitHub Actions](https://github.com/wayak-ventures/wayak-cloud-infrastructure/actions)
   1. Run "Deploy to staging" workflow with `deploy-whitelabel: true` (others false)
   1. Test staging endpoint: `curl -I https://general-stg.api.wayak.io/api/reports/dashboard-all-companies`
   1. Verify certificate with: `openssl s_client -connect general-stg.api.wayak.io:443 -servername general-stg.api.wayak.io 2>/dev/null | openssl x509 -noout -dates`
   1. Deploy remaining staging services (ACB, MRP, Xignux) and test each
1. **Deploy to production**: Once all staging services are verified, trigger the "Deploy to production" workflow for all production environments.
1. **Verify production certificates**: Test production endpoints and verify certificate expiration dates match the new certificates.
1. Delete the certificates from the machine.

In the future, this can be automated using GCP or another method of certificate creation.

### New Relic Setup
To get service account credentials for New Relic project monitoring, go to the `wayak-system-bootstrap` project's IAM & Admin section. Under the Service Accounts subsection you will find the `new-relic-service-account@wayak-system-bootstrap.iam.gserviceaccount.com` service account. You can find all the details about the account on there, and you can create and manage available keys directly in the console without having to do it through terraform. 

The current roles are as described on [New Relic's documentation page](https://docs.newrelic.com/docs/infrastructure/google-cloud-platform-integrations/get-started/connect-google-cloud-platform-services-new-relic/#reqs), and include viewer and include the generic `roles/viewer` and the `roles/serviceusage.serviceUsageConsumer` roles. Pay attention that the roles are applied to the bootstrap project and to the Wayak System folder, which allows all the projects underneath it to inherit these permissions. Depending on the use case, you might not see these permissions explicitly listed on the project. 

N.B. the account itself is managed through terraform and should not be altered outside of terraform. This includes roles as well. If you wish to update the roles, you can do so in the bootstrap terraform project file [`service_accounts.tf`](terraform/bootstrap/service_accounts.tf). 

### Cloud Run Auth
By default, the Cloud Run services require a Bearer token. This needs to be disabled using IAM permissions as described under the [Allow public access page](https://cloud.google.com/run/docs/authenticating/public#terraform) of the Cloud Run docs. 

However, this is not allowed due to the org level Domain Restricted Sharing which in essence restricts anyone without a wayak.io domain to access any services in the organisation. This would clash with the de facto `allow all` directive from the link above.

To solve it, a tag is assigned to the cloud run instances, and then the Domain Restricted Sharing is disabled for services only targeting that tag. This can be seen in [this blog/walkthrough by Google](https://cloud.google.com/blog/topics/developers-practitioners/how-create-public-cloud-run-services-when-domain-restricted-sharing-enforced).

An open issue is the policy setup using terraform. That should be possible to do using the code below. However, when trying to run it even with the `orgpolicy.googleapis.com` API enabled, it fails with the error message bellow the code.

```
resource "google_org_policy_policy" "enable_all_users_ingress_on_cloud_run" {
  name = "projects/${data.google_project.project.project_id}/policies/iam.allowedPolicyMemberDomains"
  parent = "projects/${data.google_project.project.project_id}"
  spec {
    rules {
      values {
        allowed_values = [ "${data.google_organization.org.directory_customer_id}" ]
      }
    }
    rules {
      allow_all = "TRUE"
      condition {
        expression = "resource.matchTag(\"${data.google_project.project.project_id}/allUsersIngress\", \"True\")"
        title = "allowAllUsersIngress"
      }      
    }
  }
}
```
```
│ Error: Error creating Policy: googleapi: Error 403: Your application is authenticating by using local Application Default Credentials. The orgpolicy.googleapis.com API requires a quota project, which is not set by default. To learn how to set your quota project, see https://cloud.google.com/docs/authentication/adc-troubleshooting/user-creds .
│ Details:
│ [
│   {
│     "@type": "type.googleapis.com/google.rpc.ErrorInfo",
│     "domain": "googleapis.com",
│     "metadata": {
│       "consumer": "projects/764086051850",
│       "service": "orgpolicy.googleapis.com"
│     },
│     "reason": "SERVICE_DISABLED"
│   },
│   {
│     "@type": "type.googleapis.com/google.rpc.LocalizedMessage",
│     "locale": "en-US",
│     "message": "Your application is authenticating by using local Application Default Credentials. The orgpolicy.googleapis.com API requires a quota project, which is not set by default. To learn how to set your quota project, see https://cloud.google.com/docs/authentication/adc-troubleshooting/user-creds ."
│   }
│ ]
│ 
│   with google_org_policy_policy.enable_all_users_ingress_on_cloud_run,
│   on org_level.tf line 26, in resource "google_org_policy_policy" "enable_all_users_ingress_on_cloud_run":
│   26: resource "google_org_policy_policy" "enable_all_users_ingress_on_cloud_run" {
│ 
```

To resolve this, this policy can be ran manually per each project until a better solution is found. This is done using the [drs-policy.yml](./utils/drs-policy.yaml) policy corresponding to the google's blog, but with the project scope instead of the organization scope ran with the command `gcloud org-policies set-policy drs-policy.yaml`. Make sure to replace the `DIRECTORY_CUSTOMER_ID` before running this file. You can get the value by running `gcloud organizations list`.

Running the above policy at the organization level with this command fails with the error below. However, setting it up on the org level in the future might be a good way to circumvent the need to set it up per project in case the terraform issue is not resolved. The preferable way would be to set it per project nonetheless, for a finer-grained control and the possibility to adjust it for a single project instead of all.

```
└─$ gcloud org-policies set-policy drs-policy.yaml
ERROR: (gcloud.org-policies.set-policy) PERMISSION_DENIED: Permission 'orgpolicy.policy.get' denied on resource '//orgpolicy.googleapis.com/organizations/764086051850/policies/iam.allowedPolicyMemberDomains' (or it may not exist). This command is authenticated as arturito@wayak.io which is the active account specified by the [core/account] property.
- '@type': type.googleapis.com/google.rpc.ErrorInfo
  domain: orgpolicy.googleapis.com
  metadata:
    permission: orgpolicy.policy.get
    resource: organizations/764086051850/policies/iam.allowedPolicyMemberDomains
  reason: IAM_PERMISSION_DENIED
  ```


### Migrating Terraform Cloud to another backend
In case you have first deployed the terraform project to the Terraform Cloud and you try to migrate it to another provider, you cannot do it simply by replacing the backend and running `terraform init -migrate-state`. You need to:
1. `terraform state pull >terraform.tfstate`
1. Delete the `.terraform` directory and the `.terraform.lock.hcl` file
1. `terraform init`
1. `terraform apply -state=terraform.tfstate`
1. Add the desired backend
1. `terraform init` and accept the state migration
1. Delete the previously pulled `terraform.tfstate`, and the `terraform.tfstate.backup` if desired

   
