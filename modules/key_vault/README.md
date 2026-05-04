# key_vault module

Creates an Azure Key Vault with optional access policies.

## Notes

- Set `enable_rbac_authorization = true` to manage access with Azure RBAC.
- Provide `access_policies` only when RBAC is disabled.

## Outputs

- `id`
- `name`
- `vault_uri` (sensitive)
