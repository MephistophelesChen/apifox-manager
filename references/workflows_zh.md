# Apifox 常见工作流程

## 目录

- [项目初始化](#项目初始化)
- [接口设计流程](#接口设计流程)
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
echo '{"projectId": <你的项目ID>}' > .apifox/settings.json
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

## 接口设计流程

### 创建新接口

```bash
# 1. 查看接口创建的 JSON Schema
apifox cli-schema get endpoint-create

# 2. 创建接口 JSON 文件
cat > new-endpoint.json << 'EOF'
{
  "name": "创建用户",
  "method": "post",
  "path": "/api/users",
  "status": "designing",
  "description": "创建新用户",
  "tags": ["用户管理"],
  "requestBody": {
    "type": "application/json",
    "jsonSchema": {
      "type": "object",
      "properties": {
        "name": {
          "type": "string",
          "description": "用户名"
        },
        "email": {
          "type": "string",
          "description": "邮箱"
        }
      },
      "required": ["name", "email"]
    }
  },
  "responses": [
    {
      "name": "成功",
      "code": 201,
      "contentType": "json",
      "description": "创建成功"
    }
  ]
}
EOF

# 3. 校验 JSON 文件
apifox cli-schema validate endpoint-create --file new-endpoint.json

# 4. 创建接口
apifox endpoint create --project <projectId> --file new-endpoint.json
```

### 批量创建接口

```bash
# 1. 准备接口列表 JSON
cat > endpoints.json << 'EOF'
[
  {
    "name": "获取用户列表",
    "method": "get",
    "path": "/api/users",
    "status": "designing"
  },
  {
    "name": "获取用户详情",
    "method": "get",
    "path": "/api/users/{id}",
    "status": "designing"
  },
  {
    "name": "更新用户",
    "method": "put",
    "path": "/api/users/{id}",
    "status": "designing"
  }
]
EOF

# 2. 循环创建接口
for i in $(seq 0 2); do
  echo "[$i]" | jq -c "." > temp.json
  jq ".[$i]" endpoints.json > temp-endpoint.json
  apifox endpoint create --project <projectId> --file temp-endpoint.json
done
```

### 更新接口状态

```bash
# 批量更新接口状态
apifox endpoint list --project <projectId> --output json | \
  jq -r '.data[].id' | while read endpoint_id; do
    apifox endpoint update $endpoint_id --project <projectId> --status testing
  done
```

---

## 自动化测试流程

### 创建测试用例

```bash
# 1. 查看测试用例创建的 JSON Schema
apifox cli-schema get test-case-create

# 2. 创建测试用例 JSON
cat > test-case.json << 'EOF'
{
  "name": "测试获取用户列表",
  "endpointId": <endpointId>,
  "responseId": <responseId>,
  "steps": [
    {
      "type": "httpApi",
      "name": "发送请求",
      "httpApiId": <endpointId>,
      "httpApiCaseId": <caseId>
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

# 3. 创建测试用例
apifox test-case create --project <projectId> --file test-case.json
```

### 创建场景用例

```bash
# 1. 查看场景用例创建的 JSON Schema
apifox cli-schema get test-scenario-create

# 2. 创建场景用例 JSON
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

# 3. 创建场景用例
apifox test-scenario create --project <projectId> --file scenario.json
```

### 运行测试

```bash
# 1. 查看可用环境
apifox environment list --project <projectId>

# 2. 运行场景用例
apifox test-scenario run <scenarioId> --project <projectId> --environment <envId>

# 3. 运行测试套件
apifox test-suite run <suiteId> --project <projectId> --environment <envId>

# 4. 使用 apifox run 运行（带报告）
apifox run -t <scenarioId> -e <envId> -r cli,html --upload-report
```

---

## 环境配置流程

### 创建环境

```bash
# 1. 创建开发环境
apifox environment create "开发环境" --project <projectId> --base-url http://localhost:3000

# 2. 创建测试环境
apifox environment create "测试环境" --project <projectId> --base-url https://test-api.example.com

# 3. 创建生产环境
apifox environment create "生产环境" --project <projectId> --base-url https://api.example.com
```

### 配置环境变量

```bash
# 1. 设置全局变量
apifox variables set --project <projectId> --scope global --key API_KEY --value "your-api-key"

# 2. 设置环境变量
apifox variables set --project <projectId> --scope environment --key BASE_URL --value "http://localhost:3000"

# 3. 导入变量
apifox variables import --project <projectId> --scope global --file variables.json

# 4. 导出变量
apifox variables export --project <projectId> --scope global --output exported-variables.json
```

---

## 数据导入导出流程

### 导入 OpenAPI/Swagger

```bash
# 1. 导入 OpenAPI 文件
apifox import --project <projectId> --format openapi --file ./swagger.json

# 2. 导入 Postman 集合
apifox import --project <projectId> --format postman --file ./postman-collection.json

# 3. 导入 HAR 文件
apifox import --project <projectId> --format har --file ./network.har
```

### 导出项目数据

```bash
# 1. 导出为 OpenAPI
apifox export --project <projectId> --format openapi --output ./openapi.json

# 2. 导出为 Markdown
apifox export --project <projectId> --format markdown --output ./api-docs.md

# 3. 导出为 HTML
apifox export --project <projectId> --format html --output ./api-docs.html

# 4. 导出为 Postman
apifox export --project <projectId> --format postman --output ./postman.json
```

### 自动导入配置

```bash
# 1. 创建自动导入设置
cat > auto-import.json << 'EOF'
{
  "name": "GitHub 仓库同步",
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

## 分支协作流程

### 创建功能分支

```bash
# 1. 创建迭代分支
apifox branch create --project <projectId> --type sprint --name "feature/user-management" --from main

# 2. 切换到新分支（在 Apifox 客户端中操作）

# 3. 在分支中创建接口
apifox endpoint create --project <projectId> --branch "feature/user-management" --file endpoint.json
```

### 合并分支

```bash
# 1. 预览合并差异
apifox merge-request preview --project <projectId> --from "feature/user-management" --to main

# 2. 直接合并（未受保护分支）
apifox branch merge --project <projectId> --from "feature/user-management" --to main

# 3. 创建合并请求（受保护分支）
apifox merge-request create --project <projectId> --to main --from "feature/user-management" --reviewer-ids 123456 --endpoint-ids 1,2,3
```

### AI 分支工作流

```bash
# 1. 创建 AI 分支
apifox branch create --project <projectId> --type ai --name "ai/20260628-from-main-new-api" --from main

# 2. 在 AI 分支中进行修改
# （使用 --branch 参数指定分支）

# 3. 完成后归档 AI 分支
apifox branch archive "ai/20260628-from-main-new-api" --project <projectId> --type ai
```

---

## 批量操作流程

### 批量更新接口状态

```bash
# 将所有 designing 状态的接口更新为 testing
apifox endpoint list --project <projectId> --output json | \
  jq -r '.data[] | select(.status == "designing") | .id' | while read id; do
    echo "Updating endpoint $id..."
    apifox endpoint update $id --project <projectId> --status testing
  done
```

### 批量删除接口

```bash
# 删除所有 deprecated 状态的接口
apifox endpoint list --project <projectId> --output json | \
  jq -r '.data[] | select(.status == "deprecated") | .id' | while read id; do
    echo "Deleting endpoint $id..."
    apifox endpoint delete $id --project <projectId>
  done
```

### 批量创建目录

```bash
# 创建多个目录
for folder_name in "用户管理" "订单管理" "商品管理" "支付管理"; do
  echo "Creating folder: $folder_name"
  apifox folder create --project <projectId> --type endpoint --name "$folder_name"
done
```

### 导出所有接口文档

```bash
# 导出为 Markdown
apifox export --project <projectId> --format markdown --output "./docs/api-$(date +%Y%m%d).md"

# 导出为 OpenAPI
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
