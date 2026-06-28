---
name: apifox-manager
description: "Apifox API 文档管理与自动化测试技能。用于管理 Apifox 项目中的接口文档、数据模型、测试用例、环境配置等。支持通过 CLI 创建、更新、删除接口，管理测试用例和场景，配置环境变量，导入导出数据，管理分支和合并请求等。当用户提到 Apifox、API 文档、接口测试、接口自动化测试、Mock 服务、API 协作平台时触发此技能。"
---

# Apifox Manager

Apifox API 文档管理与自动化测试技能。通过 Apifox CLI 对项目进行全面管理，包括接口设计、自动化测试、环境配置、数据导入导出、分支协作等。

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

### 2. 操作前确认

**重要原则**：在执行任何可能修改项目的操作前，必须明确告知用户将要做什么，得到明确答复后再行动。

示例确认话术：
```
我将要执行以下操作：
- 操作类型：创建接口
- 目标项目：项目 ID <your-project-id>
- 操作详情：创建一个 GET /api/users 接口，用于获取用户列表

请确认是否继续？
```

### 3. 执行操作

根据用户需求选择合适的命令组合。常见操作流程见 `references/workflows.md`。

### 4. 验证结果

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

# 更新接口
apifox endpoint update <endpointId> --project <projectId> --file ./endpoint-update.json

# 删除接口
apifox endpoint delete <endpointId> --project <projectId>
```

**接口创建 JSON 格式示例：**
```json
{
  "name": "获取用户列表",
  "method": "get",
  "path": "/api/users",
  "status": "designing",
  "description": "获取系统中的所有用户",
  "tags": ["用户管理"],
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

## 项目配置

可以在项目根目录创建 `.apifox/settings.json` 保存默认项目 ID：

```json
{
  "projectId": "<your-project-id>"
}
```

这样可以避免每次操作都指定 `--project` 参数。

## 注意事项

1. **操作前确认**：任何修改操作前都要告知用户并获得确认
2. **Schema 校验**：创建复杂资源前先用 `cli-schema validate` 校验 JSON 文件
3. **分支保护**：主分支默认受保护，需要通过合并请求进行修改
4. **数据备份**：重要操作前建议先导出项目数据
5. **权限检查**：确保用户有足够的项目权限执行相应操作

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
