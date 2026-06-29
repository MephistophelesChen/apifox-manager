# Apifox CLI Commands Reference

## Table of Contents

- [Authentication](#authentication)
- [CLI Schema](#cli-schema)
- [Teams and Projects](#teams-and-projects)
- [Environments and Variables](#environments-and-variables)
- [Interface Design Resources](#interface-design-resources)
- [Automated Testing](#automated-testing)
- [Core Run Command](#core-run-command)
- [Import/Export](#importexport)
- [Documentation Sharing](#documentation-sharing)
- [Branch Management](#branch-management)

---

## Authentication

| Command | Description | Example |
|---------|-------------|---------|
| `login` | Login with token | `apifox login --with-token <token>` |
| `logout` | Logout | `apifox logout` |
| `whoami` | Show current user info | `apifox whoami` |

---

## CLI Schema

| Command | Description | Example |
|---------|-------------|---------|
| `cli-schema list` | List supported data structures | `apifox cli-schema list` |
| `cli-schema get` | View JSON Schema for a command | `apifox cli-schema get endpoint-create` |
| `cli-schema validate` | Validate JSON file | `apifox cli-schema validate endpoint-create --file ./endpoint.json` |

---

## Teams and Projects

### Team Management

| Command | Description | Example |
|---------|-------------|---------|
| `team list` | List accessible teams | `apifox team list` |
| `team get` | View team details | `apifox team get <teamId>` |

### Project Management

| Command | Description | Example |
|---------|-------------|---------|
| `project list` | List all projects | `apifox project list` |
| `project get` | View project details | `apifox project get <projectId>` |
| `project create` | Create new project | `apifox project create --team <teamId> --name "New Project"` |

### Project Settings

| Command | Description | Example |
|---------|-------------|---------|
| `project settings get` | View project settings | `apifox project settings get --project <projectId>` |
| `project settings update` | Update project settings | `apifox project settings update --project <projectId> --file <path>` |

---

## Environments and Variables

### Environment Management

| Command | Description | Example |
|---------|-------------|---------|
| `environment list` | List environments | `apifox environment list --project <projectId>` |
| `environment get` | View environment details | `apifox environment get <envId> --project <projectId>` |
| `environment create` | Create environment | `apifox environment create <name> --project <projectId> --base-url <url>` |
| `environment update` | Update environment | `apifox environment update <envId> --project <projectId> --file <path>` |
| `environment delete` | Delete environment | `apifox environment delete <envId> --project <projectId>` |

### Variable Management

| Command | Description | Example |
|---------|-------------|---------|
| `variables list` | List variables | `apifox variables list --project <projectId> --scope global` |
| `variables get` | View variable value | `apifox variables get --project <projectId> --scope global --key <key>` |
| `variables set` | Set variable | `apifox variables set --project <projectId> --scope global --key <key> --value <value>` |
| `variables delete` | Delete variable | `apifox variables delete --project <projectId> --scope global --key <key>` |
| `variables import` | Import variables | `apifox variables import --project <projectId> --scope global --file <path>` |
| `variables export` | Export variables | `apifox variables export --project <projectId> --scope global --output <path>` |

---

## Interface Design Resources

### HTTP API Interfaces

| Command | Description | Example |
|---------|-------------|---------|
| `endpoint list` | List interfaces | `apifox endpoint list --project <projectId>` |
| `endpoint get` | View interface details | `apifox endpoint get <endpointId> --project <projectId>` |
| `endpoint create` | Create interface | `apifox endpoint create --project <projectId> --file ./endpoint.json` |
| `endpoint create` | Create interface in specific folder | `apifox endpoint create --project <projectId> --folder-id <folderId> --file ./endpoint.json` |
| `endpoint update` | Update interface | `apifox endpoint update <endpointId> --project <projectId> --file ./endpoint.json` |
| `endpoint delete` | Delete interface | `apifox endpoint delete <endpointId> --project <projectId>` |

**Important Notes:**
- The `endpoint list` output includes `moduleId` and `folderId` for each endpoint
- Use `folderId` in the JSON file or `--folder-id` CLI flag to place endpoints in specific folders
- Default `folderId` is 0 (root) if not specified
- To discover module IDs: `apifox endpoint list --project <projectId> --output json | jq '.[].moduleId'`

### Data Models

| Command | Description | Example |
|---------|-------------|---------|
| `schema list` | List data models | `apifox schema list --project <projectId>` |
| `schema get` | View data model details | `apifox schema get <schemaId> --project <projectId>` |
| `schema create` | Create data model | `apifox schema create --project <projectId> --file ./schema.json` |
| `schema update` | Update data model | `apifox schema update <schemaId> --project <projectId> --file ./schema.json` |
| `schema delete` | Delete data model | `apifox schema delete <schemaId> --project <projectId>` |

### Markdown Documents

| Command | Description | Example |
|---------|-------------|---------|
| `doc list` | List documents | `apifox doc list --project <projectId>` |
| `doc get` | View document details | `apifox doc get <docId> --project <projectId>` |
| `doc create` | Create document | `apifox doc create --project <projectId> --file ./doc.json` |
| `doc update` | Update document | `apifox doc update <docId> --project <projectId> --file ./doc.json` |
| `doc delete` | Delete document | `apifox doc delete <docId> --project <projectId>` |

### Resource Folders

| Command | Description | Example |
|---------|-------------|---------|
| `folder list` | List folders | `apifox folder list --project <projectId> --type endpoint` |
| `folder create` | Create folder | `apifox folder create --project <projectId> --type endpoint --name "New Folder"` |
| `folder move` | Move folder | `apifox folder move <folderId> --project <projectId> --type endpoint --parent <parentId>` |
| `folder update` | Update folder | `apifox folder update <folderId> --project <projectId> --type endpoint --name "New Name"` |
| `folder delete` | Delete folder | `apifox folder delete <folderId> --project <projectId> --type endpoint` |

`--type` supports: `endpoint`, `schema`, `test-scenario`, `response-component`, `security-scheme`, `test-suite`, `test-data`

### Mock Expectations

| Command | Description | Example |
|---------|-------------|---------|
| `mock list` | List Mock expectations | `apifox mock list --project <projectId> --http-api-id <endpointId>` |
| `mock get` | View Mock expectation details | `apifox mock get <mockId> --project <projectId>` |
| `mock create` | Create Mock expectation | `apifox mock create --project <projectId> --file ./mock.json` |
| `mock update` | Update Mock expectation | `apifox mock update <mockId> --project <projectId> --file ./mock.json` |
| `mock delete` | Delete Mock expectation | `apifox mock delete <mockId> --project <projectId>` |

### Common Parameters

| Command | Description | Example |
|---------|-------------|---------|
| `common-parameter list` | List common parameters | `apifox common-parameter list --project <projectId>` |
| `common-parameter get` | View common parameter details | `apifox common-parameter get <id> --project <projectId>` |
| `common-parameter create` | Create common parameter | `apifox common-parameter create --project <projectId> --file ./common-parameter.json` |
| `common-parameter update` | Update common parameter | `apifox common-parameter update <id> --project <projectId> --file ./common-parameter.json` |
| `common-parameter import` | Import common parameters | `apifox common-parameter import --project <projectId> --file ./common-parameters.json` |
| `common-parameter export` | Export common parameters | `apifox common-parameter export --project <projectId> --output ./common-parameters.json` |

### Response Components

| Command | Description | Example |
|---------|-------------|---------|
| `response-component list` | List response components | `apifox response-component list --project <projectId>` |
| `response-component get` | View response component details | `apifox response-component get <id> --project <projectId>` |
| `response-component create` | Create response component | `apifox response-component create --project <projectId> --file ./response-component.json` |
| `response-component update` | Update response component | `apifox response-component update <id> --project <projectId> --file ./response-component.json` |
| `response-component delete` | Delete response component | `apifox response-component delete <id> --project <projectId>` |

### Security Schemes

| Command | Description | Example |
|---------|-------------|---------|
| `security-scheme list` | List security schemes | `apifox security-scheme list --project <projectId>` |
| `security-scheme get` | View security scheme details | `apifox security-scheme get <id> --project <projectId>` |
| `security-scheme create` | Create security scheme | `apifox security-scheme create --project <projectId> --file ./scheme.json` |
| `security-scheme update` | Update security scheme | `apifox security-scheme update <id> --project <projectId> --file ./scheme.json` |
| `security-scheme delete` | Delete security scheme | `apifox security-scheme delete <id> --project <projectId>` |

---

## Automated Testing

### Test Cases

| Command | Description | Example |
|---------|-------------|---------|
| `test-case list` | List test cases | `apifox test-case list --project <projectId> --endpoint <endpointId>` |
| `test-case category` | List test case categories | `apifox test-case category --project <projectId>` |
| `test-case get` | View test case details | `apifox test-case get <caseId> --project <projectId>` |
| `test-case create` | Create test case | `apifox test-case create --project <projectId> --file ./case.json` |
| `test-case update` | Update test case | `apifox test-case update <caseId> --project <projectId> --file ./case.json` |
| `test-case delete` | Delete test case | `apifox test-case delete <caseId> --project <projectId>` |

### Scenario Cases

| Command | Description | Example |
|---------|-------------|---------|
| `test-scenario list` | List scenario cases | `apifox test-scenario list --project <projectId>` |
| `test-scenario get` | View scenario case details | `apifox test-scenario get <scenarioId> --project <projectId>` |
| `test-scenario create` | Create scenario case | `apifox test-scenario create --project <projectId> --file ./scenario.json` |
| `test-scenario update` | Update scenario case | `apifox test-scenario update <scenarioId> --project <projectId> --file ./scenario.json` |
| `test-scenario delete` | Delete scenario case | `apifox test-scenario delete <scenarioId> --project <projectId>` |
| `test-scenario run` | Run scenario case | `apifox test-scenario run <scenarioId> --project <projectId> --environment <envId>` |

### Test Suites

| Command | Description | Example |
|---------|-------------|---------|
| `test-suite list` | List test suites | `apifox test-suite list --project <projectId>` |
| `test-suite get` | View test suite details | `apifox test-suite get <suiteId> --project <projectId>` |
| `test-suite create` | Create test suite | `apifox test-suite create --project <projectId> --file ./suite.json` |
| `test-suite update` | Update test suite | `apifox test-suite update <suiteId> --project <projectId> --file ./suite.json` |
| `test-suite delete` | Delete test suite | `apifox test-suite delete <suiteId> --project <projectId>` |
| `test-suite run` | Run test suite | `apifox test-suite run <suiteId> --project <projectId> --environment <envId>` |

### Test Data

| Command | Description | Example |
|---------|-------------|---------|
| `test-data list` | List test datasets | `apifox test-data list --project <projectId>` |
| `test-data get` | View test data details | `apifox test-data get <dataId> --project <projectId>` |
| `test-data create` | Create test dataset | `apifox test-data create --project <projectId> --file ./test-data.json` |
| `test-data update` | Update test dataset | `apifox test-data update <dataId> --project <projectId> --file ./test-data.json` |
| `test-data delete` | Delete test dataset | `apifox test-data delete <dataId> --project <projectId>` |

### Test Reports

| Command | Description | Example |
|---------|-------------|---------|
| `test-report list` | List test reports | `apifox test-report list --project <projectId>` |
| `test-report get` | View test report details | `apifox test-report get <reportId> --project <projectId>` |
| `test-report download` | Download test report | `apifox test-report download <reportId> --project <projectId> --format json --output ./report.json` |
| `test-report delete` | Delete test report | `apifox test-report delete <reportId> --project <projectId>` |

### Runner

| Command | Description | Example |
|---------|-------------|---------|
| `runner list` | List Runners | `apifox runner list --project <projectId>` |
| `runner get` | View Runner details | `apifox runner get <runnerId> --project <projectId>` |
| `runner create` | Create Runner | `apifox runner create --team <teamId> --name <name> --runner-type <type> --server-type <type>` |
| `runner check` | Check Runner health | `apifox runner check <runnerId> --team <teamId>` |
| `runner delete` | Delete Runner | `apifox runner delete <runnerId> --project <projectId>` |

### Scheduled Tasks

| Command | Description | Example |
|---------|-------------|---------|
| `scheduled-task list` | List scheduled tasks | `apifox scheduled-task list --project <projectId>` |
| `scheduled-task get` | View scheduled task details | `apifox scheduled-task get <taskId> --project <projectId>` |
| `scheduled-task create` | Create scheduled task | `apifox scheduled-task create --project <projectId> --file ./scheduled-task.json` |
| `scheduled-task update` | Update scheduled task | `apifox scheduled-task update <taskId> --project <projectId> --file ./scheduled-task.json` |
| `scheduled-task delete` | Delete scheduled task | `apifox scheduled-task delete <taskId> --project <projectId>` |
| `scheduled-task run` | Manually trigger scheduled task | `apifox scheduled-task run <taskId> --project <projectId>` |

---

## Core Run Command

```bash
apifox run [options]
```

### Common Parameters

| Parameter | Description |
|-----------|-------------|
| `--access-token <token>` | Set authentication token |
| `-t, --test-scenario <id>` | Specify scenario case ID |
| `-f, --test-scenario-folder <id>` | Specify scenario folder ID |
| `--test-suite <id>` | Specify test suite ID |
| `--project <id>` | Project ID |
| `--branch <branchName>` | Specify branch |
| `-e, --environment <id>` | Environment ID |
| `-r, --reporters [reporters]` | Report type (cli, html, json, junit) |
| `-n, --iteration-count <n>` | Iteration count |
| `-d, --iteration-data <path>` | Iteration data file |
| `--on-error <behavior>` | Error handling (ignore, continue, end) |
| `--global-var <key=value>` | Set global variable |
| `--env-var <key=value>` | Set environment variable |
| `--upload-report` | Upload test report |

### Examples

```bash
# Run scenario case
apifox run --access-token <token> -t 637132 -e 358171 -r cli,html

# Run test suite
apifox run --access-token <token> --test-suite 123 -e 358171 -r cli,html

# Run local exported file
apifox run ./scenario.apifox-cli.json -r cli,html
```

---

## Import/Export

### Import Project Data

```bash
apifox import --project <projectId> --format <format> --file <path>
```

Supported formats: `openapi`, `postman`, `har`, `insomnia`, `jmeter`, `wsdl`, `yapi`, `rap2`, `apidoc`, `hoppscotch`, `markdown`, `jsonschema`, `apifox`

### Export Project Data

```bash
apifox export --project <projectId> --format <format> --output <path>
```

Supported formats: `openapi`, `markdown`, `html`, `postman`, `apifox`

**Additional options:**
- `--scope <scope>` - Export scope: `all`, `apis`, `tags`, `folders`
- `--api-ids <ids>` - Comma-separated API IDs (for `apis`/`folders` scope)
- `--folder-ids <ids>` - Comma-separated folder IDs (for `apis`/`folders` scope)
- `--include-tags <tags>` - Include tags (for `tags` scope)
- `--exclude-tags <tags>` - Exclude tags
- `--oas-version <version>` - OpenAPI version (2.0, 3.0, 3.1)
- `--environment-ids <ids>` - Environment IDs to include
- `--include-api-cases` - Include API test cases (default: true)
- `--no-include-api-cases` - Exclude API test cases

### Auto Import Settings

| Command | Description | Example |
|---------|-------------|---------|
| `import auto-import list` | List auto import settings | `apifox import auto-import list --project <projectId>` |
| `import auto-import create` | Create auto import setting | `apifox import auto-import create --project <projectId> --file ./auto-import.json` |
| `import auto-import get` | View auto import setting | `apifox import auto-import get <settingId> --project <projectId>` |
| `import auto-import delete` | Delete auto import setting | `apifox import auto-import delete <settingId> --project <projectId>` |

### OAS Export Settings

| Command | Description | Example |
|---------|-------------|---------|
| `export settings list` | List export settings | `apifox export settings list --project <projectId>` |
| `export settings create` | Create export setting | `apifox export settings create --project <projectId> --file ./export-setting.json` |
| `export settings get` | View export setting | `apifox export settings get <settingId> --project <projectId>` |
| `export settings update` | Update export setting | `apifox export settings update <settingId> --project <projectId> --file ./export-setting.json` |
| `export settings delete` | Delete export setting | `apifox export settings delete <settingId> --project <projectId>` |

---

## Documentation Sharing

### Documentation Sites

| Command | Description | Example |
|---------|-------------|---------|
| `docs-site list` | List documentation sites | `apifox docs-site list --project <projectId>` |
| `docs-site get` | View documentation site details | `apifox docs-site get <siteId> --project <projectId>` |
| `docs-site create` | Create documentation site | `apifox docs-site create --project <projectId> --file ./docs-site.json` |
| `docs-site update` | Update documentation site | `apifox docs-site update <siteId> --project <projectId> --file ./docs-site.json` |
| `docs-site delete` | Delete documentation site | `apifox docs-site delete <siteId> --project <projectId>` |

### Online Documents

| Command | Description | Example |
|---------|-------------|---------|
| `shared-doc list` | List online documents | `apifox shared-doc list --project <projectId>` |
| `shared-doc get` | View online document details | `apifox shared-doc get <docId> --project <projectId>` |
| `shared-doc create` | Create online document | `apifox shared-doc create --project <projectId> --file ./shared-doc.json` |
| `shared-doc update` | Update online document | `apifox shared-doc update <docId> --project <projectId> --file ./shared-doc.json` |
| `shared-doc delete` | Delete online document | `apifox shared-doc delete <docId> --project <projectId>` |

---

## Branch Management

### Iteration Branches

| Command | Description | Example |
|---------|-------------|---------|
| `branch list --type sprint` | List iteration branches | `apifox branch list --project <projectId> --type sprint` |
| `branch get --type sprint` | View iteration branch details | `apifox branch get <branchName> --project <projectId> --type sprint` |
| `branch create --type sprint` | Create iteration branch | `apifox branch create --project <projectId> --type sprint --name "New Branch" --from main` |
| `branch update --type sprint` | Update iteration branch | `apifox branch update <branchName> --project <projectId> --type sprint --name NewName` |
| `branch merge` | Merge branch | `apifox branch merge --project <projectId> --from <source> --to <target> --endpoint-ids <ids>` |
| `branch pick-to` | Import resources to target branch | `apifox branch pick-to --project <projectId> --from <source> --to <target> --endpoint-ids <ids>` |
| `branch archive --type sprint` | Archive iteration branch | `apifox branch archive <branchName> --project <projectId> --type sprint` |
| `branch delete --type sprint` | Delete iteration branch | `apifox branch delete <branchName> --project <projectId> --type sprint` |

### AI Branches

| Command | Description | Example |
|---------|-------------|---------|
| `branch list --type ai` | List AI branches | `apifox branch list --project <projectId> --type ai` |
| `branch create --type ai` | Create AI branch | `apifox branch create --project <projectId> --type ai --name "ai/xxx" --from main` |
| `branch update --type ai` | Update AI branch | `apifox branch update <branchName> --project <projectId> --type ai --name <newName>` |
| `branch archive --type ai` | Archive AI branch | `apifox branch archive <branchName> --project <projectId> --type ai` |
| `branch delete --type ai` | Delete AI branch | `apifox branch delete <branchName> --project <projectId> --type ai` |

### Merge Requests

| Command | Description | Example |
|---------|-------------|---------|
| `merge-request preview` | Preview merge diff | `apifox merge-request preview --project <projectId> --from <source> --to <target>` |
| `merge-request list` | List merge requests | `apifox merge-request list --project <projectId> --to <target>` |
| `merge-request get` | View merge request details | `apifox merge-request get <id> --project <projectId> --to <target>` |
| `merge-request create` | Create merge request | `apifox merge-request create --project <projectId> --to <target> --from <source> --reviewer-ids <ids>` |
| `merge-request update` | Update merge request | `apifox merge-request update <id> --project <projectId> --to <target> --file ./merge-request.json` |
| `merge-request approve` | Approve merge request | `apifox merge-request approve <id> --project <projectId> --to <target> --file ./approve.json` |
| `merge-request reject` | Reject merge request | `apifox merge-request reject <id> --project <projectId> --to <target>` |
| `merge-request delete` | Delete merge request | `apifox merge-request delete <id> --project <projectId> --to <target>` |