# vnet module

Creates an Azure Virtual Network with optional subnet creation.

## Inputs

- `name` (string): VNet name
- `location` (string): Azure region
- `resource_group_name` (string): Resource group
- `address_space` (list(string)): VNet CIDRs
- `subnets` (list(object)): Optional subnet definitions
- `default_tags` (map(string)): Baseline tags
- `tags` (map(string)): Additional tags

## Outputs

- `id`: VNet resource ID
- `name`: VNet name
- `subnet_ids`: Subnet ID map
