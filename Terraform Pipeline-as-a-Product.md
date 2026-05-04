# Terraform Pipeline-as-a-Product: Modular Architecture Guide

> **Purpose:** This document is a step-by-step implementation guide for GitHub Copilot.  
> It describes a "pipeline-as-a-product" pattern using Terraform and Azure DevOps, modelled on
> the ADOPipeline + Ansible architecture. The Platform/DevOps team owns the central shared
> library; app teams consume it via a thin wrapper. Follow every section in order.

---

## Table of Contents

1. [Architecture Overview](#1-architecture-overview)
2. [Repository Structure](#2-repository-structure)
3. [Shared Library Repo — terraform-platform-library](#3-shared-library-repo--terraform-platform-library)
4. [App Repo — thin wrapper pattern](#4-app-repo--thin-wrapper-pattern)
5. [Azure DevOps Pipeline Design](#5-azure-devops-pipeline-design)
6. [Terraform Module Catalogue](#6-terraform-module-catalogue)
7. [Variable and Environment Strategy](#7-variable-and-environment-strategy)
8. [State Management](#8-state-management)
9. [Secret Management with Azure Key Vault](#9-secret-management-with-azure-key-vault)
10. [Branch and PR Conventions](#10-branch-and-pr-conventions)
11. [Testing Strategy](#11-testing-strategy)
12. [Onboarding a New App Team](#12-onboarding-a-new-app-team)
13. [File-by-File Implementation Reference](#13-file-by-file-implementation-reference)

---

## 1. Architecture Overview

### Analogy to the ADOPipeline + Ansible pattern

| ADOPipeline (Ansible) | This pattern (Terraform) |
|---|---|
| `CVX-DevOps/ADOPipeline` repo | `org-devops/terraform-platform-library` repo |
| `azure-pipelines.yml` thin wrapper in app repo | `azure-pipelines.yml` thin wrapper in app repo |
| `pipeline.yml@pf` template entry point | `pipeline-entry.yml@tf-lib` template entry point |
| `main.yml` Ansible playbook | `main.tf` + `terraform.tfvars` per environment |
| Ansible roles (e.g. `ansible-role-azure-app-service`) | Terraform modules (e.g. `module-azure-app-service`) |
| `refs/tags/latest-stable` pin | `refs/tags/latest-stable` pin |
| `parameters:` block (apiDeployment, dbChanges…) | `parameters:` block (deployAppService, deploySQL…) |
| `createNewBranch` auto-creates test branch | `TF_PLAN_ONLY` flag for plan-only runs |
| Agent pool: Default-Container | Agent pool: ubuntu-22.04 container pool |

### Key design principles

1. **App teams write zero Terraform.** They only supply a thin `azure-pipelines.yml` and a
   `platform/` folder with `.tfvars` files per environment (dev, test, stage, prod).
2. **Platform team owns all modules.** Modules live in `terraform-platform-library`. App teams
   reference them by version tag — they never fork or copy module code.
3. **Pipeline logic is centralised.** The ADO pipeline template in `terraform-platform-library`
   handles plan, approve, apply, destroy, and drift-detection stages. App pipelines delegate
   entirely to this template.
4. **State is isolated per app per environment.** Each app+env combination gets its own
   Azure Blob Storage backend state file, named by convention.
5. **Secrets never appear in code.** All secrets are pulled from Azure Key Vault at pipeline
   runtime using ADO variable group linked to Key Vault.

---

## 2. Repository Structure

### Two repositories required

```
org-devops/terraform-platform-library    ← Platform team owns this
org-appteam/my-application               ← App team owns this
```

### terraform-platform-library layout

```
terraform-platform-library/
├── pipeline-templates/
│   ├── pipeline-entry.yml              # Main template — app pipelines call this
│   ├── stages/
│   │   ├── stage-plan.yml
│   │   ├── stage-approve.yml
│   │   ├── stage-apply.yml
│   │   ├── stage-destroy.yml
│   │   └── stage-drift.yml
│   └── steps/
│       ├── steps-terraform-init.yml
│       ├── steps-terraform-plan.yml
│       ├── steps-terraform-apply.yml
│       ├── steps-terraform-validate.yml
│       └── steps-backend-config.yml
├── modules/
│   ├── azure-app-service/
│   │   ├── main.tf
│   │   ├── variables.tf
│   │   ├── outputs.tf
│   │   └── README.md
│   ├── azure-app-service-plan/
│   ├── azure-sql/
│   ├── azure-key-vault/
│   ├── azure-function-app/
│   ├── azure-static-web-app/
│   └── azure-vnet-integration/
├── root-module-template/
│   ├── main.tf                         # Template root module — copied to app repos
│   ├── variables.tf
│   ├── outputs.tf
│   └── backend.tf.tmpl
├── scripts/
│   ├── bootstrap-state.sh              # Creates storage account + container for new app
│   ├── new-app-onboard.sh
│   └── drift-report.py
├── docs/
│   ├── ONBOARDING.md
│   ├── MODULE_CATALOGUE.md
│   └── CONTRIBUTING.md
├── .gitignore
├── .vsts-ci.yml                        # CI for the library itself (module validation)
├── ReleaseNotes.md
└── README.md
```

### my-application (app repo) layout

```
my-application/
├── azure-pipelines.yml                 # Thin wrapper — ONLY file the app team edits
├── platform/
│   ├── main.tf                         # Root module — references library modules
│   ├── variables.tf                    # Variable declarations
│   ├── outputs.tf
│   ├── backend.tf                      # Backend config (generated by onboarding script)
│   └── tfvars/
│       ├── dev.tfvars
│       ├── test.tfvars
│       ├── stage.tfvars
│       └── prod.tfvars
├── src/                                # Application source code (unchanged)
└── README.md
```

---

## 3. Shared Library Repo — terraform-platform-library

### 3.1 pipeline-entry.yml (main template — app pipelines call this)

This is the equivalent of `pipeline.yml@pf` in the Ansible pattern. It receives all parameters
from the app's `azure-pipelines.yml` and builds out the full plan/approve/apply pipeline.

```yaml
# pipeline-templates/pipeline-entry.yml
# DO NOT MODIFY — maintained by Platform Engineering team
# Consumers: pass parameters from your azure-pipelines.yml via ${{ insert }}

parameters:
  # ── Required ──────────────────────────────────────────────────────────────
  - name: serviceId
    type: string
    displayName: "Unique app identifier (e.g. myapp)"

  # ── Feature flags (mirrors ADOPipeline pattern) ────────────────────────────
  - name: deployAppService
    type: boolean
    default: false
    displayName: "Deploy App Service"

  - name: deploySQL
    type: boolean
    default: false
    displayName: "Deploy Azure SQL"

  - name: deployFunctionApp
    type: boolean
    default: false
    displayName: "Deploy Function App"

  - name: deployKeyVault
    type: boolean
    default: false
    displayName: "Deploy Key Vault"

  - name: planOnly
    type: boolean
    default: false
    displayName: "Run terraform plan only (no apply)"

  - name: destroyMode
    type: boolean
    default: false
    displayName: "Destroy infrastructure (use with caution)"

  # ── Environment ────────────────────────────────────────────────────────────
  - name: deployEnvironment
    type: string
    default: dev
    values:
      - dev
      - test
      - stage
      - prod

  # ── Agent pool ────────────────────────────────────────────────────────────
  - name: agentPool
    type: string
    default: "ubuntu-22.04"

  # ── Terraform version ─────────────────────────────────────────────────────
  - name: terraformVersion
    type: string
    default: "1.7.5"

stages:
  # ── Plan stage (always runs) ───────────────────────────────────────────────
  - template: stages/stage-plan.yml
    parameters:
      ${{ insert }}: ${{ parameters }}

  # ── Approve stage (prod only, skipped for planOnly) ───────────────────────
  - ${{ if and(eq(parameters.deployEnvironment, 'prod'), eq(parameters.planOnly, false)) }}:
    - template: stages/stage-approve.yml
      parameters:
        ${{ insert }}: ${{ parameters }}

  # ── Apply stage (skipped if planOnly = true) ──────────────────────────────
  - ${{ if eq(parameters.planOnly, false) }}:
    - template: stages/stage-apply.yml
      parameters:
        ${{ insert }}: ${{ parameters }}

  # ── Destroy stage (only when destroyMode = true) ──────────────────────────
  - ${{ if eq(parameters.destroyMode, true) }}:
    - template: stages/stage-destroy.yml
      parameters:
        ${{ insert }}: ${{ parameters }}
```

---

### 3.2 stage-plan.yml

```yaml
# pipeline-templates/stages/stage-plan.yml
parameters:
  - name: serviceId
    type: string
  - name: deployEnvironment
    type: string
  - name: terraformVersion
    type: string
  - name: agentPool
    type: string

stages:
  - stage: Plan_${{ parameters.deployEnvironment }}
    displayName: "Terraform Plan — ${{ parameters.deployEnvironment }}"
    jobs:
      - job: TerraformPlan
        displayName: "Plan"
        pool:
          vmImage: ${{ parameters.agentPool }}
        steps:
          - template: ../steps/steps-terraform-init.yml
            parameters:
              serviceId: ${{ parameters.serviceId }}
              environment: ${{ parameters.deployEnvironment }}
              terraformVersion: ${{ parameters.terraformVersion }}

          - template: ../steps/steps-terraform-validate.yml

          - template: ../steps/steps-terraform-plan.yml
            parameters:
              serviceId: ${{ parameters.serviceId }}
              environment: ${{ parameters.deployEnvironment }}
```

---

### 3.3 stage-apply.yml

```yaml
# pipeline-templates/stages/stage-apply.yml
parameters:
  - name: serviceId
    type: string
  - name: deployEnvironment
    type: string
  - name: terraformVersion
    type: string
  - name: agentPool
    type: string

stages:
  - stage: Apply_${{ parameters.deployEnvironment }}
    displayName: "Terraform Apply — ${{ parameters.deployEnvironment }}"
    dependsOn:
      - ${{ if eq(parameters.deployEnvironment, 'prod') }}:
        - Approve_prod
      - ${{ else }}:
        - Plan_${{ parameters.deployEnvironment }}
    condition: succeeded()
    jobs:
      - deployment: TerraformApply
        displayName: "Apply"
        pool:
          vmImage: ${{ parameters.agentPool }}
        environment: ${{ parameters.deployEnvironment }}
        strategy:
          runOnce:
            deploy:
              steps:
                - template: ../steps/steps-terraform-init.yml
                  parameters:
                    serviceId: ${{ parameters.serviceId }}
                    environment: ${{ parameters.deployEnvironment }}
                    terraformVersion: ${{ parameters.terraformVersion }}

                - template: ../steps/steps-terraform-apply.yml
                  parameters:
                    serviceId: ${{ parameters.serviceId }}
                    environment: ${{ parameters.deployEnvironment }}
```

---

### 3.4 stage-approve.yml

```yaml
# pipeline-templates/stages/stage-approve.yml
# Manual approval gate — prod deployments only
parameters:
  - name: deployEnvironment
    type: string

stages:
  - stage: Approve_prod
    displayName: "Manual Approval — prod"
    dependsOn: Plan_prod
    condition: succeeded()
    jobs:
      - job: WaitForApproval
        displayName: "Waiting for approval"
        pool: server
        timeoutInMinutes: 1440   # 24 hours
        steps:
          - task: ManualValidation@0
            timeoutInMinutes: 1440
            inputs:
              notifyUsers: "$(APPROVER_EMAILS)"
              instructions: |
                Review the Terraform plan output from the Plan_prod stage.
                Approve to proceed with apply to production.
              onTimeout: reject
```

---

### 3.5 steps-terraform-init.yml

```yaml
# pipeline-templates/steps/steps-terraform-init.yml
parameters:
  - name: serviceId
    type: string
  - name: environment
    type: string
  - name: terraformVersion
    type: string
    default: "1.7.5"

steps:
  - task: TerraformInstaller@1
    displayName: "Install Terraform ${{ parameters.terraformVersion }}"
    inputs:
      terraformVersion: ${{ parameters.terraformVersion }}

  - task: AzureCLI@2
    displayName: "Terraform Init — ${{ parameters.environment }}"
    inputs:
      azureSubscription: "$(AZURE_SERVICE_CONNECTION)"
      scriptType: bash
      scriptLocation: inlineScript
      inlineScript: |
        export ARM_CLIENT_ID="$(ARM_CLIENT_ID)"
        export ARM_CLIENT_SECRET="$(ARM_CLIENT_SECRET)"
        export ARM_SUBSCRIPTION_ID="$(ARM_SUBSCRIPTION_ID)"
        export ARM_TENANT_ID="$(ARM_TENANT_ID)"

        terraform init \
          -backend-config="resource_group_name=$(TF_STATE_RG)" \
          -backend-config="storage_account_name=$(TF_STATE_SA)" \
          -backend-config="container_name=tfstate" \
          -backend-config="key=${{ parameters.serviceId }}/${{ parameters.environment }}.tfstate" \
          -input=false
    workingDirectory: "$(Build.SourcesDirectory)/platform"
```

---

### 3.6 steps-terraform-plan.yml

```yaml
# pipeline-templates/steps/steps-terraform-plan.yml
parameters:
  - name: serviceId
    type: string
  - name: environment
    type: string

steps:
  - task: AzureCLI@2
    displayName: "Terraform Plan — ${{ parameters.environment }}"
    inputs:
      azureSubscription: "$(AZURE_SERVICE_CONNECTION)"
      scriptType: bash
      scriptLocation: inlineScript
      inlineScript: |
        export ARM_CLIENT_ID="$(ARM_CLIENT_ID)"
        export ARM_CLIENT_SECRET="$(ARM_CLIENT_SECRET)"
        export ARM_SUBSCRIPTION_ID="$(ARM_SUBSCRIPTION_ID)"
        export ARM_TENANT_ID="$(ARM_TENANT_ID)"

        terraform plan \
          -var-file="tfvars/${{ parameters.environment }}.tfvars" \
          -out="tfplan-${{ parameters.environment }}" \
          -input=false \
          -detailed-exitcode

        # Convert plan to human-readable and publish as artifact
        terraform show -no-color "tfplan-${{ parameters.environment }}" \
          > "$(Build.ArtifactStagingDirectory)/plan-${{ parameters.environment }}.txt"
    workingDirectory: "$(Build.SourcesDirectory)/platform"

  - task: PublishBuildArtifacts@1
    displayName: "Publish plan output"
    inputs:
      PathtoPublish: "$(Build.ArtifactStagingDirectory)"
      ArtifactName: "terraform-plan-${{ parameters.environment }}"

  - task: PublishBuildArtifacts@1
    displayName: "Publish plan binary"
    inputs:
      PathtoPublish: "$(Build.SourcesDirectory)/platform/tfplan-${{ parameters.environment }}"
      ArtifactName: "tfplan-binary-${{ parameters.environment }}"
```

---

### 3.7 steps-terraform-apply.yml

```yaml
# pipeline-templates/steps/steps-terraform-apply.yml
parameters:
  - name: serviceId
    type: string
  - name: environment
    type: string

steps:
  - task: DownloadBuildArtifacts@1
    displayName: "Download plan binary"
    inputs:
      buildType: current
      artifactName: "tfplan-binary-${{ parameters.environment }}"
      downloadPath: "$(Build.SourcesDirectory)/platform"

  - task: AzureCLI@2
    displayName: "Terraform Apply — ${{ parameters.environment }}"
    inputs:
      azureSubscription: "$(AZURE_SERVICE_CONNECTION)"
      scriptType: bash
      scriptLocation: inlineScript
      inlineScript: |
        export ARM_CLIENT_ID="$(ARM_CLIENT_ID)"
        export ARM_CLIENT_SECRET="$(ARM_CLIENT_SECRET)"
        export ARM_SUBSCRIPTION_ID="$(ARM_SUBSCRIPTION_ID)"
        export ARM_TENANT_ID="$(ARM_TENANT_ID)"

        terraform apply \
          -input=false \
          -auto-approve \
          "tfplan-${{ parameters.environment }}"
    workingDirectory: "$(Build.SourcesDirectory)/platform"
```

---

## 4. App Repo — Thin Wrapper Pattern

### 4.1 azure-pipelines.yml (app team edits only this file)

This is the exact equivalent of the `azure-pipelines.yml` in the Ansible pattern.
App teams set parameters and `serviceId`. They never touch the pipeline logic.

```yaml
# azure-pipelines.yml
# ########################################################
# WARNING: Do not modify the parameters below this block.
# Contact Platform Engineering to request new parameters.
# ########################################################

resources:
  repositories:
    - repository: tf-lib
      type: git
      name: org-devops/terraform-platform-library
      ref: refs/tags/latest-stable          # Pin to stable release tag

# ── Parameters: app team configures these ─────────────────────────────────────
parameters:
  - name: planOnly
    displayName: "Plan only (no apply)"
    type: boolean
    default: false

  - name: deployEnvironment
    displayName: "Target environment"
    type: string
    default: dev
    values:
      - dev
      - test
      - stage
      - prod

  - name: deployAppService
    displayName: "Deploy App Service"
    type: boolean
    default: true

  - name: deploySQL
    displayName: "Deploy Azure SQL"
    type: boolean
    default: false

  - name: deployFunctionApp
    displayName: "Deploy Function App"
    type: boolean
    default: false

  - name: deployKeyVault
    displayName: "Deploy Key Vault"
    type: boolean
    default: true

trigger: none   # Manual trigger only; CI triggers defined per branch policy

# ── Variable groups (linked to Azure Key Vault) ───────────────────────────────
variables:
  - group: "kv-platform-shared"       # ARM credentials, TF state SA name, approver emails
  - group: "kv-myapp-secrets"         # App-specific secrets (populated by platform team)

# ── Delegate everything to the shared pipeline template ───────────────────────
stages:
  - template: pipeline-templates/pipeline-entry.yml@tf-lib
    parameters:
      ${{ insert }}: ${{ parameters }}   # Pass all parameters through — DO NOT MODIFY
      serviceId: "myapp"                 # ← Only app-specific value; set once at onboarding
```

---

### 4.2 platform/main.tf (app team's root Terraform module)

App teams reference modules from the shared library by source URL and version tag.
They never copy module code into their repo.

```hcl
# platform/main.tf
# Root module for myapp infrastructure
# Modules sourced from terraform-platform-library — do not modify module source paths.

terraform {
  required_version = ">= 1.7.0"

  required_providers {
    azurerm = {
      source  = "hashicorp/azurerm"
      version = "~> 3.100"
    }
  }

  # Backend is configured at pipeline init time via -backend-config flags.
  # Do not hardcode storage account names here.
  backend "azurerm" {}
}

provider "azurerm" {
  features {}
}

# ── App Service Plan ───────────────────────────────────────────────────────────
module "app_service_plan" {
  source  = "git::https://dev.azure.com/org-devops/terraform-platform-library//modules/azure-app-service-plan?ref=latest-stable"

  name                = "${var.app_name}-${var.environment}-asp"
  resource_group_name = var.resource_group_name
  location            = var.location
  sku_name            = var.asp_sku[var.environment]
  tags                = local.common_tags
}

# ── App Service ────────────────────────────────────────────────────────────────
module "app_service" {
  source  = "git::https://dev.azure.com/org-devops/terraform-platform-library//modules/azure-app-service?ref=latest-stable"
  count   = var.deploy_app_service ? 1 : 0

  name                       = "${var.app_name}-${var.environment}-api"
  resource_group_name        = var.resource_group_name
  location                   = var.location
  service_plan_id            = module.app_service_plan.id
  dotnet_version             = var.dotnet_version
  key_vault_id               = module.key_vault[0].id
  app_settings               = merge(local.common_app_settings, var.extra_app_settings)
  vnet_integration_subnet_id = var.vnet_subnet_id
  tags                       = local.common_tags
}

# ── Azure SQL ──────────────────────────────────────────────────────────────────
module "sql" {
  source  = "git::https://dev.azure.com/org-devops/terraform-platform-library//modules/azure-sql?ref=latest-stable"
  count   = var.deploy_sql ? 1 : 0

  server_name         = "${var.app_name}-${var.environment}-sql"
  database_name       = "${var.app_name}-db"
  resource_group_name = var.resource_group_name
  location            = var.location
  sku_name            = var.sql_sku[var.environment]
  tags                = local.common_tags
}

# ── Key Vault ──────────────────────────────────────────────────────────────────
module "key_vault" {
  source  = "git::https://dev.azure.com/org-devops/terraform-platform-library//modules/azure-key-vault?ref=latest-stable"
  count   = var.deploy_key_vault ? 1 : 0

  name                = "${var.app_name}-${var.environment}-kv"
  resource_group_name = var.resource_group_name
  location            = var.location
  tenant_id           = var.tenant_id
  tags                = local.common_tags
}

# ── Common locals ─────────────────────────────────────────────────────────────
locals {
  common_tags = {
    application = var.app_name
    environment = var.environment
    managed_by  = "terraform"
    team        = var.owning_team
  }

  common_app_settings = {
    "ASPNETCORE_ENVIRONMENT"    = var.environment
    "KeyVaultUri"               = var.deploy_key_vault ? module.key_vault[0].vault_uri : ""
    "ApplicationInsightsKey"    = var.app_insights_key
  }
}
```

---

### 4.3 platform/variables.tf

```hcl
# platform/variables.tf

variable "app_name" {
  description = "Short name for the application. Used in all resource names."
  type        = string
}

variable "environment" {
  description = "Deployment environment: dev, test, stage, prod."
  type        = string
  validation {
    condition     = contains(["dev", "test", "stage", "prod"], var.environment)
    error_message = "Environment must be one of: dev, test, stage, prod."
  }
}

variable "resource_group_name" {
  description = "Name of the Azure resource group to deploy into."
  type        = string
}

variable "location" {
  description = "Azure region."
  type        = string
  default     = "eastus2"
}

variable "tenant_id" {
  description = "Azure AD tenant ID."
  type        = string
  sensitive   = true
}

variable "asp_sku" {
  description = "App Service Plan SKU per environment."
  type        = map(string)
  default = {
    dev   = "B1"
    test  = "B1"
    stage = "P1v3"
    prod  = "P2v3"
  }
}

variable "sql_sku" {
  description = "Azure SQL SKU per environment."
  type        = map(string)
  default = {
    dev   = "GP_S_Gen5_1"
    test  = "GP_S_Gen5_1"
    stage = "GP_S_Gen5_2"
    prod  = "GP_Gen5_4"
  }
}

variable "dotnet_version" {
  description = ".NET runtime version for the App Service."
  type        = string
  default     = "v8.0"
}

variable "deploy_app_service" {
  type    = bool
  default = true
}

variable "deploy_sql" {
  type    = bool
  default = false
}

variable "deploy_key_vault" {
  type    = bool
  default = true
}

variable "vnet_subnet_id" {
  description = "Subnet ID for VNet integration. Leave empty to skip."
  type        = string
  default     = ""
}

variable "extra_app_settings" {
  description = "Additional app settings to merge into the App Service."
  type        = map(string)
  default     = {}
}

variable "app_insights_key" {
  description = "Application Insights instrumentation key."
  type        = string
  sensitive   = true
  default     = ""
}

variable "owning_team" {
  description = "Team that owns this application, used in resource tags."
  type        = string
}
```

---

### 4.4 platform/tfvars/dev.tfvars

```hcl
# platform/tfvars/dev.tfvars
app_name            = "myapp"
environment         = "dev"
resource_group_name = "rg-myapp-dev"
location            = "eastus2"
owning_team         = "my-app-team"
deploy_app_service  = true
deploy_sql          = false
deploy_key_vault    = true
dotnet_version      = "v8.0"
```

### 4.5 platform/tfvars/prod.tfvars

```hcl
# platform/tfvars/prod.tfvars
app_name            = "myapp"
environment         = "prod"
resource_group_name = "rg-myapp-prod"
location            = "eastus2"
owning_team         = "my-app-team"
deploy_app_service  = true
deploy_sql          = true
deploy_key_vault    = true
dotnet_version      = "v8.0"
extra_app_settings = {
  "FeatureFlag__NewCheckout" = "true"
}
```

---

### 4.6 platform/backend.tf

> Generated by the onboarding script. App teams do not write this manually.

```hcl
# platform/backend.tf
# Auto-generated by new-app-onboard.sh — do not edit manually.
# Backend config values are injected at pipeline init time via -backend-config flags.
terraform {
  backend "azurerm" {}
}
```

---

## 5. Azure DevOps Pipeline Design

### 5.1 Variable groups required

Create these variable groups in ADO (Project Settings → Pipelines → Library).
Link both to the corresponding Azure Key Vault.

**kv-platform-shared** (linked to platform Key Vault — managed by Platform team)

| Variable name | Description |
|---|---|
| `ARM_CLIENT_ID` | Service Principal app ID used by Terraform |
| `ARM_CLIENT_SECRET` | Service Principal secret (marked secret) |
| `ARM_SUBSCRIPTION_ID` | Target Azure subscription |
| `ARM_TENANT_ID` | Azure AD tenant |
| `TF_STATE_RG` | Resource group containing Terraform state storage account |
| `TF_STATE_SA` | Storage account name for Terraform state |
| `AZURE_SERVICE_CONNECTION` | ADO service connection name |
| `APPROVER_EMAILS` | Semicolon-separated prod approver emails |

**kv-myapp-secrets** (linked to app-specific Key Vault — managed by Platform team for each app)

| Variable name | Description |
|---|---|
| `APP_INSIGHTS_KEY` | Application Insights instrumentation key |
| `SQL_ADMIN_PASSWORD` | SQL admin password (secret) |

### 5.2 ADO environments

Create these environments in ADO (Pipelines → Environments).
Add approval gates to `prod` only.

```
Environments:
  dev    — no approval required
  test   — no approval required
  stage  — no approval required
  prod   — manual approval required (configured in stage-approve.yml)
```

### 5.3 Branch policies

| Branch | Policy |
|---|---|
| `feature/*` | No direct push to `dev` or `master` |
| `dev` | PR required, 1 reviewer, pipeline must pass |
| `master` | PR required, 2 reviewers, pipeline must pass |
| `Releases/*` | Created by pipeline on successful prod apply |

---

## 6. Terraform Module Catalogue

### 6.1 module: azure-app-service

**Location:** `modules/azure-app-service/`

```hcl
# modules/azure-app-service/variables.tf

variable "name"                       { type = string }
variable "resource_group_name"        { type = string }
variable "location"                   { type = string }
variable "service_plan_id"            { type = string }
variable "dotnet_version"             { type = string; default = "v8.0" }
variable "key_vault_id"               { type = string; default = "" }
variable "app_settings"               { type = map(string); default = {} }
variable "vnet_integration_subnet_id" { type = string; default = "" }
variable "auth_enabled"               { type = bool; default = false }
variable "https_only"                 { type = bool; default = true }
variable "min_tls_version"            { type = string; default = "1.2" }
variable "tags"                       { type = map(string); default = {} }
```

```hcl
# modules/azure-app-service/main.tf

resource "azurerm_windows_web_app" "this" {
  name                = var.name
  resource_group_name = var.resource_group_name
  location            = var.location
  service_plan_id     = var.service_plan_id
  https_only          = var.https_only
  tags                = var.tags

  site_config {
    application_stack {
      dotnet_version = var.dotnet_version
    }
    minimum_tls_version = var.min_tls_version
  }

  app_settings = var.app_settings

  identity {
    type = "SystemAssigned"
  }

  dynamic "auth_settings_v2" {
    for_each = var.auth_enabled ? [1] : []
    content {
      auth_enabled = true
      require_authentication = true
      default_provider = "AzureActiveDirectory"
      active_directory_v2 {
        client_id                  = var.app_settings["ida:ClientId"]
        tenant_auth_endpoint       = "https://login.microsoftonline.com/${var.app_settings["TENANT_ID"]}/v2.0"
        client_secret_setting_name = "ida:ClientSecret"
      }
      login {}
    }
  }

  dynamic "sticky_settings" {
    for_each = length(var.app_settings) > 0 ? [1] : []
    content {
      app_setting_names = ["ASPNETCORE_ENVIRONMENT"]
    }
  }
}

# Key Vault access policy for the App Service managed identity
resource "azurerm_key_vault_access_policy" "app_service" {
  count        = var.key_vault_id != "" ? 1 : 0
  key_vault_id = var.key_vault_id
  tenant_id    = azurerm_windows_web_app.this.identity[0].tenant_id
  object_id    = azurerm_windows_web_app.this.identity[0].principal_id

  secret_permissions = ["Get", "List"]
}

# VNet integration
resource "azurerm_app_service_virtual_network_swift_connection" "this" {
  count          = var.vnet_integration_subnet_id != "" ? 1 : 0
  app_service_id = azurerm_windows_web_app.this.id
  subnet_id      = var.vnet_integration_subnet_id
}
```

```hcl
# modules/azure-app-service/outputs.tf

output "id"           { value = azurerm_windows_web_app.this.id }
output "name"         { value = azurerm_windows_web_app.this.name }
output "default_hostname" { value = azurerm_windows_web_app.this.default_hostname }
output "principal_id" { value = azurerm_windows_web_app.this.identity[0].principal_id }
```

---

### 6.2 module: azure-app-service-plan

```hcl
# modules/azure-app-service-plan/main.tf

resource "azurerm_service_plan" "this" {
  name                = var.name
  resource_group_name = var.resource_group_name
  location            = var.location
  os_type             = var.os_type
  sku_name            = var.sku_name
  tags                = var.tags
}

output "id"   { value = azurerm_service_plan.this.id }
output "name" { value = azurerm_service_plan.this.name }
```

```hcl
# modules/azure-app-service-plan/variables.tf

variable "name"                { type = string }
variable "resource_group_name" { type = string }
variable "location"            { type = string }
variable "os_type"             { type = string; default = "Windows" }
variable "sku_name"            { type = string; default = "P1v3" }
variable "tags"                { type = map(string); default = {} }
```

---

### 6.3 module: azure-sql

```hcl
# modules/azure-sql/variables.tf

variable "server_name"          { type = string }
variable "database_name"        { type = string }
variable "resource_group_name"  { type = string }
variable "location"             { type = string }
variable "admin_login"          { type = string; default = "sqladmin" }
variable "admin_password"       { type = string; sensitive = true }
variable "sku_name"             { type = string; default = "GP_S_Gen5_1" }
variable "max_size_gb"          { type = number; default = 32 }
variable "auto_pause_delay"     { type = number; default = 60 }
variable "allow_azure_services" { type = bool; default = true }
variable "tags"                 { type = map(string); default = {} }
```

```hcl
# modules/azure-sql/main.tf

resource "azurerm_mssql_server" "this" {
  name                         = var.server_name
  resource_group_name          = var.resource_group_name
  location                     = var.location
  version                      = "12.0"
  administrator_login          = var.admin_login
  administrator_login_password = var.admin_password
  minimum_tls_version          = "1.2"
  tags                         = var.tags
}

resource "azurerm_mssql_firewall_rule" "azure_services" {
  count            = var.allow_azure_services ? 1 : 0
  name             = "AllowAzureServices"
  server_id        = azurerm_mssql_server.this.id
  start_ip_address = "0.0.0.0"
  end_ip_address   = "0.0.0.0"
}

resource "azurerm_mssql_database" "this" {
  name                        = var.database_name
  server_id                   = azurerm_mssql_server.this.id
  sku_name                    = var.sku_name
  max_size_gb                 = var.max_size_gb
  auto_pause_delay_in_minutes = var.auto_pause_delay
  tags                        = var.tags
}

output "server_fqdn"   { value = azurerm_mssql_server.this.fully_qualified_domain_name }
output "database_name" { value = azurerm_mssql_database.this.name }
output "server_id"     { value = azurerm_mssql_server.this.id }
```

---

### 6.4 module: azure-key-vault

```hcl
# modules/azure-key-vault/main.tf

data "azurerm_client_config" "current" {}

resource "azurerm_key_vault" "this" {
  name                        = var.name
  resource_group_name         = var.resource_group_name
  location                    = var.location
  tenant_id                   = var.tenant_id
  sku_name                    = "standard"
  purge_protection_enabled    = var.environment == "prod" ? true : false
  soft_delete_retention_days  = var.environment == "prod" ? 90 : 7
  enable_rbac_authorization   = true
  tags                        = var.tags
}

# Platform SP access — for pipeline to write secrets
resource "azurerm_role_assignment" "platform_sp" {
  scope                = azurerm_key_vault.this.id
  role_definition_name = "Key Vault Secrets Officer"
  principal_id         = data.azurerm_client_config.current.object_id
}

output "id"        { value = azurerm_key_vault.this.id }
output "vault_uri" { value = azurerm_key_vault.this.vault_uri }
output "name"      { value = azurerm_key_vault.this.name }
```

---

## 7. Variable and Environment Strategy

### 7.1 Variable precedence (highest to lowest)

```
1. Pipeline -var flags (injected from ADO variable groups / Key Vault)
2. tfvars/<environment>.tfvars  (app team commits this)
3. variables.tf defaults        (module defaults)
```

### 7.2 Sensitive variable injection pattern

Sensitive values (passwords, connection strings, client secrets) must never appear
in `.tfvars` files. They are injected at pipeline runtime from Key Vault-linked variable groups.

In `steps-terraform-plan.yml` and `steps-terraform-apply.yml`, add `-var` flags for secrets:

```yaml
inlineScript: |
  terraform plan \
    -var-file="tfvars/${{ parameters.environment }}.tfvars" \
    -var="sql_admin_password=$(SQL_ADMIN_PASSWORD)" \
    -var="tenant_id=$(ARM_TENANT_ID)" \
    -var="app_insights_key=$(APP_INSIGHTS_KEY)" \
    -out="tfplan-${{ parameters.environment }}" \
    -input=false
```

### 7.3 Environment-specific resource naming convention

All resource names follow this pattern, enforced inside modules:

```
{app_name}-{environment}-{resource_type}

Examples:
  myapp-dev-asp          → App Service Plan
  myapp-dev-api          → App Service
  myapp-dev-kv           → Key Vault
  myapp-prod-sql         → SQL Server
```

---

## 8. State Management

### 8.1 State storage layout

Each app × environment combination gets its own state file within a single shared
storage account managed by the Platform team.

```
Storage account:  tfstateorgdevops
Container:        tfstate
Blob keys:
  myapp/dev.tfstate
  myapp/test.tfstate
  myapp/stage.tfstate
  myapp/prod.tfstate
  otherapp/dev.tfstate
  ...
```

### 8.2 bootstrap-state.sh (platform team runs once per new app)

```bash
#!/bin/bash
# scripts/bootstrap-state.sh
# Run once when onboarding a new app. Creates state directories.
# Usage: ./bootstrap-state.sh <service_id>

set -euo pipefail

SERVICE_ID="${1:?Usage: bootstrap-state.sh <service_id>}"
TF_STATE_RG="${TF_STATE_RG:?Set TF_STATE_RG env var}"
TF_STATE_SA="${TF_STATE_SA:?Set TF_STATE_SA env var}"
CONTAINER="tfstate"

echo "Bootstrapping Terraform state for: ${SERVICE_ID}"

# Ensure container exists (idempotent)
az storage container create \
  --name "${CONTAINER}" \
  --account-name "${TF_STATE_SA}" \
  --resource-group "${TF_STATE_RG}" \
  --auth-mode login \
  --output none

for ENV in dev test stage prod; do
  BLOB_KEY="${SERVICE_ID}/${ENV}.tfstate"
  echo "  Verifying state key: ${BLOB_KEY}"
done

echo "Done. State paths ready for ${SERVICE_ID} across all environments."
```

### 8.3 State locking

Azure Blob Storage provides automatic state locking via blob lease.
No additional configuration required. Terraform will display a clear error
if two pipeline runs attempt to modify the same state simultaneously.

---

## 9. Secret Management with Azure Key Vault

### 9.1 Pattern: Key Vault reference in App Service app settings

Modules should support Key Vault reference syntax natively so secrets never
pass through the pipeline as plaintext.

```hcl
# In modules/azure-app-service/main.tf
# App settings can reference Key Vault secrets using @Microsoft.KeyVault() syntax
# The managed identity on the App Service must have Key Vault Secrets User role.

app_settings = merge(var.app_settings, {
  "ConnectionStrings__Default" = "@Microsoft.KeyVault(SecretUri=${var.key_vault_connection_string_uri})"
  "ida:ClientSecret"           = "@Microsoft.KeyVault(SecretUri=${var.key_vault_client_secret_uri})"
})
```

### 9.2 ADO variable group — Key Vault linkage

In ADO: Library → Variable Groups → Link secrets from Azure Key Vault.

```
Variable group name:  kv-platform-shared
Key Vault name:       kv-platform-shared-eastus2
Secrets to link:
  - ARM_CLIENT_ID
  - ARM_CLIENT_SECRET
  - ARM_SUBSCRIPTION_ID
  - ARM_TENANT_ID
  - TF_STATE_RG
  - TF_STATE_SA
```

---

## 10. Branch and PR Conventions

Mirrors the git-flow pattern from the Ansible architecture:

### Current minor version (patch release)

```
feature/* → dev → master → Releases/<patch-version>
```

### Preview / next minor version

```
feature/* → Preview/<next-version>
```

### Promoting preview to release

```
Step 1:  dev → Preview/<next-version>    (force merge conflict resolution)
Step 2:  Preview/<next-version> → dev → master → Releases/<next-version>
```

### terraform-platform-library specific

The library repo has additional PR requirements:

- All module changes must include a `ReleaseNotes.md` update.
- All new modules must include `README.md` with input/output table.
- `.vsts-ci.yml` runs `terraform validate` and `terraform fmt --check` on every PR.
- Tags follow semantic versioning: `v1.2.3`. `latest-stable` is a floating tag updated
  by the Platform team after each validated release.

---

## 11. Testing Strategy

### 11.1 Library CI pipeline (.vsts-ci.yml in terraform-platform-library)

```yaml
# .vsts-ci.yml — runs on every PR to the library repo
trigger:
  branches:
    include:
      - dev
      - master
      - feature/*

pool:
  vmImage: ubuntu-22.04

steps:
  - task: TerraformInstaller@1
    inputs:
      terraformVersion: "1.7.5"

  - bash: |
      for dir in modules/*/; do
        echo "=== Validating module: $dir ==="
        cd "$dir"
        terraform init -backend=false
        terraform validate
        terraform fmt -check -recursive
        cd -
      done
    displayName: "Validate all modules"

  - bash: |
      terraform fmt -check -recursive pipeline-templates/
    displayName: "Lint pipeline templates (YAML fmt check)"
```

### 11.2 Integration tests per module (tests/ folder pattern)

```
modules/
  azure-app-service/
    tests/
      test_basic_app_service.tfvars       # Minimal config
      test_with_vnet.tfvars               # With VNet integration
      test_with_auth.tfvars               # With auth_settings_v2
      run_tests.sh                        # Runs terraform apply + terraform destroy
```

```bash
# modules/azure-app-service/tests/run_tests.sh
#!/bin/bash
# Runs integration tests against a real Azure subscription (sandbox).
# Called by CI on merge to dev.

set -euo pipefail
TEST_RG="rg-tf-module-tests-$(date +%s)"

az group create --name "${TEST_RG}" --location eastus2

for tfvars in tests/test_*.tfvars; do
  echo "=== Running test: ${tfvars} ==="
  terraform apply -var-file="${tfvars}" -var="resource_group_name=${TEST_RG}" -auto-approve
  terraform destroy -var-file="${tfvars}" -var="resource_group_name=${TEST_RG}" -auto-approve
done

az group delete --name "${TEST_RG}" --yes --no-wait
echo "All tests passed."
```

---

## 12. Onboarding a New App Team

### 12.1 new-app-onboard.sh (platform team runs this)

```bash
#!/bin/bash
# scripts/new-app-onboard.sh
# Usage: ./new-app-onboard.sh <service_id> <owning_team> <ado_project>

set -euo pipefail

SERVICE_ID="${1:?Provide service_id}"
OWNING_TEAM="${2:?Provide owning_team}"
ADO_PROJECT="${3:?Provide ADO project name}"

echo "Onboarding new application: ${SERVICE_ID}"

# 1. Bootstrap state storage
./scripts/bootstrap-state.sh "${SERVICE_ID}"

# 2. Create ADO variable group for app-specific secrets
az devops variable-group create \
  --name "kv-${SERVICE_ID}-secrets" \
  --project "${ADO_PROJECT}" \
  --variables "placeholder=placeholder" \
  --output none

echo "Created variable group: kv-${SERVICE_ID}-secrets"

# 3. Print instructions for app team
cat <<EOF

=====================================================
 Onboarding complete for: ${SERVICE_ID}
=====================================================

App team next steps:
  1. Copy root-module-template/ to your repo as platform/
  2. Set serviceId: "${SERVICE_ID}" in azure-pipelines.yml
  3. Fill in platform/tfvars/dev.tfvars with:
       app_name            = "${SERVICE_ID}"
       resource_group_name = "rg-${SERVICE_ID}-dev"
       owning_team         = "${OWNING_TEAM}"
  4. Repeat tfvars for test, stage, prod environments
  5. Raise a PR to dev branch

Platform team will:
  - Populate kv-${SERVICE_ID}-secrets variable group
  - Grant pipeline service principal access to target subscriptions
  - Create ADO environments (dev/test/stage/prod) with approval gates

Documentation: https://dev.azure.com/${ADO_PROJECT}/_git/terraform-platform-library?path=/docs/ONBOARDING.md
EOF
```

### 12.2 App team checklist (minimum viable onboarding)

```
[ ] azure-pipelines.yml created — set serviceId and feature flags
[ ] platform/main.tf created — reference correct modules from library
[ ] platform/variables.tf created
[ ] platform/backend.tf created (copy from onboarding template)
[ ] platform/tfvars/dev.tfvars completed
[ ] platform/tfvars/prod.tfvars completed
[ ] Variable group kv-<serviceId>-secrets exists in ADO (Platform team creates)
[ ] ADO pipeline created pointing to azure-pipelines.yml
[ ] ADO environments created: dev, test, stage, prod
[ ] First pipeline run: set planOnly=true, review plan output
[ ] Confirm plan output matches expected resources
[ ] Re-run with planOnly=false for dev
```

---

## 13. File-by-File Implementation Reference

### Files the Platform team owns (in terraform-platform-library)

| File | Purpose | Who writes it |
|---|---|---|
| `pipeline-templates/pipeline-entry.yml` | Main ADO template, receives parameters, delegates to stages | Platform team |
| `pipeline-templates/stages/stage-plan.yml` | Plan stage | Platform team |
| `pipeline-templates/stages/stage-apply.yml` | Apply stage | Platform team |
| `pipeline-templates/stages/stage-approve.yml` | Manual approval gate for prod | Platform team |
| `pipeline-templates/stages/stage-destroy.yml` | Destroy stage | Platform team |
| `pipeline-templates/steps/steps-terraform-init.yml` | Init with backend config injection | Platform team |
| `pipeline-templates/steps/steps-terraform-plan.yml` | Plan + publish artifact | Platform team |
| `pipeline-templates/steps/steps-terraform-apply.yml` | Download plan artifact + apply | Platform team |
| `modules/azure-app-service/` | Opinionated App Service module | Platform team |
| `modules/azure-app-service-plan/` | App Service Plan module | Platform team |
| `modules/azure-sql/` | Azure SQL Server + Database module | Platform team |
| `modules/azure-key-vault/` | Key Vault with RBAC and managed identity wiring | Platform team |
| `scripts/bootstrap-state.sh` | Creates blob state path for new app | Platform team |
| `scripts/new-app-onboard.sh` | Full onboarding automation | Platform team |
| `.vsts-ci.yml` | CI for the library itself | Platform team |

### Files the App team owns (in their application repo)

| File | Purpose | Who writes it |
|---|---|---|
| `azure-pipelines.yml` | Thin wrapper — only file with team-specific values | App team |
| `platform/main.tf` | Root module referencing library modules by source + tag | App team (from template) |
| `platform/variables.tf` | Variable declarations | App team (from template) |
| `platform/outputs.tf` | Output declarations | App team (from template) |
| `platform/backend.tf` | Empty backend block (config injected at pipeline init) | Generated by onboarding |
| `platform/tfvars/dev.tfvars` | Dev environment variable values | App team |
| `platform/tfvars/test.tfvars` | Test environment variable values | App team |
| `platform/tfvars/stage.tfvars` | Stage environment variable values | App team |
| `platform/tfvars/prod.tfvars` | Prod environment variable values | App team |

### Files nobody should edit (auto-managed)

| File | Managed by |
|---|---|
| `platform/backend.tf` | Onboarding script |
| `*.tfstate` blobs in storage account | Terraform runtime |
| ADO variable group `kv-platform-shared` | Platform team via Key Vault |

---

## Appendix: GitHub Copilot Implementation Sequence

When using this document to drive implementation, follow this exact order:

```
Step 1:  Create terraform-platform-library repo. Commit skeleton folder structure.
Step 2:  Implement modules/ — start with azure-app-service-plan, then azure-app-service.
Step 3:  Implement pipeline-templates/steps/ — init, validate, plan, apply in that order.
Step 4:  Implement pipeline-templates/stages/ — plan, approve, apply, destroy.
Step 5:  Implement pipeline-templates/pipeline-entry.yml — wire up stages with parameter conditions.
Step 6:  Implement scripts/bootstrap-state.sh and new-app-onboard.sh.
Step 7:  Add .vsts-ci.yml to the library repo.
Step 8:  Create a sample app repo. Copy root-module-template/ to platform/.
Step 9:  Write azure-pipelines.yml for the sample app (thin wrapper).
Step 10: Write platform/tfvars/dev.tfvars for the sample app.
Step 11: Run bootstrap-state.sh for the sample app.
Step 12: Run the pipeline with planOnly=true. Validate plan output.
Step 13: Run the pipeline with planOnly=false for dev environment.
Step 14: Tag the library repo: git tag v1.0.0 && git tag -f latest-stable.
```