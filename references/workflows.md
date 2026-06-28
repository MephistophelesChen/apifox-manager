# Apifox Common Workflows

## Table of Contents

- [Project Initialization](#project-initialization)
- [Interface Design Workflow](#interface-design-workflow)
- [Automated Testing Workflow](#automated-testing-workflow)
- [Environment Configuration Workflow](#environment-configuration-workflow)
- [Data Import/Export Workflow](#data-importexport-workflow)
- [Branch Collaboration Workflow](#branch-collaboration-workflow)
- [Batch Operations Workflow](#batch-operations-workflow)

---

## Project Initialization

### First Time Using Apifox CLI

```bash
# 1. Install Apifox CLI
npm install -g apifox-cli

# 2. Verify installation
apifox -v

# 3. Login
apifox login --with-token <your-api-access-token>

# 4. Verify login
apifox whoami

# 5. View project list
apifox project list

# 6. Create project config file (optional)
echo '{"projectId": "<your-project-id>"}' > .apifox/settings.json
```

### Get API Access Token

1. Login to Apifox Web: https://app.apifox.com
2. Click avatar → Account Settings → API Access Tokens
3. Click "New"
4. Enter token name (e.g., "CLI"), select expiration
5. Click "Save and Generate Token"
6. Copy and save the token (displayed only once)

### Get Project ID

1. Open project in Apifox
2. Left sidebar → Project Settings → Basic Settings
3. Find "Project ID" in basic information
4. Copy Project ID

---

## Interface Design Workflow

### Create New Interface

```bash
# 1. View interface creation JSON Schema
apifox cli-schema get endpoint-create

# 2. Create interface JSON file
cat > new-endpoint.json << 'EOF'
{
  "name": "Create User",
  "method": "post",
  "path": "/api/users",
  "status": "designing",
  "description": "Create a new user",
  "tags": ["User Management"],
  "requestBody": {
    "type": "application/json",
    "jsonSchema": {
      "type": "object",
      "properties": {
        "name": {
          "type": "string",
          "description": "Username"
        },
        "email": {
          "type": "string",
          "description": "Email"
        }
      },
      "required": ["name", "email"]
    }
  },
  "responses": [
    {
      "name": "Success",
      "code": 201,
      "contentType": "json",
      "description": "Created successfully"
    }
  ]
}
EOF

# 3. Validate JSON file
apifox cli-schema validate endpoint-create --file new-endpoint.json

# 4. Create interface
apifox endpoint create --project <projectId> --file new-endpoint.json
```

### Batch Create Interfaces

```bash
# 1. Prepare interface list JSON
cat > endpoints.json << 'EOF'
[
  {
    "name": "Get User List",
    "method": "get",
    "path": "/api/users",
    "status": "designing"
  },
  {
    "name": "Get User Details",
    "method": "get",
    "path": "/api/users/{id}",
    "status": "designing"
  },
  {
    "name": "Update User",
    "method": "put",
    "path": "/api/users/{id}",
    "status": "designing"
  }
]
EOF

# 2. Loop to create interfaces
for i in $(seq 0 2); do
  echo "[$i]" | jq -c "." > temp.json
  jq ".[$i]" endpoints.json > temp-endpoint.json
  apifox endpoint create --project <projectId> --file temp-endpoint.json
done
```

### Update Interface Status

```bash
# Batch update interface status
apifox endpoint list --project <projectId> --output json | \
  jq -r '.data[].id' | while read endpoint_id; do
    apifox endpoint update $endpoint_id --project <projectId> --status testing
  done
```

---

## Automated Testing Workflow

### Create Test Case

```bash
# 1. View test case creation JSON Schema
apifox cli-schema get test-case-create

# 2. Create test case JSON
cat > test-case.json << 'EOF'
{
  "name": "Test Get User List",
  "endpointId": "<endpointId>",
  "responseId": "<responseId>",
  "steps": [
    {
      "type": "httpApi",
      "name": "Send Request",
      "httpApiId": "<endpointId>",
      "httpApiCaseId": "<caseId>"
    }
  ],
  "assertions": [
    {
      "type": "statusCode",
      "operator": "equals",
      "expected": "200"
    }
  ]
}
EOF

# 3. Create test case
apifox test-case create --project <projectId> --file test-case.json
```

### Create Scenario Case

```bash
# 1. View scenario case creation JSON Schema
apifox cli-schema get test-scenario-create

# 2. Create scenario case JSON
cat > scenario.json << 'EOF'
{
  "name": "User Management Complete Flow",
  "description": "Test user create, query, update, delete complete flow",
  "steps": [
    {
      "type": "httpApi",
      "name": "Create User",
      "httpApiId": "<createEndpointId>",
      "httpApiCaseId": "<createCaseId>"
    },
    {
      "type": "httpApi",
      "name": "Query User",
      "httpApiId": "<getEndpointId>",
      "httpApiCaseId": "<getCaseId>"
    },
    {
      "type": "httpApi",
      "name": "Update User",
      "httpApiId": "<updateEndpointId>",
      "httpApiCaseId": "<updateCaseId>"
    }
  ]
}
EOF

# 3. Create scenario case
apifox test-scenario create --project <projectId> --file scenario.json
```

### Run Tests

```bash
# 1. View available environments
apifox environment list --project <projectId>

# 2. Run scenario case
apifox test-scenario run <scenarioId> --project <projectId> --environment <envId>

# 3. Run test suite
apifox test-suite run <suiteId> --project <projectId> --environment <envId>

# 4. Use apifox run (with report)
apifox run -t <scenarioId> -e <envId> -r cli,html --upload-report
```

---

## Environment Configuration Workflow

### Create Environment

```bash
# 1. Create development environment
apifox environment create "Development" --project <projectId> --base-url http://localhost:3000

# 2. Create testing environment
apifox environment create "Testing" --project <projectId> --base-url https://test-api.example.com

# 3. Create production environment
apifox environment create "Production" --project <projectId> --base-url https://api.example.com
```

### Configure Environment Variables

```bash
# 1. Set global variable
apifox variables set --project <projectId> --scope global --key API_KEY --value "your-api-key"

# 2. Set environment variable
apifox variables set --project <projectId> --scope environment --key BASE_URL --value "http://localhost:3000"

# 3. Import variables
apifox variables import --project <projectId> --scope global --file variables.json

# 4. Export variables
apifox variables export --project <projectId> --scope global --output exported-variables.json
```

---

## Data Import/Export Workflow

### Import OpenAPI/Swagger

```bash
# 1. Import OpenAPI file
apifox import --project <projectId> --format openapi --file ./swagger.json

# 2. Import Postman collection
apifox import --project <projectId> --format postman --file ./postman-collection.json

# 3. Import HAR file
apifox import --project <projectId> --format har --file ./network.har
```

### Export Project Data

```bash
# 1. Export as OpenAPI
apifox export --project <projectId> --format openapi --output ./openapi.json

# 2. Export as Markdown
apifox export --project <projectId> --format markdown --output ./api-docs.md

# 3. Export as HTML
apifox export --project <projectId> --format html --output ./api-docs.html

# 4. Export as Postman
apifox export --project <projectId> --format postman --output ./postman.json
```

### Auto Import Configuration

```bash
# 1. Create auto import setting
cat > auto-import.json << 'EOF'
{
  "name": "GitHub Repo Sync",
  "sourceType": "git",
  "sourceConfig": {
    "repoUrl": "https://github.com/your-org/your-repo",
    "filePath": "docs/openapi.json",
    "branch": "main"
  },
  "schedule": "daily"
}
EOF

apifox import auto-import create --project <projectId> --file auto-import.json
```

---

## Branch Collaboration Workflow

### Create Feature Branch

```bash
# 1. Create iteration branch
apifox branch create --project <projectId> --type sprint --name "feature/user-management" --from main

# 2. Switch to new branch (in Apifox client)

# 3. Create interface in branch
apifox endpoint create --project <projectId> --branch "feature/user-management" --file endpoint.json
```

### Merge Branch

```bash
# 1. Preview merge diff
apifox merge-request preview --project <projectId> --from "feature/user-management" --to main

# 2. Direct merge (unprotected branches)
apifox branch merge --project <projectId> --from "feature/user-management" --to main

# 3. Create merge request (protected branches)
apifox merge-request create --project <projectId> --to main --from "feature/user-management" --reviewer-ids 123456 --endpoint-ids 1,2,3
```

### AI Branch Workflow

```bash
# 1. Create AI branch
apifox branch create --project <projectId> --type ai --name "ai/20260628-from-main-new-api" --from main

# 2. Make changes in AI branch
# (use --branch parameter to specify branch)

# 3. Archive AI branch when done
apifox branch archive "ai/20260628-from-main-new-api" --project <projectId> --type ai
```

---

## Batch Operations Workflow

### Batch Update Interface Status

```bash
# Update all designing status interfaces to testing
apifox endpoint list --project <projectId> --output json | \
  jq -r '.data[] | select(.status == "designing") | .id' | while read id; do
    echo "Updating endpoint $id..."
    apifox endpoint update $id --project <projectId> --status testing
  done
```

### Batch Delete Interfaces

```bash
# Delete all deprecated status interfaces
apifox endpoint list --project <projectId> --output json | \
  jq -r '.data[] | select(.status == "deprecated") | .id' | while read id; do
    echo "Deleting endpoint $id..."
    apifox endpoint delete $id --project <projectId>
  done
```

### Batch Create Folders

```bash
# Create multiple folders
for folder_name in "User Management" "Order Management" "Product Management" "Payment Management"; do
  echo "Creating folder: $folder_name"
  apifox folder create --project <projectId> --type endpoint --name "$folder_name"
done
```

### Export All Interface Documentation

```bash
# Export as Markdown
apifox export --project <projectId> --format markdown --output "./docs/api-$(date +%Y%m%d).md"

# Export as OpenAPI
apifox export --project <projectId> --format openapi --output "./docs/openapi-$(date +%Y%m%d).json"
```

---

## Troubleshooting Workflow

### Check Login Status

```bash
# Check current logged-in user
apifox whoami

# If not logged in, re-login
apifox login --with-token <token>
```

### Check Project Access Permissions

```bash
# List accessible projects
apifox project list

# Check specific project
apifox project get <projectId>
```

### View Detailed Error Information

```bash
# Use --verbose parameter
apifox endpoint list --project <projectId> --verbose
```

### Validate JSON Files

```bash
# Validate interface JSON
apifox cli-schema validate endpoint-create --file endpoint.json

# Validate test case JSON
apifox cli-schema validate test-case-create --file test-case.json
```