# app_service module

Creates an Azure Linux App Service (Web App).

Optional Application Insights linkage is supported using:

- `application_insights_instrumentation_key`
- `application_insights_connection_string`

These values are merged into app settings automatically.

## Outputs

- `id`
- `name`
- `default_hostname`
