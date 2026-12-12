env                             = "prod"
projname                        = "mill"
location                        = "southafricanorth"
github_ci_principal_id          = "556d5e3f-ff31-4edc-a43e-4722ace1ead3"
key_vault_operator_principal_id = "3d499301-0d84-4637-ab87-3c5e1082dcbc"

swa_location = "eastus2"
# westeurope was the original guess (nearest region to southafricanorth) but
# the first real apply hit a hard 403 there: RequestDisallowedByAzure,
# "region is currently not accepting new customers" for celladore-sub.
# eastus2 is sluice's own working region for this exact constraint on the
# same subscription (marketing_swa_location in celladore/sluice's
# infra/env/prod-celladore/terraform.tfvars) — verified precedent, not a guess.

tags = {
  owner   = "xtox-team"
  project = "xtox"
  env     = "prod"
}

# Pass the immutable digest built in celprodmill9703 to Terraform or the
# deployment workflow. No mutable tag or placeholder digest is applied.
# container_image = "celprodmill9703.azurecr.io/mill-api@sha256:<digest>"

# The previous private GHCR image pull failed with UNAUTHORIZED. The
# replacement ACR uses the Container App identity and scoped AcrPull role.

min_replicas = 0 # scale-to-zero — low-traffic tool, not a gateway with an SLA
max_replicas = 3

db_name         = "xtox"
allowed_origins = "https://mill.celladoresystems.com"

# Mystira Identity production client seeded by phoenixvc/mystira-workspace
# workflow 32461392530 on 2026-08-21. This is a Public + PKCE client, so
# neither the browser nor the API holds a client secret.
mystira_oidc_issuer   = "https://identity.mystira.app/"
mystira_oidc_audience = "celladore-xtox"
# mystira_oidc_encryption_key is a duplicate of Identity's oidc-encryption-key
# (mys-prod-identity-kv). For direct Terraform runs, supply via
# TF_VAR_mystira_oidc_encryption_key; for GitHub Actions, supplied via secret
# TF_VAR_MYSTIRA_OIDC_ENCRYPTION_KEY — never commit the value. Required to decrypt JWE
# access tokens (ADR-0029); not a client secret.
# ConvoLens tokens remain rejected unless Identity has granted and emitted the
# dedicated scope below. This does not broaden any other XtOX endpoint.
mystira_oidc_delegated_audiences = "neuralliquid-convolens-web"
mystira_oidc_transcription_scope = "mill.transcribe"
mystira_oidc_render_audiences    = "nexamesh-coiltrace-web,neuralliquid-tarmac-mill-s2s"
mystira_oidc_render_scope        = "mill.render"

api_custom_domain = "api.mill.celladoresystems.com"
# The API hostname and Azure-managed certificate were bound through Azure CLI
# during the 2026-12-12 replacement-subscription cutover. The CLI-generated
# hostname is imported into Terraform state. The CLI-issued certificate name
# fails AzureRM validation, so it remains Azure-managed outside Terraform.
enable_api_custom_domain     = true
managed_api_certificate_name = "mc-cel-prod-mill--api-mill-cellado-9670"
manage_api_certificate       = false

# Sluice's transcription passthrough (backend/services/transcription_service.py,
# Baton task 833d6a98). sluice_base_url is not a secret; sluice_api_key is
# supplied via TF_VAR_sluice_api_key (CI secret) and intentionally absent here.
# Model name must be "foundry-whisper", not a bare "whisper" — that's the only
# alias sluice's LiteLLM config registers for the Foundry Whisper deployment
# (infra/modules/sluice_aca/main.tf in celladore/sluice), and the xtox virtual
# key's model allowlist (celladore/sluice scripts/keys.yaml) only permits it.
#
# celladoresystems.com, NOT phoenixvc.tech (was wrong here before this fix).
# Use the Celladore Sluice gateway and its `vkey-mill` credential. The
# PhoenixVC gateway serves a different subscription and must not be used.
sluice_base_url            = "https://litellm.sluice.celladoresystems.com"
sluice_transcription_model = "foundry-whisper"

cosmos_free_tier_enabled = false
cosmos_consistency_level = "Session"

# Rotate before expiration; alerting/rotation job must reference this. See
# sluice's ops runbook pattern (infra/env/prod/terraform.tfvars there).
secrets_expiration_date = "2027-08-20T00:00:00Z"

swa_custom_domain = "mill.celladoresystems.com"
# celladore-org DNS run 48957767161 cut over mill.* to the replacement
# resources. The SWA binding was created in Azure and imported into this
# Terraform state before enabling management here. Both public site and API
# returned HTTP 200 over HTTPS on 2026-12-12; signed-in conversion remains
# a separate acceptance check.
enable_swa_custom_domain = true
