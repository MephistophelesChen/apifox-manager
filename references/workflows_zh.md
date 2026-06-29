# Apifox 常见工作流程

## 目录

- [项目初始化](#项目初始化)
- [项目探索（强制）](#项目探索强制)
- [接口设计流程](#接口设计流程)
- [先读后写模式](#先读后写模式)
- [自动化测试流程](#自动化测试流程)
- [环境配置流程](#环境配置流程)
- [数据导入导出流程](#数据导入导出流程)
- [分支协作流程](#分支协作流程)
- [批量操作流程](#批量操作流程)

---

## 项目初始化

### 首次使用 Apifox CLI

```bash
# 1. 安装 Apifox CLI
npm install -g apifox-cli

# 2. 验证安装
apifox -v

# 3. 登录
apifox login --with-token <你的API访问令牌>

# 4. 验证登录
apifox whoami

# 5. 查看项目列表
apifox project list

# 6. 创建项目配置文件（可选）
echo '{"projectId": "<你的项目ID>}' > .apifox/settings.json
```

### 获取 API 访问令牌

1. 登录 Apifox Web 端：https://app.apifox.com
2. 点击右上角头像 → 账号设置 → API 访问令牌
3. 点击"新建"
4. 输入令牌名称（如 "CLI"），选择有效期
5. 点击"保存并生成令牌"
6. 复制并保存令牌（只显示一次）

### 获取项目 ID

1. 在 Apifox 中打开项目
2. 左侧边栏 → 项目设置 → 基本设置
3. 在基本信息中找到"项目 ID"
4. 复制项目 ID

---

## 项目探索（强制）

**硬性规则：在创建任何资源之前，必须先探索项目结构。**

### 完整项目探索脚本

```bash
#!/bin/bash
PROJECT_ID="<你的项目ID>"

echo "=== 1. 列出接口目录（获取 folderId）==="
apifox folder list --project $PROJECT_ID --type endpoint

echo "=== 2. 列出数据模型目录 ==="
apifox folder list --project $PROJECT_ID --type schema

echo "=== 3. 列出场景用例目录 ==="
apifox folder list --project $PROJECT_ID --type test-scenario

echo "=== 4. 列出所有接口（获取 moduleId）==="
apifox endpoint list --project $PROJECT_ID --output json

echo "=== 5. 列出环境 ==="
apifox environment list --project $PROJECT_ID

echo "=== 6. 列出数据模型 ==="
apifox schema list --project $PROJECT_ID

echo "=== 7. 列出测试用例 ==="
apifox test-case list --project $PROJECT_ID

echo "=== 8. 列出场景用例 ==="
apifox test-scenario list --project $PROJECT_ID

echo "=== 9. 列出分支 ==="
apifox branch list --project $PROJECT_ID --type all
```

### 理解输出

**目录列表输出：**
```json
{
  "id": 12345,
  "name": "用户管理",
  "parentId": 0,
  "type": "endpoint"
}
```
- `id` = 创建接口时使用的 folderId
- `parentId` = 0 表示根级别，否则为子目录

**接口列表输出：**
```json
{
  "id": 67890,
  "name": "获取用户列表",
  "method": "get",
  "path": "/api/users",
  "moduleId": 501,
  "folderId": 12345,
  "status": "designing"
}
```
- `moduleId` = 此接口所属的模块
- `folderId` = 此接口所在的目录

### 如何找到正确的目录

```bash
# 列出所有接口目录
apifox folder list --project <projectId> --type endpoint

# 如果需要按名称查找特定目录：
apifox folder list --project <projectId> --type endpoint --output json | jq '.[] | select(.name == "用户管理")'

# 如果需要查找子目录：
apifox folder list --project <projectId> --type endpoint --folder-id <parentFolderId>
```

### 如何检查接口是否已存在

```bash
# 列出所有接口并检查重复
apifox endpoint list --project <projectId> --output json | jq '.[] | select(.method == "get" and .path == "/api/users")'

# 如果为空，可以安全创建。如果不为空，接口已存在。
```

---

## 接口设计流程

### 创建新接口（包含 folderId）

```bash
# 1. 探索：列出目录以找到正确的 folderId
apifox folder list --project <projectId> --type endpoint
# 记下"用户管理"的 folderId（例如 12345）

# 2. 探索：检查接口是否已存在
apifox endpoint list --project <projectId> --output json | jq '.[] | select(.method == "get" and .path == "/api/users")'
# 如果为空，继续。如果不为空，接口已存在。

# 3. 查看 Schema：检查所需的 JSON 结构
apifox cli-schema get endpoint-create

# 4. 创建 JSON：准备包含 folderId 的 endpoint.json
cat > new-endpoint.json << 'EOF'
{
  "name": "获取用户列表",
  "method": "get",
  "path": "/api/users",
  "status": "designing",
  "description": "获取系统中的所有用户",
  "tags": ["用户管理"],
  "folderId": 12345,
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
EOF

# 5. 校验：检查 JSON 是否符合 Schema
apifox cli-schema validate endpoint-create --file new-endpoint.json

# 6. 确认：向用户展示将要创建的内容
echo "将要创建：GET /api/users 在目录 '用户管理'（ID: 12345）中"

# 7. 创建：创建接口
apifox endpoint create --project <projectId> --file new-endpoint.json

# 8. 验证：确认创建成功
apifox endpoint get <newEndpointId> --project <projectId>
```

### 创建新目录

```bash
# 1. 探索：列出现有目录以检查重复
apifox folder list --project <projectId> --type endpoint
# 检查"用户管理"是否已存在

# 2. 创建：在根级别创建目录
apifox folder create --project <projectId> --type endpoint --name "用户管理"

# 3. 创建子目录：在父目录下创建
apifox folder create --project <projectId> --type endpoint --name "认证" --parent <parentFolderId>

# 4. 验证：列出目录以确认
apifox folder list --project <projectId> --type endpoint
```

### 批量创建接口

```bash
# 1. 探索：列出目录以获取 folderIds
apifox folder list --project <projectId> --type endpoint --output json > folders.json

# 2. 探索：列出现有接口以避免重复
apifox endpoint list --project <projectId> --output json > existing.json

# 3. 准备：创建包含 folderIds 的接口 JSON
cat > endpoints.json << 'EOF'
[
  {
    "name": "获取用户列表",
    "method": "get",
    "path": "/api/users",
    "folderId": 12345,
    "status": "designing"
  },
  {
    "name": "获取用户详情",
    "method": "get",
    "path": "/api/users/{id}",
    "folderId": 12345,
    "status": "designing"
  },
  {
    "name": "更新用户",
    "method": "put",
    "path": "/api/users/{id}",
    "folderId": 12345,
    "status": "designing"
  }
]
EOF

# 4. 校验：检查每个接口是否符合 Schema
for i in $(seq 0 2); do
  jq ".[$i]" endpoints.json > temp-endpoint.json
  apifox cli-schema validate endpoint-create --file temp-endpoint.json
done

# 5. 创建：循环创建接口
for i in $(seq 0 2); do
  jq ".[$i]" endpoints.json > temp-endpoint.json
  apifox endpoint create --project <projectId> --file temp-endpoint.json
done
```

---

## 先读后写模式

**所有更新操作的强制模式：**

### 更新接口（先读后写）

```bash
# 1. 读取：获取当前接口状态
apifox endpoint get <endpointId> --project <projectId> --output json > current.json

# 2. 计划：修改 JSON
# 示例：更新描述并添加新参数
jq '.description = "更新后的描述" | .parameters.query += [{"id": "limit#0", "name": "limit", "required": false, "description": "每页数量", "type": "number"}]' current.json > updated.json

# 3. 显示差异：展示将要更改的内容
echo "将要应用的更改："
diff current.json updated.json

# 4. 确认：获取用户批准
echo "请确认以上更改。是否继续？(y/n)"

# 5. 执行：应用更新
apifox endpoint update <endpointId> --project <projectId> --file updated.json

# 6. 验证：确认更改
apifox endpoint get <endpointId> --project <projectId>
```

### 更新目录（先读后写）

```bash
# 1. 读取：获取当前目录状态
apifox folder list --project <projectId> --type endpoint --output json | jq '.[] | select(.id == <folderId>)' > current-folder.json

# 2. 计划：修改内容
jq '.name = "新目录名称"' current-folder.json > updated-folder.json

# 3. 显示差异
diff current-folder.json updated-folder.json

# 4. 确认

# 5. 执行
apifox folder update <folderId> --project <projectId> --type endpoint --name "新目录名称"

# 6. 验证
apifox folder list --project <projectId> --type endpoint
```

---

## 自动化测试流程

### 创建测试用例（包含接口发现）

```bash
# 1. 探索：列出接口以找到 endpointId
apifox endpoint list --project <projectId> --output json
# 记下要测试的接口 ID（例如 67890）

# 2. 探索：获取接口详情以找到 responseId
apifox endpoint get 67890 --project <projectId> --output json
# 从 responses 数组中记下 responseId（例如 11111）

# 3. 查看 Schema：检查测试用例创建 Schema
apifox cli-schema get test-case-create

# 4. 创建 JSON：准备包含 endpointId 和 responseId 的测试用例
cat > test-case.json << 'EOF'
{
  "name": "测试获取用户列表",
  "endpointId": 67890,
  "responseId": 11111,
  "steps": [
    {
      "type": "httpApi",
      "name": "发送请求",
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

# 5. 校验
apifox cli-schema validate test-case-create --file test-case.json

# 6. 创建
apifox test-case create --project <projectId> --file test-case.json
```

### 创建场景用例（包含多个接口）

```bash
# 1. 探索：列出所有接口以找到 ID
apifox endpoint list --project <projectId> --output json
# 记下：createEndpointId, getEndpointId, updateEndpointId

# 2. 探索：列出测试用例以找到 caseIds
apifox test-case list --project <projectId> --output json

# 3. 创建场景
cat > scenario.json << 'EOF'
{
  "name": "用户管理完整流程",
  "description": "测试用户创建、查询、更新、删除的完整流程",
  "steps": [
    {
      "type": "httpApi",
      "name": "创建用户",
      "httpApiId": <createEndpointId>,
      "httpApiCaseId": <createCaseId>
    },
    {
      "type": "httpApi",
      "name": "查询用户",
      "httpApiId": <getEndpointId>,
      "httpApiCaseId": <getCaseId>
    },
    {
      "type": "httpApi",
      "name": "更新用户",
      "httpApiId": <updateEndpointId>,
      "httpApiCaseId": <updateCaseId>
    }
  ]
}
EOF

# 4. 校验并创建
apifox cli-schema validate test-scenario-create --file scenario.json
apifox test-scenario create --project <projectId> --file scenario.json
```

### 运行测试

```bash
# 1. 探索：列出可用环境
apifox environment list --project <projectId>
# 记下 environmentId（例如 358171）

# 2. 探索：列出测试场景
apifox test-scenario list --project <projectId>
# 记下 scenarioId（例如 637132）

# 3. 运行：运行场景用例
apifox test-scenario run <scenarioId> --project <projectId> --environment <envId>

# 4. 带报告运行：使用 apifox run 获取详细报告
apifox run -t <scenarioId> -e <envId> -r cli,html --upload-report
```

---

## 环境配置流程

### 创建环境

```bash
# 1. 探索：列出现有环境
apifox environment list --project <projectId>
# 检查"开发环境"是否已存在

# 2. 创建：创建开发环境
apifox environment create "开发环境" --project <projectId> --base-url http://localhost:3000

# 3. 创建：创建测试环境
apifox environment create "测试环境" --project <projectId> --base-url https://test-api.example.com

# 4. 创建：创建生产环境
apifox environment create "生产环境" --project <projectId> --base-url https://api.example.com
```

### 配置环境变量

```bash
# 1. 探索：列出现有变量
apifox variables list --project <projectId> --scope global

# 2. 设置：设置全局变量
apifox variables set --project <projectId> --scope global --key API_KEY --value "your-api-key"

# 3. 设置：设置环境变量
apifox variables set --project <projectId> --scope environment --key BASE_URL --value "http://localhost:3000"

# 4. 导入：从文件导入变量
apifox variables import --project <projectId> --scope global --file variables.json

# 5. 导出：导出变量到文件
apifox variables export --project <projectId> --scope global --output exported-variables.json
```

---

## 数据导入导出流程

### 导入 OpenAPI/Swagger

```bash
# 1. 探索：列出现有接口以了解当前状态
apifox endpoint list --project <projectId>
# 注意：导入将根据设置合并或覆盖

# 2. 导入：导入 OpenAPI 文件
apifox import --project <projectId> --format openapi --file ./swagger.json

# 3. 验证：列出接口以确认导入
apifox endpoint list --project <projectId>
```

### 导出项目数据

```bash
# 1. 导出：导出为 OpenAPI
apifox export --project <projectId> --format openapi --output ./openapi.json

# 2. 导出：导出为 Markdown
apifox export --project <projectId> --format markdown --output ./api-docs.md

# 3. 导出：导出为 HTML
apifox export --project <projectId> --format html --output ./api-docs.html

# 4. 导出：导出为 Postman
apifox export --project <projectId> --format postman --output ./postman.json
```

---

## 分支协作流程

### 创建功能分支

```bash
# 1. 探索：列出现有分支
apifox branch list --project <projectId> --type all
# 检查分支是否已存在

# 2. 创建：创建迭代分支
apifox branch create --project <projectId> --type sprint --name "feature/user-management" --from main

# 3. 切换：切换到新分支（在 Apifox 客户端中操作）

# 4. 创建接口：在分支中创建接口
apifox endpoint create --project <projectId> --branch "feature/user-management" --file endpoint.json
```

### 合并分支

```bash
# 1. 预览：预览合并差异
apifox merge-request preview --project <projectId> --from "feature/user-management" --to main

# 2. 合并：直接合并（未受保护分支）
apifox branch merge --project <projectId> --from "feature/user-management" --to main

# 3. 创建 MR：创建合并请求（受保护分支）
apifox merge-request create --project <projectId> --to main --from "feature/user-management" --reviewer-ids 123456 --endpoint-ids 1,2,3
```

### AI 分支工作流

```bash
# 1. 创建：创建 AI 分支
apifox branch create --project <projectId> --type ai --name "ai/20260628-from-main-new-api" --from main

# 2. 探索：列出分支中的现有接口
apifox endpoint list --project <projectId> --branch "ai/20260628-from-main-new-api"

# 3. 修改：在 AI 分支中进行修改
# （使用 --branch 参数指定分支）

# 4. 归档：完成后归档 AI 分支
apifox branch archive "ai/20260628-from-main-new-api" --project <projectId> --type ai
```

---

## 批量操作流程

### 批量更新接口状态

```bash
# 1. 探索：列出所有"设计中"状态的接口
apifox endpoint list --project <projectId> --output json | jq '.data[] | select(.status == "designing")'

# 2. 更新：更新所有设计中状态接口为测试中
apifox endpoint list --project <projectId> --output json | \
  jq -r '.data[] | select(.status == "designing") | .id' | while read id; do
    echo "更新接口 $id..."
    apifox endpoint update $id --project <projectId> --status testing
  done
```

### 批量删除接口

```bash
# 1. 探索：列出所有"已弃用"状态的接口
apifox endpoint list --project <projectId> --output json | jq '.data[] | select(.status == "deprecated")'

# 2. 删除：删除所有已弃用状态接口
apifox endpoint list --project <projectId> --output json | \
  jq -r '.data[] | select(.status == "deprecated") | .id' | while read id; do
    echo "删除接口 $id..."
    apifox endpoint delete $id --project <projectId>
  done
```

### 批量创建目录

```bash
# 1. 探索：列出现有目录
apifox folder list --project <projectId> --type endpoint
# 检查哪些目录已存在

# 2. 创建：创建多个目录
for folder_name in "用户管理" "订单管理" "商品管理" "支付管理"; do
  echo "创建目录：$folder_name"
  apifox folder create --project <projectId> --type endpoint --name "$folder_name"
done
```

### 导出所有接口文档

```bash
# 1. 导出：导出为带时间戳的 Markdown
apifox export --project <projectId> --format markdown --output "./docs/api-$(date +%Y%m%d).md"

# 2. 导出：导出为带时间戳的 OpenAPI
apifox export --project <projectId> --format openapi --output "./docs/openapi-$(date +%Y%m%d).json"
```

---

## 故障排除流程

### 检查登录状态

```bash
# 检查当前登录用户
apifox whoami

# 如果未登录，重新登录
apifox login --with-token <令牌>
```

### 检查项目访问权限

```bash
# 列出可访问的项目
apifox project list

# 检查特定项目
apifox project get <projectId>
```

### 查看详细错误信息

```bash
# 使用 --verbose 参数
apifox endpoint list --project <projectId> --verbose
```

### 校验 JSON 文件

```bash
# 校验接口 JSON
apifox cli-schema validate endpoint-create --file endpoint.json

# 校验测试用例 JSON
apifox cli-schema validate test-case-create --file test-case.json
```

### 按路径查找接口

```bash
# 按路径搜索接口
apifox endpoint list --project <projectId> --output json | jq '.[] | select(.path == "/api/users")'

# 按方法和路径搜索接口
apifox endpoint list --project <projectId> --output json | jq '.[] | select(.method == "get" and .path == "/api/users")'
```

### 按名称查找目录

```bash
# 按名称搜索目录
apifox folder list --project <projectId> --type endpoint --output json | jq '.[] | select(.name == "用户管理")'
```

---

## 常见陷阱与如何避免

### 1. Request Body 中 `"type": "json"` 陷阱

**问题：** 创建接口后，请求体在 Apifox Web UI 中显示为空。

**原因：** requestBody 中使用了 `"type": "json"`（短写形式），而非 `"type": "application/json"`（完整 MIME 类型）。

**解决方案：** 使用 `"type": "application/json"`。requestBody 中 `type` 的有效值为完整 MIME 类型：`"none"`、`"application/json"`、`"application/x-www-form-urlencoded"`、`"multipart/form-data"`、`"application/xml"`、`"text/plain"`、`"application/octet-stream"`、`"graphql"`、`"application/x-msgpack"`。

```json
// ❌ 错误（短写形式，Web UI 不渲染）
"requestBody": { "type": "json", "jsonSchema": { ... } }

// ✅ 正确（完整 MIME 类型）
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

### 2. 参数缺少 `id` 字段

**问题：** 参数在 Web UI 中不显示。

**解决方案：** 每个参数必须包含 `id` 字段，格式为 `name#index`（如 `page#0`、`pageSize#1`）。

### 3. 数据模型引用使用名称而非 ID

**问题：** `$ref` 引用数据模型后无法正确显示。

**解决方案：** 使用数字 schemaId，而非模型名称：
```json
// ❌ 错误
"$ref": "#/models/Activity"

// ✅ 正确
"$ref": "#/models/289099426"
```

### 4. 路径误加版本前缀

**问题：** 接口路径被自动添加了 `/v1/` 前缀。

**解决方案：** 除非用户明确要求，否则不要添加版本前缀。使用 `/api/users` 而非 `/api/v1/users`。

### 5. 创建接口前未检查重复

**问题：** 创建了重复的接口（相同 method + path）。

**解决方案：** 创建前先检查：
```bash
apifox endpoint list --project <projectId> --output json | jq '.[] | select(.method == "get" and .path == "/api/users")'
```

### 6. 接口创建在错误的模块/目录

**问题：** 接口创建到了错误的模块或目录中。

**解决方案：** 创建前先探索项目结构，获取正确的 `moduleId` 和 `folderId`：
```bash
apifox folder list --project <projectId> --type endpoint
apifox endpoint list --project <projectId>
```