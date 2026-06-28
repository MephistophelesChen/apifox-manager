---
name: apifox-manager
description: "Apifox API documentation management and automated testing skill. Manage interface documentation, data models, test cases, environment configurations, and more in Apifox projects. Supports creating, updating, and deleting interfaces via CLI, managing test cases and scenarios, configuring environment variables, importing/exporting data, managing branches and merge requests. Trigger this skill when users mention Apifox, API documentation, interface testing, API automated testing, Mock services, or API collaboration platforms."
---

# Apifox Manager

Apifox API documentation management and automated testing skill. Manage Apifox projects comprehensively through the CLI, including interface design, automated testing, environment configuration, data import/export, branch collaboration, and more.

## Workflow

### 1. Environment Check and Preparation

Before executing any operations, check if the environment is ready:

```bash
# Check Node.js version
node -v

# Check if Apifox CLI is installed
apifox -v

# Check if logged in
apifox whoami
```

If not logged in, the user needs to provide:
- **API Access Token**: In Apifox Web → Avatar → Account Settings → API Access Tokens → New
- **Project ID**: In Project Settings → Basic Settings → Basic Information → Project ID

Login command:
```bash
apifox login --with-token <your-token>
```

### 2. Pre-Operation Confirmation

**Important Principle**: Before executing any operation that may modify the project, you must clearly inform the user what will be done and get explicit confirmation before proceeding.

Example confirmation:
```
I will perform the following operations:
- Operation type: Create interface
- Target project: Project ID <your-project-id>
- Operation details: Create a GET /api/users interface for fetching user list

Please confirm to continue?
```

### 3. Execute Operations

Select appropriate command combinations based on user requirements. See `references/workflows.md` for common operation workflows.

### 4. Verify Results

After completing operations, verify the results meet expectations:
```bash
# View the newly created resource
apifox endpoint get <endpointId> --project <projectId>

# Or list all resources
apifox endpoint list --project <projectId>
```

## Core Capabilities

### Interface Management

```bash
# List all interfaces
apifox endpoint list --project <projectId>

# Create interface (requires JSON file)
apifox endpoint create --project <projectId> --file ./endpoint.json

# Update interface
apifox endpoint update <endpointId> --project <projectId> --file ./endpoint-update.json

# Delete interface
apifox endpoint delete <endpointId> --project <projectId>
```

**Interface Creation JSON Format Example:**
```json
{
  "name": "Get User List",
  "method": "get",
  "path": "/api/users",
  "status": "designing",
  "description": "Get all users in the system",
  "tags": ["User Management"],
  "parameters": {
    "query": [
      {
        "id": "page#0",
        "name": "page",
        "required": false,
        "description": "Page number",
        "type": "number"
      }
    ]
  },
  "responses": [
    {
      "name": "Success",
      "code": 200,
      "contentType": "json",
      "description": "Return user list"
    }
  ]
}
```

### Data Model Management

```bash
# List all data models
apifox schema list --project <projectId>

# Create data model
apifox schema create --project <projectId> --file ./schema.json

# Update data model
apifox schema update <schemaId> --project <projectId> --file ./schema-update.json

# Delete data model
apifox schema delete <schemaId> --project <projectId>
```

### Automated Testing

```bash
# List test cases
apifox test-case list --project <projectId>

# Create test case
apifox test-case create --project <projectId> --file ./test-case.json

# List scenario cases
apifox test-scenario list --project <projectId>

# Create scenario case
apifox test-scenario create --project <projectId> --file ./scenario.json

# Run scenario case
apifox test-scenario run <scenarioId> --project <projectId> --environment <envId>
```

### Environment and Variable Management

```bash
# List environments
apifox environment list --project <projectId>

# Create environment
apifox environment create <name> --project <projectId> --base-url <url>

# List variables
apifox variables list --project <projectId> --scope global

# Set variable
apifox variables set --project <projectId> --scope global --key <key> --value <value>
```

### Import/Export

```bash
# Import OpenAPI/Swagger
apifox import --project <projectId> --format openapi --file ./openapi.json

# Export as OpenAPI
apifox export --project <projectId> --format openapi --output ./openapi.json
```

### Branch Management

```bash
# List branches
apifox branch list --project <projectId> --type all

# Create branch
apifox branch create --project <projectId> --type sprint --name "feature-xxx" --from main

# Merge branch
apifox branch merge --project <projectId> --from <sourceBranch> --to main
```

## JSON Schema Reference

Before creating complex resources, check the corresponding JSON Schema:

```bash
# View interface creation Schema
apifox cli-schema get endpoint-create

# View test case creation Schema
apifox cli-schema get test-case-create

# Validate JSON file
apifox cli-schema validate endpoint-create --file ./endpoint.json
```

## Common Workflows

See `references/workflows.md` for detailed common workflows.

## Project Configuration

You can create `.apifox/settings.json` in the project root to save the default project ID:

```json
{
  "projectId": "<your-project-id>"
}
```

This avoids specifying the `--project` parameter for every operation.

## Important Notes

1. **Pre-Operation Confirmation**: Inform the user and get confirmation before any modification operation
2. **Schema Validation**: Use `cli-schema validate` to validate JSON files before creating complex resources
3. **Branch Protection**: Main branches are protected by default, modifications require merge requests
4. **Data Backup**: Export project data before important operations
5. **Permission Check**: Ensure the user has sufficient project permissions for the corresponding operations

## Troubleshooting

### Login Failed
- Check if the token format is correct (should start with `afxp_`)
- Confirm the token has not expired
- Check network connection

### Command Execution Failed
- Check if the project ID is correct
- Confirm the user has corresponding permissions for the project
- Use `--verbose` parameter for detailed error information

### JSON Format Error
- Use `cli-schema validate` to validate JSON files
- Check if required fields are complete
- Confirm field types and formats comply with Schema requirements
