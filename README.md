# overnesta-infra

Azure Bicep infrastructure for Rental Management. Its two apps run on a shared Azure platform.

| App | Purpose | Workload | Source repo |
|---|---|---|---|
| Guest Check-in | Gives guests check-in details, instructions, and guides | `overnesta-checkin` | `overnesta` |
| Rental Manager | Handles reservations, invoicing, and accounting | `rentalmgr` | `rental-manager` |

## Infrastructure

- `main.bicep` deploys the shared platform first, then deploys both apps in parallel.
- `shared.bicep` provisions the Container Apps environment, Log Analytics workspace, Service Bus namespace, and container registry.
- `app.bicep` provisions each app's resource group, Static Web App, Container App, and any queues it owns in the shared Service Bus namespace. Rental Manager's file-processing request and response queues are configured in `params/dev.bicepparam`.
- `naming.bicep` defines resource names and default tags. `modules/` contains reusable resource templates.

Resource names use `<type>-<workload>-<env>` and resource groups use `rg-<workload>-<env>-<location>`. The shared platform uses the `overnesta` workload name.

## Deploy

Run the **Deploy** workflow in GitHub and select the environment. To deploy dev from the command line, run the following from the repository root.

```bash
az deployment sub create --location uksouth --parameters params/dev.bicepparam
```

To add an environment, create a `params/<env>.bicepparam` file targeting `main.bicep` and add the environment to the Deploy workflow's choices.
