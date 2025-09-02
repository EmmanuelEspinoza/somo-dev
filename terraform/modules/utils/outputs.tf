output "wayak_whitelabel_java_secrets" {
  value  = [
    "anthropic_api_key",
    "environment",
    "firecrawl_api_key",
    "mistral_api_key",
    "newrelic_account_id",
    "newrelic_api_key",
    "new_relic_environment",
    "new_relic_log_extension_add_md",
    "openai_api_key",
    "perplexity_api_key",
    "spring_profiles_active",
    "supabase_service_key",
    "supabase_url",
  ]
}

output "wayak_whitelabel_python_secrets" {
  value  = [
    "environment",
    "anthropic_api_key",
    "openai_api_key",
    "perplexity_api_key",
    "firecrawl_api_key",
    "mistral_api_key",
    "gemini_api_key",
    "xai_api_key",
    "new_relic_account_id",
    "enable_image_processing_pdf",
    "new_relic_api_key",
    "new_relic_environment",
    "supabase_service_key",
    "supabase_url",
    "max_workers",
    "workers_per_core"
  ]
}

output "wayak_whitelabel_acb_secrets" {
  value  = [
    "spring_profiles_active",
    "acb_db_username",
    "acb_db_pass",
    "acb_kumho_root_path_url",
    "acb_kumho_db_url",
    "acb_brand_source_root_path_url",
    "acb_brand_source_db_url",
    "acb_merck_root_path_url",
    "acb_merck_db_url",
    "acb_continental_rpm_root_path_url",
    "acb_continental_rpm_db_url",
    "acb_duravit_root_path_url",
    "acb_duravit_db_url",
    "acb_ssb_rewards_root_path_url",
    "acb_ssb_rewards_db_url",
    "acb_real_truck_root_path_url",
    "acb_real_truck_db_url",
    "acb_atd_spiff_root_path_url",
    "acb_atd_spiff_db_url",
    "acb_ceva_root_path_url",
    "acb_ceva_db_url",
    "acb_savoy_house_db_url",
    "acb_cnh_db_url",
    "acb_lg_root_path_url",
    "acb_lg_db_url",
    "acb_files_api_url",
    "acb_files_api_username",
    "acb_files_api_password",
    "supabase_url",
    "supabase_service_key",
    "supabase_db_username",
    "supabase_db_password",
    "supabase_db_host",
  ]
}

output "mrp_secrets" {
  value  = [
    "environment",
    "supabase_url",
    "supabase_service_key",
  ]
}

output "xignux_secrets" {
  value  = [
    "environment",
    "supabase_url",
    "supabase_service_key",
    "openai_api_key",
    "perplexity_api_key",
  ]
}

output "iqom_tariffs_secrets" {
  value  = [
    "environment",
    "supabase_url",
    "supabase_service_key",
    "supabase_service_key",
    "clickhouse_host",
    "clickhouse_user",
    "clickhouse_password",
    "clickhouse_database",
    "iqom_sql_server_host",
    "iqom_sql_server_user",
    "iqom_sql_server_password",
    "iqom_sql_server_database",
  ]
}

output "acb_analytics_secrets" {
  value  = [
    "environment",
    "supabase_url",
    "supabase_service_key"
  ]
}

output "wayak_flows_secrets" {
  value  = [
    "spring_profiles_active",
    "supabase_url",
    "supabase_service_key",
  ]
}

output "casa_lumbre_secrets" {
  value  = [
    "environment",
    "ms_token_url",
    "ms_client_id",
    "ms_client_secret",
    "ms_scope",
    "resend_api_key",
  ]
}

