Product Requirements Document (PRD): Azure Infrastructure as Code (IaC) Terraform Modules
1. Project Overview
Objective:
Establish a centralized Infrastructure as Code (IaC) repository using Terraform. This "Infra Repo" will contain modularized, reusable, and standardized Terraform templates for all approved Azure resource types used by our team.

Architecture & Workflow:

Infra Repo: Holds generic, heavily parameterized Terraform modules (e.g., modules/app_service, modules/postgres_flexible_server).

Project Repos: Future product deployments will reference the modules from the Infra Repo via source links and provide project-specific variables (tfvars) to execute deployments seamlessly.

2. Scope of Work (Azure Resource Types)
Based on the provided team manifest, Terraform modules must be created for the following Azure resources. These have been categorized logically for phased implementation:

Phase 1: Foundation, Networking & Security

Virtual network (VNet)

Network security group (NSG)

Network Interface (NIC)

Public IP address

Network Watcher

Private DNS zone

Key vault

SSH key

Phase 2: Data & Storage

Storage account

Disk & Snapshot

SQL server & SQL database

Azure Database for PostgreSQL flexible server

Data factory (V2)

Phase 3: Compute & Application Hosting

App Service plan

App Service

Function App

Container registry (ACR)

Container Apps Environment

Container App

Virtual machine (VM)

Phase 4: Integration & Messaging

Logic app (Consumption)

Logic App (Standard) / Logic Apps Template

API Connection

Event Hubs Namespace

Phase 5: Monitoring, Management & Automation

Log Analytics workspace

Application Insights

Data collection rule

Action group

Metric alert rule & Smart detector alert rule

Shared dashboard

Automation Account & Runbook

Azure Load Testing

3. Terraform Module Standards & Best Practices
The coding agent must strictly adhere to the following standards when generating the module files:

File Structure per Module: Each module must contain at minimum:

main.tf (Resource definitions)

variables.tf (Input parameters with descriptions and types)

outputs.tf (Return values like IDs, endpoints, connection strings)

README.md (Auto-generated documentation explaining usage and inputs)

Variables: Hardcoding is strictly prohibited. Use descriptive variables. Include default values where sensible, but enforce strict typing (e.g., type = string, type = map(string)).

Naming Conventions: Allow dynamic naming by accepting prefixes/suffixes or full names as variables. Ensure Azure naming constraints (length, allowed characters) are respected via variable validation blocks.

Tags: Every resource must accept a tags variable (type = map(string)) to merge with default organizational tags.

Security: Outputs containing secrets (e.g., connection strings, Key Vault URIs) must be marked with sensitive = true.

4. Agent Execution Plan (Step-by-Step)
Instructions for the AI Agent: Execute these steps sequentially. Create the files, and after finishing each phase, pause and present a summary of what was created. Ask the user if any specific configurations (like specific SKUs, network rules, or peering setups) are required before moving to the next phase.

Step 1: Setup Repository Structure
Initialize the directory structure.

Create the root README.md outlining the repository purpose.

Create a generic provider.tf template that project repos can copy.

Action: Create folder /modules/ and sub-folders for all resources listed in Section 2.

Step 2: Implement Phase 1 (Foundation & Networking)
Develop modules for VNet, Subnets (nested within VNet module or separate), NSG, NIC, Public IP, Private DNS, Network Watcher, SSH Keys, and Key Vault.

Agent Prompt to User: "Phase 1 complete. Do you have specific requirements for Key Vault access policies/RBAC, or default NSG rules you want baked into the module?"

Step 3: Implement Phase 2 (Data & Storage)
Develop modules for Storage Accounts, Managed Disks, Snapshots, Azure SQL (Server + DB), Postgres Flexible Server, and Data Factory V2.

Agent Prompt to User: "Phase 2 complete. For the database modules, should I include firewall rule configurations, private endpoint inputs, or AD administrator blocks by default?"

Step 4: Implement Phase 3 (Compute & Hosting)
Develop modules for App Service Plan, App Service, Function App, Container Registry, Container Apps Env, Container App, and Virtual Machine.

Agent Prompt to User: "Phase 3 complete. Virtual Machines and App Services have many SKUs and OS profiles. I have exposed these as variables. Do you want to restrict allowed SKUs using variable validation?"

Step 5: Implement Phase 4 (Integration & Messaging)
Develop modules for Logic Apps (Standard & Consumption), API Connections, and Event Hubs Namespace.

Agent Prompt to User: "Phase 4 complete. For API connections, would you like me to parameterize specific connection types (like Office365, ServiceBus), or keep it completely generic?"

Step 6: Implement Phase 5 (Monitoring & Automation)
Develop modules for Log Analytics, App Insights, Data Collection Rules, Action Groups, Alerts (Metric & Smart Detector), Dashboards, Automation Accounts, Runbooks, and Load Testing.

Agent Prompt to User: "Phase 5 complete. Should I configure the App Service/Function App modules from Phase 3 to automatically link to the App Insights module?"

5. Agent Instructions & Rules of Engagement
Dear AI Agent (Cursor/Antigravity), when processing this PRD, adhere to the following rules:

Do not hallucinate specific business logic. If a configuration choice is highly specific to a company's architecture (e.g., specific CIDR blocks, specific Active Directory Tenant IDs), expose it as a variable.

Ask Questions: If an Azure resource has multiple deployment models (e.g., Logic App Standard vs Consumption) and you are unsure how to structure the module, STOP and ask the user.

Use azurerm Provider: Assume the latest stable azurerm provider. Include terraform { required_providers { ... } } blocks in every module.

Output Readability: Whenever you generate a module, ensure the outputs.tf exports the .id and .name attributes as a bare minimum, as these are required for cross-module dependencies.

End of PRD

How to use this:
Save the above text into a file named Terraform_Modules_PRD.md.

Open your project in Cursor / Antigravity.

Reference this file in the AI chat (e.g., @Terraform_Modules_PRD.md) and write a prompt like: "Please read this PRD and begin executing Step 1 and Step 2. Ask me the questions prompted at the end of Step 2 once you are done."

generate md file as output for above response shared by you

I have generated the Markdown file for the Product Requirements Document (PRD). You can access it directly below:
MD icon
 Terraform_...odules_PRD 
MD

Terraform_Modules_PRD.md

You can feed this file directly into Cursor or Antigravity to begin the automated setup of your Azure Terraform modules.





Your Quantanite chats aren’t used to improve our models. Gemini is AI and can make mistakes. Your privacy & GeminiOpens in a new window

# Product Requirements Document (PRD): Azure Infrastructure as Code (IaC) Terraform Modules

## 1. Project Overview
**Objective:**
Establish a centralized Infrastructure as Code (IaC) repository using Terraform. This "Infra Repo" will contain modularized, reusable, and standardized Terraform templates for all approved Azure resource types used by our team. 

**Architecture & Workflow:**
* **Infra Repo:** Holds generic, heavily parameterized Terraform modules (e.g., `modules/app_service`, `modules/postgres_flexible_server`).
* **Project Repos:** Future product deployments will reference the modules from the Infra Repo via source links and provide project-specific variables (`tfvars`) to execute deployments seamlessly.

## 2. Scope of Work (Azure Resource Types)
Based on the provided team manifest, Terraform modules must be created for the following Azure resources. These have been categorized logically for phased implementation:

**Phase 1: Foundation, Networking & Security**
* Virtual network (VNet)
* Network security group (NSG)
* Network Interface (NIC)
* Public IP address
* Network Watcher
* Private DNS zone
* Key vault
* SSH key

**Phase 2: Data & Storage**
* Storage account
* Disk & Snapshot
* SQL server & SQL database
* Azure Database for PostgreSQL flexible server
* Data factory (V2)

**Phase 3: Compute & Application Hosting**
* App Service plan
* App Service
* Function App
* Container registry (ACR)
* Container Apps Environment
* Container App
* Virtual machine (VM)

**Phase 4: Integration & Messaging**
* Logic app (Consumption)
* Logic App (Standard) / Logic Apps Template
* API Connection
* Event Hubs Namespace

**Phase 5: Monitoring, Management & Automation**
* Log Analytics workspace
* Application Insights
* Data collection rule
* Action group
* Metric alert rule & Smart detector alert rule
* Shared dashboard
* Automation Account & Runbook
* Azure Load Testing

---

## 3. Terraform Module Standards & Best Practices
The coding agent must strictly adhere to the following standards when generating the module files:

* **File Structure per Module:** Each module must contain at minimum:
    * `main.tf` (Resource definitions)
    * `variables.tf` (Input parameters with descriptions and types)
    * `outputs.tf` (Return values like IDs, endpoints, connection strings)
    * `README.md` (Auto-generated documentation explaining usage and inputs)
* **Variables:** Hardcoding is strictly prohibited. Use descriptive variables. Include default values where sensible, but enforce strict typing (e.g., `type = string`, `type = map(string)`).
* **Naming Conventions:** Allow dynamic naming by accepting prefixes/suffixes or full names as variables. Ensure Azure naming constraints (length, allowed characters) are respected via variable validation blocks.
* **Tags:** Every resource must accept a `tags` variable (`type = map(string)`) to merge with default organizational tags.
* **Security:** Outputs containing secrets (e.g., connection strings, Key Vault URIs) must be marked with `sensitive = true`.

---

## 4. Agent Execution Plan (Step-by-Step)
*Instructions for the AI Agent: Execute these steps sequentially. Create the files, and after finishing each phase, pause and present a summary of what was created. Ask the user if any specific configurations (like specific SKUs, network rules, or peering setups) are required before moving to the next phase.*

### **Step 1: Setup Repository Structure**
* Initialize the directory structure.
* Create the root `README.md` outlining the repository purpose.
* Create a generic `provider.tf` template that project repos can copy.
* **Action:** Create folder `/modules/` and sub-folders for all resources listed in Section 2.

### **Step 2: Implement Phase 1 (Foundation & Networking)**
* Develop modules for VNet, Subnets (nested within VNet module or separate), NSG, NIC, Public IP, Private DNS, Network Watcher, SSH Keys, and Key Vault.
* **Agent Prompt to User:** *"Phase 1 complete. Do you have specific requirements for Key Vault access policies/RBAC, or default NSG rules you want baked into the module?"*

### **Step 3: Implement Phase 2 (Data & Storage)**
* Develop modules for Storage Accounts, Managed Disks, Snapshots, Azure SQL (Server + DB), Postgres Flexible Server, and Data Factory V2.
* **Agent Prompt to User:** *"Phase 2 complete. For the database modules, should I include firewall rule configurations, private endpoint inputs, or AD administrator blocks by default?"*

### **Step 4: Implement Phase 3 (Compute & Hosting)**
* Develop modules for App Service Plan, App Service, Function App, Container Registry, Container Apps Env, Container App, and Virtual Machine.
* **Agent Prompt to User:** *"Phase 3 complete. Virtual Machines and App Services have many SKUs and OS profiles. I have exposed these as variables. Do you want to restrict allowed SKUs using variable validation?"*

### **Step 5: Implement Phase 4 (Integration & Messaging)**
* Develop modules for Logic Apps (Standard & Consumption), API Connections, and Event Hubs Namespace.
* **Agent Prompt to User:** *"Phase 4 complete. For API connections, would you like me to parameterize specific connection types (like Office365, ServiceBus), or keep it completely generic?"*

### **Step 6: Implement Phase 5 (Monitoring & Automation)**
* Develop modules for Log Analytics, App Insights, Data Collection Rules, Action Groups, Alerts (Metric & Smart Detector), Dashboards, Automation Accounts, Runbooks, and Load Testing.
* **Agent Prompt to User:** *"Phase 5 complete. Should I configure the App Service/Function App modules from Phase 3 to automatically link to the App Insights module?"*

---

## 5. Agent Instructions & Rules of Engagement
Dear AI Agent (Cursor/Antigravity), when processing this PRD, adhere to the following rules:
1.  **Do not hallucinate specific business logic.** If a configuration choice is highly specific to a company's architecture (e.g., specific CIDR blocks, specific Active Directory Tenant IDs), expose it as a variable.
2.  **Ask Questions:** If an Azure resource has multiple deployment models (e.g., Logic App Standard vs Consumption) and you are unsure how to structure the module, **STOP** and ask the user.
3.  **Use `azurerm` Provider:** Assume the latest stable `azurerm` provider. Include `terraform { required_providers { ... } }` blocks in every module.
4.  **Output Readability:** Whenever you generate a module, ensure the `outputs.tf` exports the `.id` and `.name` attributes as a bare minimum, as these are required for cross-module dependencies.
Terraform_Modules_PRD.md
Displaying Terraform_Modules_PRD.md.