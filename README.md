# Apifox Manager Skill

Apifox API documentation management and automated testing skill. Manage Apifox projects comprehensively through the CLI.

## Features

- **Interface Management**: Create, update, delete HTTP API interfaces
- **Data Models**: Manage data model definitions in projects
- **Automated Testing**: Create and run test cases, scenario cases, test suites
- **Environment Configuration**: Manage test environments and variables
- **Data Import/Export**: Support OpenAPI, Postman, HAR, and other formats
- **Branch Collaboration**: Manage iteration branches, AI branches, and merge requests
- **Mock Services**: Configure interface Mock expectations

## Requirements

- Node.js >= 16
- Apifox CLI (`npm install -g apifox-cli`)
- Apifox API Access Token

## Quick Start

### 1. Get API Access Token

1. Login to Apifox Web: https://app.apifox.com
2. Click avatar → Account Settings → API Access Tokens
3. Click "New", enter token name, select expiration
4. Copy and save the token (displayed only once)

### 2. Login to Apifox CLI

```bash
apifox login --with-token <your-api-access-token>
```

### 3. Get Project ID

1. Open project in Apifox
2. Left sidebar → Project Settings → Basic Settings
3. Find "Project ID" in basic information

### 4. Configure Project (Optional)

```bash
echo '{"projectId": "<your-project-id>"}' > .apifox/settings.json
```

## Usage

### Check Environment

Run the setup check script:

```bash
bash scripts/check-apifox-setup.sh
```

### Common Operations

#### Create Interface

```bash
# View interface creation JSON Schema
apifox cli-schema get endpoint-create

# Create interface
apifox endpoint create --project <projectId> --file ./endpoint.json
```

#### Run Tests

```bash
# Run scenario case
apifox test-scenario run <scenarioId> --project <projectId> --environment <envId>

# Run with report
apifox run -t <scenarioId> -e <envId> -r cli,html --upload-report
```

#### Import/Export

```bash
# Import OpenAPI
apifox import --project <projectId> --format openapi --file ./openapi.json

# Export as Markdown
apifox export --project <projectId> --format markdown --output ./api-docs.md
```

## Documentation

- [CLI Commands Reference](references/cli-commands.md): Detailed reference for all CLI commands
- [Common Workflows](references/workflows.md): Common operation workflows and examples
- [Best Practices](references/BEST_PRACTICES.md): Lessons learned from real-world usage and common pitfalls to avoid

## Project Structure

```
apifox-manager/
├── SKILL.md                    # Main skill file
├── README.md                   # This file
├── references/
│   ├── cli-commands.md         # CLI commands reference
│   ├── workflows.md            # Common workflows
│   └── BEST_PRACTICES.md       # Lessons learned and best practices
└── scripts/
    └── check-apifox-setup.sh   # Environment check script
```

## Important Notes

1. **Pre-Operation Confirmation**: Inform user and get confirmation before any modification operation
2. **Schema Validation**: Use `cli-schema validate` to validate JSON files before creating complex resources
3. **Branch Protection**: Main branches are protected by default, modifications require merge requests
4. **Data Backup**: Export project data before important operations

## License

MIT License