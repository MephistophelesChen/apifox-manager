---
name: apifox-manager
description: "Apifox API 文档管理与自动化测试技能。用于管理 Apifox 项目中的接口文档、数据模型、测试用例、环境配置等。支持通过 CLI 创建、更新、删除接口，管理测试用例和场景，配置环境变量，导入导出数据，管理分支和合并请求等。当用户提到 Apifox、API 文档、接口测试、接口自动化测试、Mock 服务、API 协作平台时触发此技能。"
---

# Apifox Manager

Apifox API 文档管理与自动化测试技能。通过 Apifox CLI 对项目进行全面管理，包括接口设计、自动化测试、环境配置、数据导入导出、分支协作等。

## 关键：常见陷阱与解决方案

**创建任何接口之前，请务必先阅读本节！**

### 1. Request Body 的 type 字段

**对于 JSON 请求体，使用 `"type": "application/json"`**（完整 MIME 类型，不是 `"json"` 短写）。

| 值 | 含义 |
|---|---|
| `"application/json"` | JSON 请求体 ← 最常用 |
| `"none"` | 无请求体（GET/DELETE 等） |
| `"application/x-www-form-urlencoded"` | 表单 |
| `"graphql"` | GraphQL |
| `"application/x-msgpack"` | MessagePack |

**错误做法 —— 会导致 Web UI 不渲染请求体：**
```json
"requestBody": {
  "type": "json",  // ❌ 缺少 application/ 前缀
  "jsonSchema": { ... }
}
```

**正确做法：**
```json
"requestBody": {
  "type": "application/json",
  "parameters": [],
  "jsonSchema": { ... },
  "required": true,
  "description": "请求体描述",
  "mediaType": "",
  "examples": [],
  "oasExtensions": ""
}
```

### 2. 完整的 Request Body 结构

**始终使用此完整结构：**
```json
"requestBody": {
  "parameters": [],
  "jsonSchema": {
    "type": "object",
    "properties": {
      "fieldName": {
        "type": "string",
        "description": "字段描述",
        "example": "示例值"
      }
    },
    "required": ["fieldName"]
  },
  "required": true,
  "description": "请求体描述",
  "mediaType": "",
  "examples": [],
  "oasExtensions": ""
}
```

### 3. 参数结构

**路径参数和查询参数必须包含：**
```json
{
  "id": "paramName#0",  // 格式：name#index（如 "userId#0"、"page#1"）
  "name": "paramName",
  "required": true,
  "description": "参数描述",
  "type": "string"  // 有效值："string"、"number"、"integer"、"boolean"、"array"、"object"
}
```

**查询参数还应包含 `example`：**
```json
{
  "id": "page#0",
  "name": "page",
  "required": false,
  "description": "页码",
  "type": "integer",
  "example": "1"
}
```

### 4. 数据模型引用

**使用此格式引用数据模型：**
```json
"data": {
  "$ref": "#/models/{schemaId}"
}
```

其中 `{schemaId}` 是来自 `apifox schema list` 的数字 ID。

### 5. 禁止版本前缀

**除非明确要求，否则不要在路径中添加版本前缀：**
- ❌ `/api/v1/users`
- ✅ `/api/users`

### 6. 发现模块 ID

**查找模块 ID：**
```bash
apifox endpoint list --project <projectId>
```

输出中的每个接口都包含 `moduleId`。创建新接口时使用此值。

### 7. 完整接口示例

**以下是一个完整、可用的接口示例：**
```json
{
  "name": "创建活动",
  "method": "post",
  "path": "/api/activities",
  "status": "designing",
  "description": "创建新的线下活动",
  "tags": ["活动管理"],
  "folderId": 12345,
  "requestBody": {
    "parameters": [],
    "jsonSchema": {
      "type": "object",
      "properties": {
        "title": {
          "type": "string",
          "maxLength": 120,
          "description": "活动标题",
          "example": "周末羽毛球友谊赛"
        },
        "startTime": {
          "type": "string",
          "format": "date-time",
          "description": "开始时间",
          "example": "2026-07-05T14:00:00Z"
        },
        "capacity": {
          "type": "integer",
          "minimum": 1,
          "description": "人数上限",
          "example": 20
        }
      },
      "required": ["title", "startTime", "capacity"]
    },
    "required": true,
    "description": "活动信息",
    "mediaType": "",
    "examples": [],
    "oasExtensions": ""
  },
  "parameters": {
    "path": [
      {
        "id": "activityId#0",
        "name": "activityId",
        "required": true,
        "description": "活动 ID",
        "type": "string"
      }
    ],
    "query": [
      {
        "id": "page#0",
        "name": "page",
        "required": false,
        "description": "页码",
        "type": "integer",
        "example": "1"
      }
    ]
  },
  "responses": [
    {
      "name": "创建成功",
      "code": 201,
      "contentType": "json",
      "jsonSchema": {
        "type": "object",
        "properties": {
          "success": { "type": "boolean", "example": true },
          "code": { "type": "string", "example": "COMMON_000" },
          "message": { "type": "string", "example": "OK" },
          "data": { "$ref": "#/models/289099426" },
          "timestamp": { "type": "string", "format": "date-time" },
          "requestId": { "type": "string", "format": "uuid" }
        }
      }
    }
  ]
}
```

## 项目结构（理解拓扑）

在进行任何修改之前，先了解 Apifox 项目的组织方式：

```
Team（团队）
└── Project（项目，通过 projectId 标识）
    ├── Module 1（模块，如"用户服务"）← 每个模块 = 独立的 OpenAPI 规范
    │   ├── 接口目录树（--type endpoint，独立目录树）
    │   │   ├── 目录："用户管理"（ID: 1001）
    │   │   │   ├── 接口：GET /api/users（moduleId: 501, folderId: 1001）
    │   │   │   ├── 接口：POST /api/users
    │   │   │   └── 接口：GET /api/users/{id}
    │   │   ├── 目录："认证"（ID: 1002）
    │   │   │   ├── 接口：POST /auth/login
    │   │   │   └── 接口：POST /auth/logout
    │   ├── 数据模型目录树（--type schema，独立目录树）
    │   ├── 场景用例目录树（--type test-scenario）
    │   └── 环境（开发、测试、生产）
    ├── Module 2（模块，如"订单服务"）
    │   └── （结构同上）
    └── 分支（main, sprint/xxx, ai/xxx）
```

**关键概念：**
- **模块（Module）**：按服务/微服务对端点进行分组。每个模块有自己的环境基础 URL，对应独立的 OpenAPI 规范文件。
- **目录（Folder）**：在模块内对端点进行逻辑分组（如"用户管理"、"订单管理"）。每种资源类型有**独立的**目录树。
- **端点（Endpoint）**：属于一个模块（`moduleId`）和一个目录（`folderId`）。创建时必须指定两者。
- **标签（Tag）**：提供跨目录的分类。
- **环境（Environment）**：在分支和项目级别共享。

**放置端点需要三个 ID：**
- `projectId` — 来自 `apifox project list`
- `moduleId` — 来自 `apifox endpoint list` 输出（每个端点包含 `moduleId`）
- `folderId` — 来自 `apifox folder list --project <id> --type endpoint`

**在创建或移动资源之前，务必先探索此结构。**

## 工作流程

### 1. 环境检查与准备

在执行任何操作前，先检查环境是否就绪：

```bash
# 检查 Node.js 版本
node -v

# 检查 Apifox CLI 是否安装
apifox -v

# 检查是否已登录
apifox whoami
```

如果未登录，需要用户提供：
- **API 访问令牌**：在 Apifox Web 端 → 头像 → 账号设置 → API 访问令牌 → 新建
- **项目 ID**：在项目设置 → 基本设置 → 基本信息 → 项目 ID

登录命令：
```bash
apifox login --with-token <你的令牌>
```

### 2. 探索项目结构（强制 - 先读后写）

**硬性规则：在创建任何资源之前，必须先探索项目结构。**

```bash
# 1. 列出目录以了解模块结构
apifox folder list --project <projectId> --type endpoint
apifox folder list --project <projectId> --type schema
apifox folder list --project <projectId> --type test-scenario

# 2. 列出现有端点以避免重复（输出包含 moduleId 和 folderId）
apifox endpoint list --project <projectId> --output json

# 3. 列出现有环境
apifox environment list --project <projectId>

# 4. 列出数据模型
apifox schema list --project <projectId>

# 5. 列出测试用例和场景
apifox test-case list --project <projectId>
apifox test-scenario list --project <projectId>
```

**硬性规则：**
- **未列出项目结构前，不得创建任何资源**
- **创建端点前，检查 PATH/METHOD 组合是否已存在**
- **创建目录前，检查同名目录是否已存在**
- **更新前，获取当前资源状态**
- **不得在路径中随意添加版本前缀（如 /v1/、/v2/），除非用户明确指定**
- **切勿在 requestBody 中使用 `"type": "json"` 短写形式 —— 应使用 `"type": "application/json"`，参见上方"常见陷阱与解决方案"章节**

### 3. 操作前确认

**重要原则**：在执行任何可能修改项目的操作前，必须明确告知用户将要做什么，得到明确答复后再行动。

示例确认话术：
```
我将要执行以下操作：
- 操作类型：创建接口
- 目标项目：项目 ID <your-project-id>
- 目标目录：用户管理（ID: 12345）
- 操作详情：创建一个 GET /api/users 接口，用于获取用户列表

请确认是否继续？
```

### 4. 执行操作

根据用户需求选择合适的命令组合。常见操作流程见 `references/workflows.md`。

### 5. 验证结果

操作完成后，验证结果是否符合预期：
```bash
# 查看刚创建的资源
apifox endpoint get <endpointId> --project <projectId>

# 或列出所有资源
apifox endpoint list --project <projectId>
```

## 核心能力

### 接口管理

```bash
# 列出所有接口
apifox endpoint list --project <projectId>

# 创建接口（需要 JSON 文件）
apifox endpoint create --project <projectId> --file ./endpoint.json

# 在指定目录创建接口
apifox endpoint create --project <projectId> --folder-id <folderId> --file ./endpoint.json

# 更新接口
apifox endpoint update <endpointId> --project <projectId> --file ./endpoint-update.json

# 删除接口
apifox endpoint delete <endpointId> --project <projectId>
```

**接口创建 JSON 格式示例（包含 folderId）：**
```json
{
  "name": "获取用户列表",
  "method": "get",
  "path": "/api/users",
  "status": "designing",
  "description": "获取系统中的所有用户",
  "tags": ["用户管理"],
  "folderId": "<folderId>",
  "parameters": {
    "query": [
      {
        "id": "page#0",
        "name": "page",
        "required": false,
        "description": "页码",
        "type": "number"
      }
    ]
  },
  "responses": [
    {
      "name": "成功",
      "code": 200,
      "contentType": "json",
      "description": "返回用户列表"
    }
  ]
}
```

**如何获取 folderId：**
```bash
# 列出目录以找到正确的目录 ID
apifox folder list --project <projectId> --type endpoint --output json

# 在输出中查找目录名称，例如：
# {
#   "id": 12345,
#   "name": "用户管理",
#   "parentId": 0,
#   "type": "endpoint"
# }
# 在接口创建 JSON 中使用此 ID
```

### 数据模型管理

```bash
# 列出所有数据模型
apifox schema list --project <projectId>

# 创建数据模型
apifox schema create --project <projectId> --file ./schema.json

# 更新数据模型
apifox schema update <schemaId> --project <projectId> --file ./schema-update.json

# 删除数据模型
apifox schema delete <schemaId> --project <projectId>
```

### 自动化测试

```bash
# 列出测试用例
apifox test-case list --project <projectId>

# 创建测试用例
apifox test-case create --project <projectId> --file ./test-case.json

# 列出场景用例
apifox test-scenario list --project <projectId>

# 创建场景用例
apifox test-scenario create --project <projectId> --file ./scenario.json

# 运行场景用例
apifox test-scenario run <scenarioId> --project <projectId> --environment <envId>
```

### 环境与变量管理

```bash
# 列出环境
apifox environment list --project <projectId>

# 创建环境
apifox environment create <name> --project <projectId> --base-url <url>

# 列出变量
apifox variables list --project <projectId> --scope global

# 设置变量
apifox variables set --project <projectId> --scope global --key <key> --value <value>
```

### 导入导出

```bash
# 导入 OpenAPI/Swagger
apifox import --project <projectId> --format openapi --file ./openapi.json

# 导出为 OpenAPI
apifox export --project <projectId> --format openapi --output ./openapi.json
```

### 分支管理

```bash
# 列出分支
apifox branch list --project <projectId> --type all

# 创建分支
apifox branch create --project <projectId> --type sprint --name "feature-xxx" --from main

# 合并分支
apifox branch merge --project <projectId> --from <sourceBranch> --to main
```

## JSON Schema 查看

在创建复杂资源前，先查看对应的 JSON Schema：

```bash
# 查看接口创建的 Schema
apifox cli-schema get endpoint-create

# 查看测试用例创建的 Schema
apifox cli-schema get test-case-create

# 校验 JSON 文件
apifox cli-schema validate endpoint-create --file ./endpoint.json
```

## 常见工作流程

详细的常见工作流程见 `references/workflows.md`。

## 先读后写模式

**所有更新操作的强制模式：**

```bash
# 1. 读取：获取当前资源状态
apifox endpoint get <endpointId> --project <projectId> --output json > current.json

# 2. 计划：修改 JSON（仅修改需要更改的字段）

# 3. 显示差异：展示将要更改的内容
echo "将要应用的更改："
diff current.json updated.json

# 4. 确认：获取用户批准

# 5. 执行：应用更新
apifox endpoint update <endpointId> --project <projectId> --file ./updated.json

# 6. 验证：确认更改
apifox endpoint get <endpointId> --project <projectId>
```

## 项目配置

可以在项目根目录创建 `.apifox/settings.json` 保存默认项目 ID：

```json
{
  "projectId": "<your-project-id>"
}
```

这样可以避免每次操作都指定 `--project` 参数。

## 注意事项

1. **先探索**：在进行任何修改之前，务必先探索项目结构
2. **使用 folderId**：将端点放置在适当的目录中，而不是根目录
3. **操作前确认**：任何修改操作前都要告知用户并获得确认
4. **Schema 校验**：创建复杂资源前先用 `cli-schema validate` 校验 JSON 文件
5. **分支保护**：主分支默认受保护，需要通过合并请求进行修改
6. **数据备份**：重要操作前建议先导出项目数据
7. **权限检查**：确保用户有足够的项目权限执行相应操作
8. **不要添加版本前缀**：不得在端点路径中随意添加版本前缀（如 /v1/、/v2/），除非用户明确指定
9. **使用 `"type": "application/json"`**：对于 JSON 请求体，使用完整 MIME 类型 `"application/json"`（不是 `"json"` 短写形式，否则会导致 Web UI 中请求体显示为空）
10. **结构完整**：始终使用完整的 requestBody 结构，包含所有必填字段
11. **参数 ID**：所有参数必须包含 `id` 字段，格式为 `name#index`
12. **示例值**：为所有字段提供 `example` 值，提升文档质量
13. **数据模型引用**：使用 `"$ref": "#/models/{schemaId}"` 格式，schemaId 为数字
14. **在 Web UI 中验证**：创建/更新接口后，务必在 Apifox Web UI 中验证请求体和参数显示正确

## 故障排除

### 登录失败
- 检查令牌格式是否正确（应为 `afxp_` 开头）
- 确认令牌未过期
- 检查网络连接

### 命令执行失败
- 检查项目 ID 是否正确
- 确认用户有该项目的相应权限
- 使用 `--verbose` 参数查看详细错误信息

### JSON 格式错误
- 使用 `cli-schema validate` 校验 JSON 文件
- 检查必填字段是否完整
- 确认字段类型和格式符合 Schema 要求

### 端点创建到了错误的目录
- 先列出目录：`apifox folder list --project <projectId> --type endpoint`
- 在 JSON 中使用 `folderId` 或在 CLI 命令中使用 `--folder-id`
- 如果未指定 folderId，默认值为 0（根目录）

### Web UI 中请求体显示为空

**问题：** 创建/更新接口后，请求体在 Apifox Web UI 中显示为空。

**原因：** requestBody 中使用了 `"type": "json"`（短写形式），而非 `"type": "application/json"`（完整 MIME 类型）。

**解决方案：**
- 在 requestBody 中使用 `"type": "application/json"`
- 使用完整结构：`type`、`parameters`、`jsonSchema`、`required`、`description`、`mediaType`、`examples`、`oasExtensions`
- 参见顶部"关键：常见陷阱与解决方案"章节

### Web UI 中参数不显示
- 确保所有参数都有 `id` 字段（格式：`name#index`，如 `page#0`）
- 确保所有参数都有 `name`、`required`、`description` 和 `type` 字段
- 对于查询参数，需包含 `example` 字段

### 数据模型引用失效
- 使用正确格式：`"$ref": "#/models/{schemaId}"`
- 验证 schemaId 存在：`apifox schema list --project <projectId>`
- 确保 schemaId 为数字（不是 schema 名称）

### 路径中误加了版本前缀
- **除非明确要求，否则不要**在路径中添加 `/v1/`、`/v2/` 等
- 使用 `/api/users` 而非 `/api/v1/users`