# Apifox Common Workflows

## Table of Contents

- [Project Initialization](#project-initialization)
- [Project Exploration (MANDATORY)](#project-exploration-mandatory)
- [Interface Design Workflow](#interface-design-workflow)
- [Read-Before-Write Pattern](#read-before-write-pattern)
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

## Project Exploration (MANDATORY)

**HARD RULE: You MUST explore the project structure BEFORE creating any resource.**

### Complete Project Exploration Script

```bash
#!/bin/bash
PROJECT_ID="<your-project-id>"

echo "=== 1. List Endpoint Folders (get folderIds) ==="
apifox folder list --project $PROJECT_ID --type endpoint

echo "=== 2. List Schema Folders ==="
apifox folder list --project $PROJECT_ID --type schema

echo "=== 3. List Test Scenario Folders ==="
apifox folder list --project $PROJECT_ID --type test-scenario

echo "=== 4. List All Endpoints (get moduleIds) ==="
apifox endpoint list --project $PROJECT_ID --output json

echo "=== 5. List Environments ==="
apifox environment list --project $PROJECT_ID

echo "=== 6. List Data Models ==="
apifox schema list --project $PROJECT_ID

echo "=== 7. List Test Cases ==="
apifox test-case list --project $PROJECT_ID

echo "=== 8. List Test Scenarios ==="
apifox test-scenario list --project $PROJECT_ID

echo "=== 9. List Branches ==="
apifox branch list --project $PROJECT_ID --type all
```

### Understanding the Output

**Folder List Output:**
```json
{
  "id": 12345,
  "name": "User Management",
  "parentId": 0,
  "type": "endpoint"
}
```
- `id` = folderId to use when creating endpoints
- `parentId` = 0 means root level, otherwise it's a sub-folder

**Endpoint List Output:**
```json
{
  "id": 67890,
  "name": "Get User List",
  "method": "get",
  "path": "/api/users",
  "moduleId": 501,
  "folderId": 12345,
  "status": "designing"
}
```
- `moduleId` = which module this endpoint belongs to
- `folderId` = which folder this endpoint is in

### How to Find the Right Folder

```bash
# List all endpoint folders
apifox folder list --project <projectId> --type endpoint

# If you need to find a specific folder by name:
apifox folder list --project <projectId> --type endpoint --output json | jq '.[] | select(.name == "User Management")'

# If you need to find sub-folders:
apifox folder list --project <projectId> --type endpoint --folder-id <parentFolderId>
```

### How to Check if Endpoint Already Exists

```bash
# List all endpoints and check for duplicates
apifox endpoint list --project <projectId> --output json | jq '.[] | select(.method == "get" and .path == "/api/users")'

# If empty, safe to create. If not empty, endpoint already exists.
```

---

## Interface Design Workflow

### Create New Endpoint (with folderId)

```bash
# 1. EXPLORE: List folders to find the correct folderId
apifox folder list --project <projectId> --type endpoint
# Note the folderId for "User Management" (e.g., 12345)

# 2. EXPLORE: Check if endpoint already exists
apifox endpoint list --project <projectId> --output json | jq '.[] | select(.method == "get" and .path == "/api/users")'
# If empty, proceed. If not, endpoint already exists.

# 3. VIEW SCHEMA: Check the required JSON structure
apifox cli-schema get endpoint-create

# 4. CREATE JSON: Prepare endpoint.json with folderId
cat > new-endpoint.json << 'EOF'
{
  "name": "Get User List",
  "method": "get",
  "path": "/api/users",
  "status": "designing",
  "description": "Get all users in the system",
  "tags": ["User Management"],
  "folderId": 12345,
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
EOF

# 5. VALIDATE: Check JSON against schema
apifox cli-schema validate endpoint-create --file new-endpoint.json

# 6. CONFIRM: Show user what will be created
echo "Will create: GET /api/users in folder 'User Management' (ID: 12345)"

# 7. CREATE: Create the endpoint
apifox endpoint create --project <projectId> --file new-endpoint.json

# 8. VERIFY: Confirm creation
apifox endpoint get <newEndpointId> --project <projectId>
```

### Create New Folder

```bash
# 1. EXPLORE: List existing folders to check for duplicates
apifox folder list --project <projectId> --type endpoint
# Check if "User Management" already exists

# 2. CREATE: Create folder at root level
apifox folder create --project <projectId> --type endpoint --name "User Management"

# 3. CREATE SUB-FOLDER: Create under parent
apifox folder create --project <projectId> --type endpoint --name "Auth" --parent <parentFolderId>

# 4. VERIFY: List folders to confirm
apifox folder list --project <projectId> --type endpoint
```

### Batch Create Endpoints

```bash
# 1. EXPLORE: List folders to get folderIds
apifox folder list --project <projectId> --type endpoint --output json > folders.json

# 2. EXPLORE: List existing endpoints to avoid duplicates
apifox endpoint list --project <projectId> --output json > existing.json

# 3. PREPARE: Create endpoints JSON with folderIds
cat > endpoints.json << 'EOF'
[
  {
    "name": "Get User List",
    "method": "get",
    "path": "/api/users",
    "folderId": 12345,
    "status": "designing"
  },
  {
    "name": "Get User Details",
    "method": "get",
    "path": "/api/users/{id}",
    "folderId": 12345,
    "status": "designing"
  },
  {
    "name": "Update User",
    "method": "put",
    "path": "/api/users/{id}",
    "folderId": 12345,
    "status": "designing"
  }
]
EOF

# 4. VALIDATE: Check each endpoint against schema
for i in $(seq 0 2); do
  jq ".[$i]" endpoints.json > temp-endpoint.json
  apifox cli-schema validate endpoint-create --file temp-endpoint.json
done

# 5. CREATE: Loop to create endpoints
for i in $(seq 0 2); do
  jq ".[$i]" endpoints.json > temp-endpoint.json
  apifox endpoint create --project <projectId> --file temp-endpoint.json
done
```

---

## Read-Before-Write Pattern

**MANDATORY for all update operations:**

### Update Endpoint (Read-Before-Write)

```bash
# 1. READ: Get current endpoint state
apifox endpoint get <endpointId> --project <projectId> --output json > current.json

# 2. PLAN: Make changes to the JSON
# Example: Update description and add a new parameter
jq '.description = "Updated description" | .parameters.query += [{"id": "limit#0", "name": "limit", "required": false, "description": "Number of items per page", "type": "number"}]' current.json > updated.json

# 3. SHOW DIFF: Display what will change
echo "Changes to apply:"
diff current.json updated.json

# 4. CONFIRM: Get user approval
echo "Please confirm the above changes. Continue? (y/n)"

# 5. EXECUTE: Apply the update
apifox endpoint update <endpointId> --project <projectId> --file updated.json

# 6. VERIFY: Confirm the change
apifox endpoint get <endpointId> --project <projectId>
```

### Update Folder (Read-Before-Write)

```bash
# 1. READ: Get current folder state
apifox folder list --project <projectId> --type endpoint --output json | jq '.[] | select(.id == <folderId>)' > current-folder.json

# 2. PLAN: Make changes
jq '.name = "New Folder Name"' current-folder.json > updated-folder.json

# 3. SHOW DIFF
diff current-folder.json updated-folder.json

# 4. CONFIRM

# 5. EXECUTE
apifox folder update <folderId> --project <projectId> --type endpoint --name "New Folder Name"

# 6. VERIFY
apifox folder list --project <projectId> --type endpoint
```

---

## MCP Tools Workflow (18 Tools)

当使用 Apifox 新版 MCP（Streamable HTTP）时，遵循以下工作流。

> ⚠️ 不要使用旧版 stdio MCP（`npx @apifox/apifox-mcp-server`），旧版仅 5 个工具且不支持写入。

### MCP 完整工具列表

#### 📖 Read / Search（7 个）

| 工具 | 用途 | 关键参数 |
|---|---|---|
| `listAccessibleProjects` | 列出当前用户可访问的所有项目 | 无 |
| `getProjectSummary` | 获取项目完整结构元数据（分支、模块、文件夹、Schema 文件夹、测试分组） | `projectId` |
| `getStructureInfo` | 查询指定结构范围内的实体列表（返回 ID、名称、基础元信息） | `projectId`, `entityType`（endpoint/schema/markdown）, `folderId?`, `moduleId?` |
| `readEntityDetails` | 读取单个实体完整详情（endpoint→OAS 3.0，schema→JSON Schema，markdown→原文） | `projectId`, `entityType`, `entityId`, `with?`（testCase） |
| `searchProjectContent` | 按关键词搜索项目内容 | `projectId`, `query`, `entityType?` |
| `listTestCases` | 获取接口的测试用例列表 | `projectId`, `endpointId?` |
| `getTestCase` | 获取测试用例详情 | `projectId`, `id` |

#### ✏️ Write / Update（7 个）

| 工具 | 用途 | 关键参数 |
|---|---|---|
| `createHttpEndpoint` | 创建新 HTTP 接口 | `headers`（含 `X-Project-Id`）, `body` |
| `updateHttpEndpoint` | 修改 HTTP 接口（⚠️ 全量替换，不是合并） | `pathParams.http_api_id`, `headers`, `body` |
| `deleteHttpEndpoint` | 删除指定 HTTP 接口 | `pathParams.http_api_id`, `headers` |
| `createTestCase` | 创建接口的测试用例 | `pathParams.projectId`, `body`（含 `apiDetailId`） |
| `updateTestCase` | 修改接口测试用例 | `pathParams.projectId`, `pathParams.id`, `body` |
| `deleteTestCase` | 删除接口测试用例 | `pathParams.projectId`, `pathParams.id` |
| `importData` | 导入 OpenAPI/Swagger 格式数据 | `pathParams.projectId`, `body`（含 `importFormat`, `data`/`url`） |

#### 📤 Export（1 个）

| 工具 | 用途 | 关键参数 |
|---|---|---|
| `exportData` | 导出 OpenAPI 格式数据 | `pathParams.projectId`, `body`（含 `format`, `type`, `version`） |

#### ⚡ Beta（3 个）

| 工具 | 用途 | 关键参数 |
|---|---|---|
| `listOpenApiEndpoints` | 搜索/列出可用的 OpenAPI 端点工具（用于查找额外工具） | `keyword?`, `method?`, `tags?` |
| `getOpenApiDetails` | 获取指定 OpenAPI 端点的详细信息 | `id` |
| `executeOpenApi` | 执行指定的 OpenAPI 调用（Schema 更新等） | `id`, `pathParams`, `queryParams`, `headers`, `body` |

### MCP Read-Before-Write 工作流

**MANDATORY：每次 update 前必须 read**

```
1. getStructureInfo → 确认文件夹下有哪些实体及其真实 ID
2. readEntityDetails → 读取当前完整结构
3. 在完整结构基础上修改（不要凭假设编造 ID）
4. updateHttpEndpoint → 传入完整修改后的结构
5. readEntityDetails → 验证修改结果，确认无字段丢失
```

### MCP 工具的 9 个坑

**坑 1: executeOpenApi 的 pathParams 值类型敏感**
- 表现：传 `"289099426"` (string) → 静默失败；传 `289099426` (number) → 成功
- 解法：整数字段用数字，字符串字段用字符串

**坑 2: updateHttpEndpoint 的 requestBody / responses 是全量替换，非合并**
- 表现：只传 `{tickets:...}` → title、time 等全部字段被删光
- 解法：每次改 requestBody 必须把全部字段带上（先 readEntityDetails 读取，再整包传入）

**坑 3: updateHttpEndpoint 的 body 有长度上限**
- 表现：完整 requestBody JSON 一并发过去 → 报错
- 解法：先改 tickets 等核心字段，再分步补其余字段

**坑 4: createHttpEndpoint 同样有长度限制**
- 表现：带完整 description/parameters/responses 创建 → 报错
- 解法：先传最小参数建骨架，再分步用 updateHttpEndpoint 填充

**坑 5: 新建接口的 responses 不能用 $ref**
- 表现：新接口的 jsonSchema 里写 $ref → updateHttpEndpoint 报错
- 解法：新接口先用 `type: object`，后续在 Web 端手工加 $ref

**坑 6: readEntityDetails 对部分 endpoint 间歇不可用**
- 表现：某些 ID 反复报错，读不到数据
- 解法：用 `getStructureInfo(folderId=...)` 先拿到真实 entityId，再读

**坑 7: executeOpenApi 更新 Schema 时必须传 queryParams: {}**
- 表现：不传 → 静默失败
- 解法：Schema 更新调 executeOpenApi 时始终附带 `queryParams: {}`

**坑 8: requestBody 的 parameters 模式不能用于 JSON**
- 表现：用 `parameters` 数组定义 JSON 请求体 → Web UI 不渲染字段结构，只显示 key-value 平铺
- 解法：`application/json` 必须用 `jsonSchema` 定义。`parameters` 仅用于 `form-data` / `x-www-form-urlencoded`
```json
// ❌ 错误 — parameters 是给 form 用的
{ "type": "application/json", "parameters": [{ "name": "prompt", "value": "..." }] }

// ✅ 正确 — JSON 必须用 jsonSchema
{ "type": "application/json", "jsonSchema": { "type": "object", "properties": { "prompt": { "type": "string" } } } }
```

**坑 9: jsonSchema 不能传字符串，必须传 JSON 对象**
- 表现：`"jsonSchema": "{\"type\":\"object\",...}"` → Apifox 原样存储字符串，无法提取字段，响应示例显示 null
- 解法：始终传 JSON 对象，不要 `JSON.stringify`
```json
// ❌ 错误 — 字符串
"jsonSchema": "{\"type\":\"object\",\"properties\":{\"code\":{\"type\":\"integer\"}}}"

// ✅ 正确 — 对象
"jsonSchema": { "type": "object", "properties": { "code": { "type": "integer" } } }
```

### MCP vs CLI 选择

| 场景 | 推荐 |
|---|---|
| 单个接口创建/更新 | CLI 或 MCP 均可 |
| 批量操作（>5个） | CLI（脚本化） |
| 需要精确控制请求体 | MCP（readEntityDetails 读取后修改） |
| Schema 更新 | MCP（executeOpenApi） |
| 快速查看/列表 | CLI（`apifox endpoint list`） |
| 测试用例管理 | MCP（createTestCase/updateTestCase/deleteTestCase） |
| 数据导入导出 | MCP（importData/exportData）或 CLI（`apifox import`/`apifox export`） |

---

## Automated Testing Workflow

### Create Test Case (with endpoint discovery)

```bash
# 1. EXPLORE: List endpoints to find the endpointId
apifox endpoint list --project <projectId> --output json
# Note the endpointId for the endpoint you want to test (e.g., 67890)

# 2. EXPLORE: Get endpoint details to find responseId
apifox endpoint get 67890 --project <projectId> --output json
# Note the responseId from the responses array (e.g., 11111)

# 3. VIEW SCHEMA: Check test case creation schema
apifox cli-schema get test-case-create

# 4. CREATE JSON: Prepare test case with endpointId and responseId
cat > test-case.json << 'EOF'
{
  "name": "Test Get User List",
  "endpointId": 67890,
  "responseId": 11111,
  "steps": [
    {
      "type": "httpApi",
      "name": "Send Request",
      "httpApiId": 67890,
      "httpApiCaseId": 22222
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

# 5. VALIDATE
apifox cli-schema validate test-case-create --file test-case.json

# 6. CREATE
apifox test-case create --project <projectId> --file test-case.json
```

### Create Scenario Case (with multiple endpoints)

```bash
# 1. EXPLORE: List all endpoints to find IDs
apifox endpoint list --project <projectId> --output json
# Note: createEndpointId, getEndpointId, updateEndpointId

# 2. EXPLORE: List test cases to find caseIds
apifox test-case list --project <projectId> --output json

# 3. CREATE SCENARIO
cat > scenario.json << 'EOF'
{
  "name": "User Management Complete Flow",
  "description": "Test user create, query, update, delete complete flow",
  "steps": [
    {
      "type": "httpApi",
      "name": "Create User",
      "httpApiId": <createEndpointId>,
      "httpApiCaseId": <createCaseId>
    },
    {
      "type": "httpApi",
      "name": "Query User",
      "httpApiId": <getEndpointId>,
      "httpApiCaseId": <getCaseId>
    },
    {
      "type": "httpApi",
      "name": "Update User",
      "httpApiId": <updateEndpointId>,
      "httpApiCaseId": <updateCaseId>
    }
  ]
}
EOF

# 4. VALIDATE AND CREATE
apifox cli-schema validate test-scenario-create --file scenario.json
apifox test-scenario create --project <projectId> --file scenario.json
```

### Run Tests

```bash
# 1. EXPLORE: List available environments
apifox environment list --project <projectId>
# Note the environmentId (e.g., 358171)

# 2. EXPLORE: List test scenarios
apifox test-scenario list --project <projectId>
# Note the scenarioId (e.g., 637132)

# 3. RUN: Run scenario case
apifox test-scenario run <scenarioId> --project <projectId> --environment <envId>

# 4. RUN WITH REPORT: Use apifox run for detailed reports
apifox run -t <scenarioId> -e <envId> -r cli,html --upload-report
```

---

## Environment Configuration Workflow

### Create Environment

```bash
# 1. EXPLORE: List existing environments
apifox environment list --project <projectId>
# Check if "Development" already exists

# 2. CREATE: Create development environment
apifox environment create "Development" --project <projectId> --base-url http://localhost:3000

# 3. CREATE: Create testing environment
apifox environment create "Testing" --project <projectId> --base-url https://test-api.example.com

# 4. CREATE: Create production environment
apifox environment create "Production" --project <projectId> --base-url https://api.example.com
```

### Configure Environment Variables

```bash
# 1. EXPLORE: List existing variables
apifox variables list --project <projectId> --scope global

# 2. SET: Set global variable
apifox variables set --project <projectId> --scope global --key API_KEY --value "your-api-key"

# 3. SET: Set environment variable
apifox variables set --project <projectId> --scope environment --key BASE_URL --value "http://localhost:3000"

# 4. IMPORT: Import variables from file
apifox variables import --project <projectId> --scope global --file variables.json

# 5. EXPORT: Export variables to file
apifox variables export --project <projectId> --scope global --output exported-variables.json
```

---

## Data Import/Export Workflow

### Import OpenAPI/Swagger

```bash
# 1. EXPLORE: List existing endpoints to understand current state
apifox endpoint list --project <projectId>
# Note: Import will merge or overwrite based on settings

# 2. IMPORT: Import OpenAPI file
apifox import --project <projectId> --format openapi --file ./swagger.json

# 3. VERIFY: List endpoints to confirm import
apifox endpoint list --project <projectId>
```

### Export Project Data

```bash
# 1. EXPORT: Export as OpenAPI
apifox export --project <projectId> --format openapi --output ./openapi.json

# 2. EXPORT: Export as Markdown
apifox export --project <projectId> --format markdown --output ./api-docs.md

# 3. EXPORT: Export as HTML
apifox export --project <projectId> --format html --output ./api-docs.html

# 4. EXPORT: Export as Postman
apifox export --project <projectId> --format postman --output ./postman.json
```

---

## Branch Collaboration Workflow

### Create Feature Branch

```bash
# 1. EXPLORE: List existing branches
apifox branch list --project <projectId> --type all
# Check if branch already exists

# 2. CREATE: Create iteration branch
apifox branch create --project <projectId> --type sprint --name "feature/user-management" --from main

# 3. SWITCH: Switch to new branch (in Apifox client)

# 4. CREATE ENDPOINT: Create interface in branch
apifox endpoint create --project <projectId> --branch "feature/user-management" --file endpoint.json
```

### Merge Branch

```bash
# 1. PREVIEW: Preview merge diff
apifox merge-request preview --project <projectId> --from "feature/user-management" --to main

# 2. MERGE: Direct merge (unprotected branches)
apifox branch merge --project <projectId> --from "feature/user-management" --to main

# 3. CREATE MR: Create merge request (protected branches)
apifox merge-request create --project <projectId> --to main --from "feature/user-management" --reviewer-ids 123456 --endpoint-ids 1,2,3
```

### AI Branch Workflow

```bash
# 1. CREATE: Create AI branch
apifox branch create --project <projectId> --type ai --name "ai/20260628-from-main-new-api" --from main

# 2. EXPLORE: List existing endpoints in branch
apifox endpoint list --project <projectId> --branch "ai/20260628-from-main-new-api"

# 3. MODIFY: Make changes in AI branch
# (use --branch parameter to specify branch)

# 4. ARCHIVE: Archive AI branch when done
apifox branch archive "ai/20260628-from-main-new-api" --project <projectId> --type ai
```

---

## Batch Operations Workflow

### Batch Update Interface Status

```bash
# 1. EXPLORE: List all endpoints with "designing" status
apifox endpoint list --project <projectId> --output json | jq '.data[] | select(.status == "designing")'

# 2. UPDATE: Update all designing status interfaces to testing
apifox endpoint list --project <projectId> --output json | \
  jq -r '.data[] | select(.status == "designing") | .id' | while read id; do
    echo "Updating endpoint $id..."
    apifox endpoint update $id --project <projectId> --status testing
  done
```

### Batch Delete Interfaces

```bash
# 1. EXPLORE: List all endpoints with "deprecated" status
apifox endpoint list --project <projectId> --output json | jq '.data[] | select(.status == "deprecated")'

# 2. DELETE: Delete all deprecated status interfaces
apifox endpoint list --project <projectId> --output json | \
  jq -r '.data[] | select(.status == "deprecated") | .id' | while read id; do
    echo "Deleting endpoint $id..."
    apifox endpoint delete $id --project <projectId>
  done
```

### Batch Create Folders

```bash
# 1. EXPLORE: List existing folders
apifox folder list --project <projectId> --type endpoint
# Check which folders already exist

# 2. CREATE: Create multiple folders
for folder_name in "User Management" "Order Management" "Product Management" "Payment Management"; do
  echo "Creating folder: $folder_name"
  apifox folder create --project <projectId> --type endpoint --name "$folder_name"
done
```

### Export All Interface Documentation

```bash
# 1. EXPORT: Export as Markdown with timestamp
apifox export --project <projectId> --format markdown --output "./docs/api-$(date +%Y%m%d).md"

# 2. EXPORT: Export as OpenAPI with timestamp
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

### Find Endpoint by Path

```bash
# Search for endpoint by path
apifox endpoint list --project <projectId> --output json | jq '.[] | select(.path == "/api/users")'

# Search for endpoint by method and path
apifox endpoint list --project <projectId> --output json | jq '.[] | select(.method == "get" and .path == "/api/users")'
```

### Find Folder by Name

```bash
# Search for folder by name
apifox folder list --project <projectId> --type endpoint --output json | jq '.[] | select(.name == "User Management")'
```

---

## Common Pitfalls and How to Avoid Them

### 1. Request Body Shows Empty in Web UI

**Problem:** After creating/updating an endpoint, the request body appears empty in Apifox Web UI.

**Cause:** Using `"type": "json"` or omitting `type` in the requestBody field.

**Solution:** 
- For JSON bodies, use `"type": "application/json"` (完整 MIME 类型)
- Use the complete structure: `type`, `parameters`, `jsonSchema`, `required`, `description`, `mediaType`, `examples`, `oasExtensions`

**Correct requestBody structure:**
```json
"requestBody": {
  "type": "application/json",
  "parameters": [],
  "jsonSchema": {
    "type": "object",
    "properties": { ... }
  },
  "required": true,
  "description": "Request body description",
  "mediaType": "",
  "examples": [],
  "oasExtensions": ""
}
```

### 2. Parameters Not Showing in Web UI

**Problem:** Path or query parameters don't appear in the Apifox Web UI.

**Cause:** Missing required fields in parameter objects.

**Solution:**
- All parameters must have the `id` field (format: `name#index`)
- All parameters must have `name`, `required`, `description`, and `type` fields
- Query parameters should include `example` values

**Correct parameter structure:**
```json
{
  "id": "page#0",
  "name": "page",
  "required": false,
  "description": "Page number",
  "type": "integer",
  "example": "1"
}
```

### 3. Data Model Reference Not Working

**Problem:** `$ref` to data models doesn't work in endpoints.

**Cause:** Using schema name instead of numeric schemaId.

**Solution:**
- Use correct format: `"$ref": "#/models/{schemaId}"`
- Verify schemaId exists: `apifox schema list --project <projectId>`
- Ensure the schemaId is numeric (not the schema name)

### 4. Version Prefix Added to Paths

**Problem:** Paths accidentally include `/v1/`, `/v2/` etc.

**Solution:**
- **DO NOT** add version prefixes unless explicitly requested
- Use paths like `/api/users` not `/api/v1/users`

### 5. Endpoint Created in Wrong Folder

**Problem:** Endpoint appears in root instead of the correct folder.

**Solution:**
- Always list folders first: `apifox folder list --project <projectId> --type endpoint`
- Use `folderId` in JSON file
- Default folderId is 0 (root) if not specified

### 6. Export Command Not Working

**Problem:** Export command fails or doesn't save to file.

**Solution:**
- The export command supports `--output` flag
- Use: `apifox export --project <projectId> --format openapi --output ./output.json`
- Supported formats: `openapi`, `markdown`, `html`, `postman`, `apifox`

### 7. Response Examples Crash Web UI

**Problem:** Web UI shows `e.replace is not a function` error.

**Cause:** `responseExamples[].data` is a JSON object instead of a JSON string.

**Solution:**
- `data` must be a **string**, not an object
- Use escaped JSON: `"{\"success\": true, ...}"`
- `responseId` must match an actual response ID from the `responses` array
- **Warning:** Each `updateHttpEndpoint` call regenerates all response IDs. You must:
  1. Update responses first
  2. Re-read the endpoint to get new response IDs
  3. Then update responseExamples with the new IDs

**Correct responseExamples format:**
```json
"responseExamples": [
  {
    "name": "Success",
    "responseId": 129972710,
    "data": "{\n  \"success\": true,\n  \"code\": \"COMMON_000\"\n}"
  }
]
```

---

## Best Practices Summary

1. **Always explore first** - List project structure before making changes
2. **Use complete structures** - Include all required fields in requestBody and parameters
3. **Use `"type": "application/json"`** - For JSON request bodies (NOT the short `"json"` form, which causes empty request bodies in Web UI)
4. **Include examples** - Add example values for all fields
5. **Use proper IDs** - Follow `name#index` format for parameter IDs
6. **Reference by ID** - Use numeric schemaId for data model references
7. **No version prefixes** - Don't add `/v1/` etc. unless explicitly requested
8. **Verify in Web UI** - Always check that endpoints display correctly
9. **Get confirmation** - Inform user before making changes
10. **Validate before creating** - Use `cli-schema validate` for complex JSON

---

## Common Web UI Error Lookup

| Web UI 错误 | 根因 | 修复 |
|---|---|---|
| `e.replace is not a function` | `responseExamples.data` 是对象不是字符串 | 把 `data` 值改成 JSON 字符串 |
| 请求体不显示 | `requestBody.type` 缺失或值为 `"json"` | 改为 `"application/json"` |
| 响应示例不显示 | `responseId` 与 `responses` 中 ID 不匹配 | 先读接口获取最新 ID，再更新 |
| 参数不显示 | 缺少 `id` 字段或格式不对 | 所有参数必须有 `"id": "name#index"` |