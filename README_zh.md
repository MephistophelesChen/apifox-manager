# Apifox Manager 技能

Apifox API 文档管理与自动化测试技能，通过 Apifox CLI 对项目进行全面管理。

## 功能特性

- **接口管理**：创建、更新、删除 HTTP API 接口
- **数据模型**：管理项目中的数据模型定义
- **自动化测试**：创建和运行测试用例、场景用例、测试套件
- **环境配置**：管理测试环境和变量
- **数据导入导出**：支持 OpenAPI、Postman、HAR 等格式
- **分支协作**：管理迭代分支、AI 分支和合并请求
- **Mock 服务**：配置接口 Mock 期望

## 安装要求

- Node.js >= 16
- Apifox CLI (`npm install -g apifox-cli`)
- Apifox API 访问令牌

## 快速开始

### 1. 获取 API 访问令牌

1. 登录 Apifox Web 端：https://app.apifox.com
2. 点击右上角头像 → 账号设置 → API 访问令牌
3. 点击"新建"，输入令牌名称，选择有效期
4. 复制并保存令牌（只显示一次）

### 2. 登录 Apifox CLI

```bash
apifox login --with-token <你的API访问令牌>
```

### 3. 获取项目 ID

1. 在 Apifox 中打开项目
2. 左侧边栏 → 项目设置 → 基本设置
3. 在基本信息中找到"项目 ID"

### 4. 配置项目（可选）

```bash
echo '{"projectId": <你的项目ID>}' > .apifox/settings.json
```

## 使用方法

### 检查环境

运行检查脚本验证环境是否就绪：

```bash
bash scripts/check-apifox-setup.sh
```

### 常见操作

#### 创建接口

```bash
# 查看接口创建的 JSON Schema
apifox cli-schema get endpoint-create

# 创建接口
apifox endpoint create --project <projectId> --file ./endpoint.json
```

#### 运行测试

```bash
# 运行场景用例
apifox test-scenario run <scenarioId> --project <projectId> --environment <envId>

# 运行并生成报告
apifox run -t <scenarioId> -e <envId> -r cli,html --upload-report
```

#### 导入导出

```bash
# 导入 OpenAPI
apifox import --project <projectId> --format openapi --file ./openapi.json

# 导出为 Markdown
apifox export --project <projectId> --format markdown --output ./api-docs.md
```

## 文档

- [CLI 命令参考](references/cli-commands.md)：所有 CLI 命令的详细说明
- [常见工作流程](references/workflows.md)：常见操作流程和示例

## 项目结构

```
apifox-manager/
├── SKILL.md                    # 技能主文件
├── README.md                   # 本文件
├── references/
│   ├── cli-commands.md         # CLI 命令参考
│   └── workflows.md            # 常见工作流程
└── scripts/
    └── check-apifox-setup.sh   # 环境检查脚本
```

## 注意事项

1. **操作前确认**：任何修改操作前都要告知用户并获得确认
2. **Schema 校验**：创建复杂资源前先用 `cli-schema validate` 校验 JSON 文件
3. **分支保护**：主分支默认受保护，需要通过合并请求进行修改
4. **数据备份**：重要操作前建议先导出项目数据

## 许可证

MIT License
