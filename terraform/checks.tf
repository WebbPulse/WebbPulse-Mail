check "no_staging_surface" {
  assert {
    condition     = !var.staging_access_gate && length(var.staging_access_users) == 0 && var.staging_profile != "none"
    error_message = "WebbPulse-Mail has no staging surface: staging_access_gate must be false, staging_access_users empty and staging_profile not none."
  }
}
