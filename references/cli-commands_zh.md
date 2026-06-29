# Apifox CLI 命令参考

## 目录

- [身份验证](#身份验证)
- [CLI Schema](#cli-schema)
- [团队与项目](#团队与项目)
- [环境与变量](#环境与变量)
- [接口设计资源管理](#接口设计资源管理)
- [自动化测试](#自动化测试)
- [核心运行命令](#核心运行命令)
- [导入导出](#导入导出)
- [分享文档](#分享文档)
- [分支管理](#分支管理)

---

## 身份验证

| 命令 | 说明 | 示例 |
|------|------|------|
| `login` | 使用令牌登录 | `apifox login --with-token <令牌>` |
| `logout` | 退出登录 | `apifox logout` |
| `whoami` | 显示当前用户信息 | `apifox whoami` |

---

## CLI Schema

| 命令 | 说明 | 示例 |
|------|------|------|
| `cli-schema list` | 列出支持的数据结构 | `apifox cli-schema list` |
| `cli-schema get` | 查看某个命令的 JSON Schema | `apifox cli-schema get endpoint-create` |
| `cli-schema validate` | 校验 JSON 文件 | `apifox cli-schema validate endpoint-create --file ./endpoint.json` |

---

## 团队与项目

### 团队管理

| 命令 | 说明 | 示例 |
|------|------|------|
| `team list` | 列出可访问的团队 | `apifox team list` |
| `team get` | 查看团队详情 | `apifox team get <teamId>` |

### 项目管理

| 命令 | 说明 | 示例 |
|------|------|------|
| `project list` | 列出所有项目 | `apifox project list` |
| `project get` | 查看项目详情 | `apifox project get <projectId>` |
| `project create` | 创建新项目 | `apifox project create --team <teamId> --name "新项目"` |

### 项目设置

| 命令 | 说明 | 示例 |
|------|------|------|
| `project settings get` | 查看项目设置 | `apifox project settings get --project <projectId>` |
| `project settings update` | 更新项目设置 | `apifox project settings update --project <projectId> --file <path>` |

---

## 环境与变量

### 环境管理

| 命令 | 说明 | 示例 |
|------|------|------|
| `environment list` | 列出环境 | `apifox environment list --project <projectId>` |
| `environment get` | 查看环境详情 | `apifox environment get <envId> --project <projectId>` |
| `environment create` | 创建环境 | `apifox environment create <name> --project <projectId> --base-url <url>` |
| `environment update` | 更新环境 | `apifox environment update <envId> --project <projectId> --file <path>` |
| `environment delete` | 删除环境 | `apifox environment delete <envId> --project <projectId>` |

### 变量管理

| 命令 | 说明 | 示例 |
|------|------|------|
| `variables list` | 列出变量 | `apifox variables list --project <projectId> --scope global` |
| `variables get` | 查看变量值 | `apifox variables get --project <projectId> --scope global --key <key>` |
| `variables set` | 设置变量 | `apifox variables set --project <projectId> --scope global --key <key> --value <value>` |
| `variables delete` | 删除变量 | `apifox variables delete --project <projectId> --scope global --key <key>` |
| `variables import` | 导入变量 | `apifox variables import --project <projectId> --scope global --file <path>` |
| `variables export` | 导出变量 | `apifox variables export --project <projectId> --scope global --output <path>` |

---

## 接口设计资源管理

### HTTP API 接口

| 命令 | 说明 | 示例 |
|------|------|------|
| `endpoint list` | 列出接口 | `apifox endpoint list --project <projectId>` |
| `endpoint get` | 查看接口详情 | `apifox endpoint get <endpointId> --project <projectId>` |
| `endpoint create` | 创建接口 | `apifox endpoint create --project <projectId> --file ./endpoint.json` |
| `endpoint create` | 在指定目录创建接口 | `apifox endpoint create --project <projectId> --folder-id <folderId> --file ./endpoint.json` |
| `endpoint update` | 更新接口 | `apifox endpoint update <endpointId> --project <projectId> --file ./endpoint.json` |
| `endpoint delete` | 删除接口 | `apifox endpoint delete <endpointId> --project <projectId>` |

**重要说明：**
- `endpoint list` 输出包含每个接口的 `moduleId` 和 `folderId`
- 在 JSON 文件中使用 `folderId` 或在 CLI 命令中使用 `--folder-id` 将接口放置在特定目录中
- 如果未指定 folderId，默认值为 0（根目录）
- 要发现模块 ID：`apifox endpoint list --project <projectId> --output json | jq '.[].moduleId'`

### 数据模型

| 命令 | 说明 | 示例 |
|------|------|------|
| `schema list` | 列出数据模型 | `apifox schema list --project <projectId>` |
| `schema get` | 查看数据模型详情 | `apifox schema get <schemaId> --project <projectId>` |
| `schema create` | 创建数据模型 | `apifox schema create --project <projectId> --file ./schema.json` |
| `schema update` | 更新数据模型 | `apifox schema update <schemaId> --project <projectId> --file ./schema.json` |
| `schema delete` | 删除数据模型 | `apifox schema delete <schemaId> --project <projectId>` |

### Markdown 文档

| 命令 | 说明 | 示例 |
|------|------|------|
| `doc list` | 列出文档 | `apifox doc list --project <projectId>` |
| `doc get` | 查看文档详情 | `apifox doc get <docId> --project <projectId>` |
| `doc create` | 创建文档 | `apifox doc create --project <projectId> --file ./doc.json` |
| `doc update` | 更新文档 | `apifox doc update <docId> --project <projectId> --file ./doc.json` |
| `doc delete` | 删除文档 | `apifox doc delete <docId> --project <projectId>` |

### 资源目录/文件夹

| 命令 | 说明 | 示例 |
|------|------|------|
| `folder list` | 列出目录 | `apifox folder list --project <projectId> --type endpoint` |
| `folder create` | 创建目录 | `apifox folder create --project <projectId> --type endpoint --name "新目录"` |
| `folder move` | 移动目录 | `apifox folder move <folderId> --project <projectId> --type endpoint --parent <parentId>` |
| `folder update` | 更新目录 | `apifox folder update <folderId> --project <projectId> --type endpoint --name "新目录名"` |
| `folder delete` | 删除目录 | `apifox folder delete <folderId> --project <projectId> --type endpoint` |

`--type` 支持：`endpoint`, `schema`, `test-scenario`, `response-component`, `security-scheme`, `test-suite`, `test-data`

### Mock 期望

| 命令 | 说明 | 示例 |
|------|------|------|
| `mock list` | 列出 Mock 期望 | `apifox mock list --project <projectId> --http-api-id <endpointId>` |
| `mock get` | 查看 Mock 期望详情 | `apifox mock get <mockId> --project <projectId>` |
| `mock create` | 创建 Mock 期望 | `apifox mock create --project <projectId> --file ./mock.json` |
| `mock update` | 更新 Mock 期望 | `apifox mock update <mockId> --project <projectId> --file ./mock.json` |
| `mock delete` | 删除 Mock 期望 | `apifox mock delete <mockId> --project <projectId>` |

### 公共参数

| 命令 | 说明 | 示例 |
|------|------|------|
| `common-parameter list` | 列出公共参数 | `apifox common-parameter list --project <projectId>` |
| `common-parameter get` | 查看公共参数详情 | `apifox common-parameter get <id> --project <projectId>` |
| `common-parameter create` | 创建公共参数 | `apifox common-parameter create --project <projectId> --file ./common-parameter.json` |
| `common-parameter update` | 更新公共参数 | `apifox common-parameter update <id> --project <projectId> --file ./common-parameter.json` |
| `common-parameter import` | 导入公共参数 | `apifox common-parameter import --project <projectId> --file ./common-parameters.json` |
| `common-parameter export` | 导出公共参数 | `apifox common-parameter export --project <projectId> --output ./common-parameters.json` |

### 响应组件

| 命令 | 说明 | 示例 |
|------|------|------|
| `response-component list` | 列出响应组件 | `apifox response-component list --project <projectId>` |
| `response-component get` | 查看响应组件详情 | `apifox response-component get <id> --project <projectId>` |
| `response-component create` | 创建响应组件 | `apifox response-component create --project <projectId> --file ./response-component.json` |
| `response-component update` | 更新响应组件 | `apifox response-component update <id> --project <projectId> --file ./response-component.json` |
| `response-component delete` | 删除响应组件 | `apifox response-component delete <id> --project <projectId>` |

### 鉴权组件

| 命令 | 说明 | 示例 |
|------|------|------|
| `security-scheme list` | 列出鉴权组件 | `apifox security-scheme list --project <projectId>` |
| `security-scheme get` | 查看鉴权组件详情 | `apifox security-scheme get <id> --project <projectId>` |
| `security-scheme create` | 创建鉴权组件 | `apifox security-scheme create --project <projectId> --file ./scheme.json` |
| `security-scheme update` | 更新鉴权组件 | `apifox security-scheme update <id> --project <projectId> --file ./scheme.json` |
| `security-scheme delete` | 删除鉴权组件 | `apifox security-scheme delete <id> --project <projectId>` |

---

## 自动化测试

### 单接口测试用例

| 命令 | 说明 | 示例 |
|------|------|------|
| `test-case list` | 列出测试用例 | `apifox test-case list --project <projectId> --endpoint <endpointId>` |
| `test-case category` | 列出测试用例分组 | `apifox test-case category --project <projectId>` |
| `test-case get` | 查看测试用例详情 | `apifox test-case get <caseId> --project <projectId>` |
| `test-case create` | 创建测试用例 | `apifox test-case create --project <projectId> --file ./case.json` |
| `test-case update` | 更新测试用例 | `apifox test-case update <caseId> --project <projectId> --file ./case.json` |
| `test-case delete` | 删除测试用例 | `apifox test-case delete <caseId> --project <projectId>` |

### 场景用例

| 命令 | 说明 | 示例 |
|------|------|------|
| `test-scenario list` | 列出场景用例 | `apifox test-scenario list --project <projectId>` |
| `test-scenario get` | 查看场景用例详情 | `apifox test-scenario get <scenarioId> --project <projectId>` |
| `test-scenario create` | 创建场景用例 | `apifox test-scenario create --project <projectId> --file ./scenario.json` |
| `test-scenario update` | 更新场景用例 | `apifox test-scenario update <scenarioId> --project <projectId> --file ./scenario.json` |
| `test-scenario delete` | 删除场景用例 | `apifox test-scenario delete <scenarioId> --project <projectId>` |
| `test-scenario run` | 运行场景用例 | `apifox test-scenario run <scenarioId> --project <projectId> --environment <envId>` |

### 测试套件

| 命令 | 说明 | 示例 |
|------|------|------|
| `test-suite list` | 列出测试套件 | `apifox test-suite list --project <projectId>` |
| `test-suite get` | 查看测试套件详情 | `apifox test-suite get <suiteId> --project <projectId>` |
| `test-suite create` | 创建测试套件 | `apifox test-suite create --project <projectId> --file ./suite.json` |
| `test-suite update` | 更新测试套件 | `apifox test-suite update <suiteId> --project <projectId> --file ./suite.json` |
| `test-suite delete` | 删除测试套件 | `apifox test-suite delete <suiteId> --project <projectId>` |
| `test-suite run` | 运行测试套件 | `apifox test-suite run <suiteId> --project <projectId> --environment <envId>` |

### 测试数据

| 命令 | 说明 | 示例 |
|------|------|------|
| `test-data list` | 列出测试数据集 | `apifox test-data list --project <projectId>` |
| `test-data get` | 查看测试数据详情 | `apifox test-data get <dataId> --project <projectId>` |
| `test-data create` | 创建测试数据集 | `apifox test-data create --project <projectId> --file ./test-data.json` |
| `test-data update` | 更新测试数据集 | `apifox test-data update <dataId> --project <projectId> --file ./test-data.json` |
| `test-data delete` | 删除测试数据集 | `apifox test-data delete <dataId> --project <projectId>` |

### 测试报告

| 命令 | 说明 | 示例 |
|------|------|------|
| `test-report list` | 列出测试报告 | `apifox test-report list --project <projectId>` |
| `test-report get` | 查看测试报告详情 | `apifox test-report get <reportId> --project <projectId>` |
| `test-report download` | 下载测试报告 | `apifox test-report download <reportId> --project <projectId> --format json --output ./report.json` |
| `test-report delete` | 删除测试报告 | `apifox test-report delete <reportId> --project <projectId>` |

### Runner

| 命令 | 说明 | 示例 |
|------|------|------|
| `runner list` | 列出 Runner | `apifox runner list --project <projectId>` |
| `runner get` | 查看 Runner 详情 | `apifox runner get <runnerId> --project <projectId>` |
| `runner create` | 创建 Runner | `apifox runner create --team <teamId> --name <name> --runner-type <type> --server-type <type>` |
| `runner check` | 检查 Runner 健康状态 | `apifox runner check <runnerId> --team <teamId>` |
| `runner delete` | 删除 Runner | `apifox runner delete <runnerId> --project <projectId>` |

### 定时任务

| 命令 | 说明 | 示例 |
|------|------|------|
| `scheduled-task list` | 列出定时任务 | `apifox scheduled-task list --project <projectId>` |
| `scheduled-task get` | 查看定时任务详情 | `apifox scheduled-task get <taskId> --project <projectId>` |
| `scheduled-task create` | 创建定时任务 | `apifox scheduled-task create --project <projectId> --file ./scheduled-task.json` |
| `scheduled-task update` | 更新定时任务 | `apifox scheduled-task update <taskId> --project <projectId> --file ./scheduled-task.json` |
| `scheduled-task delete` | 删除定时任务 | `apifox scheduled-task delete <taskId> --project <projectId>` |
| `scheduled-task run` | 手动触发定时任务 | `apifox scheduled-task run <taskId> --project <projectId>` |

---

## 核心运行命令

```bash
apifox run [选项]
```

### 常用参数

| 参数 | 说明 |
|------|------|
| `--access-token <token>` | 设置鉴权令牌 |
| `-t, --test-scenario <id>` | 指定场景用例 ID |
| `-f, --test-scenario-folder <id>` | 指定场景用例目录 ID |
| `--test-suite <id>` | 指定测试套件 ID |
| `--project <id>` | 项目 ID |
| `--branch <branchName>` | 指定分支 |
| `-e, --environment <id>` | 环境 ID |
| `-r, --reporters [reporters]` | 报告类型 (cli, html, json, junit) |
| `-n, --iteration-count <n>` | 循环次数 |
| `-d, --iteration-data <path>` | 循环数据文件 |
| `--on-error <behavior>` | 错误处理 (ignore, continue, end) |
| `--global-var <key=value>` | 设置全局变量 |
| `--env-var <key=value>` | 设置环境变量 |
| `--upload-report` | 上传测试报告 |

### 示例

```bash
# 运行场景用例
apifox run --access-token <token> -t 637132 -e 358171 -r cli,html

# 运行测试套件
apifox run --access-token <token> --test-suite 123 -e 358171 -r cli,html

# 运行本地导出文件
apifox run ./scenario.apifox-cli.json -r cli,html
```

---

## 导入导出

### 导入项目数据

```bash
apifox import --project <projectId> --format <format> --file <path>
```

支持的格式：`openapi`, `postman`, `har`, `insomnia`, `jmeter`, `wsdl`, `yapi`, `rap2`, `apidoc`, `hoppscotch`, `markdown`, `jsonschema`, `apifox`

### 导出项目数据

```bash
apifox export --project <projectId> --format <format> --output <path>
```

支持的格式：`openapi`, `markdown`, `html`, `postman`

### 自动导入设置

| 命令 | 说明 | 示例 |
|------|------|------|
| `import auto-import list` | 列出自动导入设置 | `apifox import auto-import list --project <projectId>` |
| `import auto-import create` | 创建自动导入设置 | `apifox import auto-import create --project <projectId> --file ./auto-import.json` |
| `import auto-import get` | 查看自动导入设置 | `apifox import auto-import get <settingId> --project <projectId>` |
| `import auto-import delete` | 删除自动导入设置 | `apifox import auto-import delete <settingId> --project <projectId>` |

### OAS 导出设置

| 命令 | 说明 | 示例 |
|------|------|------|
| `export settings list` | 列出导出设置 | `apifox export settings list --project <projectId>` |
| `export settings create` | 创建导出设置 | `apifox export settings create --project <projectId> --file ./export-setting.json` |
| `export settings get` | 查看导出设置 | `apifox export settings get <settingId> --project <projectId>` |
| `export settings update` | 更新导出设置 | `apifox export settings update <settingId> --project <projectId> --file ./export-setting.json` |
| `export settings delete` | 删除导出设置 | `apifox export settings delete <settingId> --project <projectId>` |

---

## 分享文档

### 文档站

| 命令 | 说明 | 示例 |
|------|------|------|
| `docs-site list` | 列出文档站 | `apifox docs-site list --project <projectId>` |
| `docs-site get` | 查看文档站详情 | `apifox docs-site get <siteId> --project <projectId>` |
| `docs-site create` | 创建文档站 | `apifox docs-site create --project <projectId> --file ./docs-site.json` |
| `docs-site update` | 更新文档站 | `apifox docs-site update <siteId> --project <projectId> --file ./docs-site.json` |
| `docs-site delete` | 删除文档站 | `apifox docs-site delete <siteId> --project <projectId>` |

### 在线文档

| 命令 | 说明 | 示例 |
|------|------|------|
| `shared-doc list` | 列出在线文档 | `apifox shared-doc list --project <projectId>` |
| `shared-doc get` | 查看在线文档详情 | `apifox shared-doc get <docId> --project <projectId>` |
| `shared-doc create` | 创建在线文档 | `apifox shared-doc create --project <projectId> --file ./shared-doc.json` |
| `shared-doc update` | 更新在线文档 | `apifox shared-doc update <docId> --project <projectId> --file ./shared-doc.json` |
| `shared-doc delete` | 删除在线文档 | `apifox shared-doc delete <docId> --project <projectId>` |

---

## 分支管理

### 迭代分支

| 命令 | 说明 | 示例 |
|------|------|------|
| `branch list --type sprint` | 列出迭代分支 | `apifox branch list --project <projectId> --type sprint` |
| `branch get --type sprint` | 查看迭代分支详情 | `apifox branch get <branchName> --project <projectId> --type sprint` |
| `branch create --type sprint` | 创建迭代分支 | `apifox branch create --project <projectId> --type sprint --name "新分支" --from main` |
| `branch update --type sprint` | 更新迭代分支 | `apifox branch update <branchName> --project <projectId> --type sprint --name 新名称` |
| `branch merge` | 合并分支 | `apifox branch merge --project <projectId> --from <source> --to <target> --endpoint-ids <ids>` |
| `branch pick-to` | 导入资源到目标分支 | `apifox branch pick-to --project <projectId> --from <source> --to <target> --endpoint-ids <ids>` |
| `branch archive --type sprint` | 归档迭代分支 | `apifox branch archive <branchName> --project <projectId> --type sprint` |
| `branch delete --type sprint` | 删除迭代分支 | `apifox branch delete <branchName> --project <projectId> --type sprint` |

### AI 分支

| 命令 | 说明 | 示例 |
|------|------|------|
| `branch list --type ai` | 列出 AI 分支 | `apifox branch list --project <projectId> --type ai` |
| `branch create --type ai` | 创建 AI 分支 | `apifox branch create --project <projectId> --type ai --name "ai/xxx" --from main` |
| `branch update --type ai` | 更新 AI 分支 | `apifox branch update <branchName> --project <projectId> --type ai --name <newName>` |
| `branch archive --type ai` | 归档 AI 分支 | `apifox branch archive <branchName> --project <projectId> --type ai` |
| `branch delete --type ai` | 删除 AI 分支 | `apifox branch delete <branchName> --project <projectId> --type ai` |

### 合并请求

| 命令 | 说明 | 示例 |
|------|------|------|
| `merge-request preview` | 预览合并差异 | `apifox merge-request preview --project <projectId> --from <source> --to <target>` |
| `merge-request list` | 列出合并请求 | `apifox merge-request list --project <projectId> --to <target>` |
| `merge-request get` | 查看合并请求详情 | `apifox merge-request get <id> --project <projectId> --to <target>` |
| `merge-request create` | 创建合并请求 | `apifox merge-request create --project <projectId> --to <target> --from <source> --reviewer-ids <ids>` |
| `merge-request update` | 更新合并请求 | `apifox merge-request update <id> --project <projectId> --to <target> --file ./merge-request.json` |
| `merge-request approve` | 批准合并请求 | `apifox merge-request approve <id> --project <projectId> --to <target> --file ./approve.json` |
| `merge-request reject` | 拒绝合并请求 | `apifox merge-request reject <id> --project <projectId> --to <target>` |
| `merge-request delete` | 删除合并请求 | `apifox merge-request delete <id> --project <projectId> --to <target>` |
