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

---

## Common Web UI Error Lookup

| Web UI 错误 | 根因 | 修复 |
|---|---|---|
| `e.replace is not a function` | `responseExamples.data` 是对象不是字符串 | 把 `data` 值改成 JSON 字符串 |
| 请求体不显示 | `requestBody.type` 缺失或值为 `"json"` | 改为 `"application/json"` |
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
