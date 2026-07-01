# Apifox CLI Best Practices and Lessons Learned

This document captures key lessons learned from real-world usage of the Apifox CLI, focusing on common pitfalls and how to avoid them.

## Table of Contents

- [Request Body Configuration](#request-body-configuration)
- [Parameter Configuration](#parameter-configuration)
- [Data Model References](#data-model-references)
- [Project Organization](#project-organization)
- [Common Mistakes](#common-mistakes)
- [Verification Checklist](#verification-checklist)

---

## Request Body Configuration

### The Golden Rule: Use "type": "application/json" (not "json")

**WRONG:**
```json
"requestBody": {
  "type": "json",  // ❌ 缺少 application/ 前缀
  "jsonSchema": { ... }
}
```

This will cause the request body to appear empty in the Apifox Web UI.

**CORRECT:**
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

### Valid Type Values

The `type` field in requestBody accepts only these values:
- `"application/json"` - JSON request body ← 最常用
- `"none"` - No request body
- `"application/x-www-form-urlencoded"` - Form data
- `"graphql"` - GraphQL queries
- `"application/x-msgpack"` - MessagePack format

### Complete Request Body Template

Use this template for all POST/PUT/PATCH endpoints with JSON bodies:

```json
"requestBody": {
  "type": "application/json",
  "parameters": [],
  "jsonSchema": {
    "type": "object",
    "properties": {
      "fieldName": {
        "type": "string",
        "description": "Field description",
        "example": "example value"
      }
    },
    "required": ["fieldName"]
  },
  "required": true,
  "description": "Overall request body description",
  "mediaType": "",
  "examples": [],
  "oasExtensions": ""
}
```

---

## Parameter Configuration

### Required Fields for All Parameters

Every parameter (path, query, header) must include:

```json
{
  "id": "paramName#0",
  "name": "paramName",
  "required": true,
  "description": "Parameter description",
  "type": "string"
}
```

### ID Field Format

The `id` field must follow the format: `name#index`

- `name` - The parameter name
- `index` - A numeric index (usually 0 for single parameters)

**Examples:**
- `"id": "userId#0"` - Single user ID parameter
- `"id": "page#0"` - First query parameter
- `"id": "pageSize#1"` - Second query parameter

### Query Parameters Should Include Examples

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

---

## Data Model References

### Correct Reference Format

To reference a data model in responses or nested objects:

```json
"data": {
  "$ref": "#/models/{schemaId}"
}
```

Where `{schemaId}` is the **numeric ID** from `apifox schema list`.

### Finding Schema IDs

```bash
apifox schema list --project <projectId>
```

Output example:
```json
{
  "id": 289099426,
  "name": "Activity",
  "displayName": "活动"
}
```

Use the numeric `id` (289099426), not the name ("Activity").

### Reference in Arrays

```json
"items": {
  "type": "array",
  "items": {
    "$ref": "#/models/289099426"
  }
}
```

---

## Response Examples Format

`responseExamples` 用于在文档预览中生成响应示例。格式要求严格：

**每条示例的 `data` 必须是 JSON 字符串（不是对象！）**

```json
"responseExamples": [
  {
    "name": "成功示例",
    "responseId": 129972710,
    "data": "{\n  \"success\": true,\n  \"code\": \"COMMON_000\"\n}"
  }
]
```

**关键规则：**
- `data` 必须是 **字符串**，不是 JSON 对象。否则 Web UI 报 `e.replace is not a function`
- `responseId` 必须匹配 `responses` 数组中的实际响应 ID（数字）
- **警告！** `updateHttpEndpoint` 每次调用会重新生成所有 response ID。因此：
  1. 先更新 responses
  2. 再读取接口获取新的 response ID
  3. 最后再更新 responseExamples（用新的 ID）

---

## Project Organization

### Discover Module IDs

Before creating endpoints, discover available modules:

```bash
apifox endpoint list --project <projectId>
```

Each endpoint in the output includes `moduleId`. Use this when creating new endpoints.

### Folder Structure

```bash
# List endpoint folders
apifox folder list --project <projectId> --type endpoint

# List schema folders
apifox folder list --project <projectId> --type schema
```

### Three IDs for Endpoint Placement

1. **projectId** - From `apifox project list`
2. **moduleId** - From `apifox endpoint list` output
3. **folderId** - From `apifox folder list --type endpoint`

---

## Common Mistakes

### 1. Adding Version Prefixes

**WRONG:**
```json
"path": "/api/v1/users"
```

**CORRECT:**
```json
"path": "/api/users"
```

Only add version prefixes if explicitly requested by the user.

### 2. Incomplete Request Body

**WRONG:**
```json
"requestBody": {
  "jsonSchema": { ... }
}
```

**CORRECT:**
```json
"requestBody": {
  "type": "application/json",
  "parameters": [],
  "jsonSchema": { ... },
  "required": true,
  "description": "...",
  "mediaType": "",
  "examples": [],
  "oasExtensions": ""
}
```

### 3. Missing Parameter ID

**WRONG:**
```json
{
  "name": "page",
  "required": false,
  "type": "integer"
}
```

**CORRECT:**
```json
{
  "id": "page#0",
  "name": "page",
  "required": false,
  "type": "integer"
}
```

### 4. Using Export with --output Flag

The export command DOES support --output flag. Use it correctly:

**WRONG:**
```bash
apifox export --project <projectId> --format openapi > ./output.json
```

**CORRECT:**
```bash
apifox export --project <projectId> --format openapi --output ./output.json
```

The --output flag is the preferred way to export files.

### 5. Referencing Schema by Name

**WRONG:**
```json
"data": {
  "$ref": "#/models/Activity"
}
```

**CORRECT:**
```json
"data": {
  "$ref": "#/models/289099426"
}
```

Use numeric schemaId, not the schema name.

### 6. Response Examples Data Format

**WRONG:**
```json
"responseExamples": [
  {
    "name": "Success",
    "responseId": 129972710,
    "data": {
      "success": true,
      "code": "COMMON_000"
    }
  }
]
```

**CORRECT:**
```json
"responseExamples": [
  {
    "name": "Success",
    "responseId": 129972710,
    "data": "{\n  \"success\": true,\n  \"code\": \"COMMON_000\"\n}"
  }
]
```

`data` 必须是 JSON 字符串，不是对象。否则 Web UI 报 `e.replace is not a function`。

---

## MCP Tools Reference & Pitfalls (18 Tools)

当使用 Apifox 新版 MCP（Streamable HTTP）时，注意以下内容。

> ⚠️ 不要使用旧版 stdio MCP（`npx @apifox/apifox-mcp-server`），旧版仅 5 个工具且不支持写入。

### 完整工具列表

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

### MCP 工具的 9 个坑

| # | 坑 | 表现 | 解法 |
|---|---|---|---|
| 1 | executeOpenApi 的 pathParams 值类型敏感 | 传 `"289099426"` (string) → 静默失败；传 `289099426` (number) → 成功 | 整数字段用数字，字符串字段用字符串 |
| 2 | updateHttpEndpoint 的 requestBody / responses 是全量替换，非合并 | 只传 `{tickets:...}` → title、time 等全部字段被删光 | 每次改 requestBody 必须把全部字段带上（先 readEntityDetails 读取，再整包传入） |
| 3 | updateHttpEndpoint 的 body 有长度上限 | 完整 requestBody JSON 一并发过去 → 报错 | 先改 tickets 等核心字段，再分步补其余字段 |
| 4 | createHttpEndpoint 同样有长度限制 | 带完整 description/parameters/responses 创建 → 报错 | 先传最小参数建骨架，再分步用 updateHttpEndpoint 填充 |
| 5 | 新建接口的 responses 不能用 $ref | 新接口的 jsonSchema 里写 $ref → updateHttpEndpoint 报错 | 新接口先用 `type: object`，后续在 Web 端手工加 $ref |
| 6 | readEntityDetails 对部分 endpoint 间歇不可用 | 某些 ID 反复报错，读不到数据 | 用 `getStructureInfo(folderId=...)` 先拿到真实 entityId，再读 |
| 7 | executeOpenApi 更新 Schema 时必须传 queryParams: {} | 不传 → 静默失败 | Schema 更新调 executeOpenApi 时始终附带 `queryParams: {}` |
| 8 | requestBody 的 parameters 模式不能用于 JSON | 用 `parameters` 数组定义 JSON 请求体 → Web UI 不渲染字段结构，只显示 key-value 平铺 | `application/json` 必须用 `jsonSchema` 定义，`parameters` 仅用于 `form-data` / `x-www-form-urlencoded` |
| 9 | jsonSchema 不能传字符串，必须传 JSON 对象 | `"jsonSchema": "{\"type\":\"object\",...}"` → Apifox 原样存储字符串，无法提取字段，响应示例显示 null | 始终传 JSON 对象，不要 `JSON.stringify` |

### MCP 核心工作流

```
1. getProjectSummary → 获取项目结构（模块ID、文件夹ID等）
2. getStructureInfo → 确认文件夹下有哪些实体及其真实 ID
3. readEntityDetails → 读取当前完整结构
4. 在完整结构基础上修改（不要凭假设编造 ID）
5. updateHttpEndpoint → 传入完整修改后的结构
6. readEntityDetails → 验证修改结果，确认无字段丢失
```

### 关键 MCP 工具

| 工具 | 用途 |
|---|---|
| `getProjectSummary` | 获取项目完整结构元数据（所有 ID） |
| `getStructureInfo` | 列出文件夹下的实体（获取真实 ID） |
| `readEntityDetails` | 读取单个实体完整详情 |
| `createHttpEndpoint` | 创建新接口 |
| `updateHttpEndpoint` | 更新接口（⚠️ 全量替换） |
| `deleteHttpEndpoint` | 删除接口 |
| `createTestCase` | 创建测试用例 |
| `updateTestCase` | 更新测试用例 |
| `deleteTestCase` | 删除测试用例 |
| `importData` | 导入 OpenAPI 数据 |
| `exportData` | 导出 OpenAPI 数据 |
| `listOpenApiEndpoints` | 搜索可用的 OpenAPI 工具 |
| `getOpenApiDetails` | 获取 OpenAPI 工具详情 |
| `executeOpenApi` | 执行原生 OpenAPI 调用（Schema 更新等） |

---

## Verification Checklist

After creating or updating endpoints, verify:

### 1. Request Body
- [ ] Request body is not empty in Web UI
- [ ] All fields are visible with descriptions
- [ ] Example values are displayed
- [ ] Required fields are marked

### 2. Parameters
- [ ] Path parameters are visible
- [ ] Query parameters are visible
- [ ] All parameters have descriptions
- [ ] Query parameters have examples

### 3. Responses
- [ ] Response structure is complete
- [ ] Data model references work correctly
- [ ] All response codes are defined
- [ ] Examples are provided

### 4. General
- [ ] Endpoint is in correct folder
- [ ] Tags are applied
- [ ] Description is clear and complete
- [ ] No version prefixes in paths (unless requested)

---

## Best Practices Summary

1. **Always explore first** - List project structure before making changes
2. **Use complete structures** - Include all required fields in requestBody and parameters
3. **Use `"type": "application/json"`** - For JSON request bodies (not `"json"`, not omitted)
4. **Include examples** - Add example values for all fields
5. **Use proper IDs** - Follow `name#index` format for parameter IDs (all params, including path)
6. **Reference by ID** - Use numeric schemaId for data model references
7. **No version prefixes** - Don't add `/v1/` etc. unless explicitly requested
8. **Verify in Web UI** - Always check that endpoints display correctly
9. **Get confirmation** - Inform user before making changes
10. **Validate before creating** - Use `cli-schema validate` for complex JSON
11. **MCP: Read Before Write** - ALWAYS call `readEntityDetails` before `updateHttpEndpoint` — requestBody is full replacement, not merge
12. **MCP: Verify After Write** - After EVERY `updateHttpEndpoint`, call `readEntityDetails` to confirm no fields were lost
13. **MCP: Use getStructureInfo First** - Don't assume endpoint IDs — use `getStructureInfo` to get real entity IDs from folders
14. **MCP: Type Sensitivity** - In `executeOpenApi`, pathParams must use correct types (number for IDs, string for names)

---

## Common Web UI Error Lookup

| Web UI 错误 | 根因 | 修复 |
|---|---|---|
| `e.replace is not a function` | `responseExamples.data` 是对象不是字符串 | 把 `data` 值改成 JSON 字符串 |
| 请求体不显示 | `requestBody.type` 缺失或值为 `"json"` | 改为 `"application/json"` |
| 请求体字段平铺无结构 | `requestBody` 用了 `parameters` 而非 `jsonSchema` | JSON 必须用 `jsonSchema`，`parameters` 仅用于 form |
| 响应示例显示 null | `jsonSchema` 传了字符串而非对象 | `jsonSchema` 必须是 JSON 对象，不要 `JSON.stringify` |
| 响应示例不显示 | `responseId` 与 `responses` 中 ID 不匹配 | 先读接口获取最新 ID，再更新 |
| 参数不显示 | 缺少 `id` 字段或格式不对 | 所有参数必须有 `"id": "name#index"` |

---

## Quick Reference

### Request Body Template (JSON)
```json
"requestBody": {
  "type": "application/json",
  "parameters": [],
  "jsonSchema": { "type": "object", "properties": { ... } },
  "required": true,
  "description": "...",
  "mediaType": "",
  "examples": [],
  "oasExtensions": ""
}
```

### Parameter Template
```json
{
  "id": "name#0",
  "name": "name",
  "required": true,
  "description": "...",
  "type": "string",
  "example": "..."
}
```

### Data Model Reference
```json
"$ref": "#/models/{schemaId}"
```

### Export Command
```bash
apifox export --project <projectId> --format openapi --output ./output.json
```
