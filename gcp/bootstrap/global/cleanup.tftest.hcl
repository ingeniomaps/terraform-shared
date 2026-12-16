# Plans the registry's cleanup policies against a mocked provider: no credentials, nothing touches GCP.
mock_provider "google" {}

variables {
  project_id    = "p"
  bucket_name   = "b"
  registry_name = "r"
}

run "defaults_keep_every_tagged_image" {
  # Mutation: hard-code tag_prefixes in keep-tagged and a company that set nothing loses its tagged images.
  command = plan
  assert {
    condition     = length(google_artifact_registry_repository.docker[0].cleanup_policies) == 3
    error_message = "defaults must not add an expiry policy"
  }
  assert {
    condition = alltrue([for p in google_artifact_registry_repository.docker[0].cleanup_policies :
    p.id != "keep-tagged" || p.condition[0].tag_prefixes == null])
    error_message = "by default keep-tagged keeps every tagged image"
  }
}

run "ours_keeps_releases_and_expires_sha" {
  # Mutation: drop the dynamic delete block and sha- images are never deleted.
  command = plan
  variables {
    registry_keep_tag_prefixes   = ["v"]
    registry_expire_tag_prefixes = ["sha-"]
    registry_expire_days         = 30
  }
  assert {
    condition = anytrue([for p in google_artifact_registry_repository.docker[0].cleanup_policies :
      p.id == "delete-expired-tags" && p.action == "DELETE" && p.condition[0].older_than == "2592000s" &&
    tolist(p.condition[0].tag_prefixes) == tolist(["sha-"])])
    error_message = "sha- must expire after 30 days"
  }
  assert {
    condition = anytrue([for p in google_artifact_registry_repository.docker[0].cleanup_policies :
    p.id == "keep-tagged" && tolist(p.condition[0].tag_prefixes) == tolist(["v"])])
    error_message = "only v must be kept"
  }
}

run "expiry_without_keep_is_refused" {
  # Mutation: drop the validation and an expiry that keep-tagged silently cancels is accepted.
  command = plan
  variables {
    registry_expire_tag_prefixes = ["sha-"]
  }
  expect_failures = [var.registry_expire_tag_prefixes]
}
