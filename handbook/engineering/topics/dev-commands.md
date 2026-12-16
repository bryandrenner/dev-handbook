# Dev commands

This standard defines the commands that every repo provides to its contributors, so that a command's name means the same thing in every repo, whatever its languages, runtimes, and tools. Consistent names matter most in monorepos that mix several of them.

The standard defines what each command does and when to use it. How a particular task runner implements the commands belongs in that runner's [technology docs](../technologies/).

## Concepts

### Canonical commands and equivalents

Tool ecosystems use different names for the same operation. This standard defines **canonical** commands, named to be intuitive in any language or runtime. Each canonical command maps to an **equivalent** in a given tool. For example, canonical `fetch-deps` maps to commands like `npm install`, `dotnet restore`, `uv sync`, `cargo fetch`, `tofu init -backend=false`, and `go mod download`.

### Scopes

Every command has a **scope**, which is what it can meaningfully run against.

| Scope | Runs against | Examples |
| --- | --- | --- |
| repo-global | The repo as a whole, independent of any project. It takes no project. | Checking the workstation, validating Markdown or root-level config files |
| one-project | Exactly one project, which it requires. It can't run against every project or against the repo root. | Publishing, provisioning, deploying |
| global-or-project | Without a project, the repo root's own files and every project. With a project, that project alone. | A syntax check that applies to root-level files and to each project's files |

The scopes in the command specs are typical. In a complex repo, where working on one project doesn't need the whole repo set up, a repo-global command MAY become global-or-project, so that it can set up or check only what one project needs. For example, `prep-secrets` could restore only the secrets that one project reads.

### Objects

Most command names pair a verb with an **object**, which works like a namespace: the commands for an object set it up, check it, and tear it down. Objects are listed in typical setup order. Setting up an object SHOULD depend only on the objects before it.

1. **workstation:** the contributor's machine and its prerequisite tools
2. **deps:** fetched dependencies
3. **configs:** nonsensitive local config files
4. **secrets:** sensitive local secrets files
5. **host:** the wiring between the machine and the cloned repo, such as trusted dev certificates, local URLs, and links with global tools
6. **session:** the sessions of local dev tools, such as a running Podman machine or a signed-in AWS CLI
7. **db:** a local database
8. **infra:** a project's provisioned infrastructure in a deploy env. A repo of only infrastructure MAY [drop this object](#implied-objects).
9. **deploy-env:** a deployed instance of the system, such as Dev, Staging, or Prod

Some commands, such as `start`, `clean`, and `nuke`, have no object. Others can drop theirs where context makes it obvious, as [Implied objects](#implied-objects) describes.

### Implied objects

An object tells apart the commands that share a verb. Where a repo's purpose already makes the object obvious, naming it adds only noise and typing, so the repo MAY drop it. For example, a repo of only infrastructure MAY name `preview-infra`, `provision-infra`, and `destroy-infra` as `preview`, `provision`, and `destroy`.

A repo MAY drop an object only when all of these hold:

- The repo's purpose makes the object obvious, such as a repo that holds only infrastructure. A single project can't drop an object in a repo whose purpose doesn't imply it.
- The bare verb isn't a canonical command, such as `check`, `prep`, `test`, or `deploy`.
- No other command in the repo gives the bare verb another meaning. Where one would, that command names its own object instead. For example, `deploy` also provisions infrastructure where AWS CDK, Pulumi, or the Serverless Framework runs it, so an infrastructure repo that includes an app to test or demonstrate its infrastructure names the app's command `deploy-app`.
- The repo drops the object from all of that object's commands, not only some of them.

A command with a dropped object keeps everything else that its spec says, including its scope, what it runs, its CI variant, and the [behavior](#behavior) rules for its verb.

### Verbs

Most verbs mean only what their command's description says. These have meanings that hold across objects:

- **check:** validate without changing anything. Bare `check` is static analysis: syntax checks, type checks, and linting. `check-<object>` validates just that object, such as `check-session` or `check-syntax`.
- **test:** run automated tests. Tests never overlap with checks.
- **verify:** run both checks and tests.
- **prep:** make sure an object and the objects it depends on are set up. Prepping validates, restores what's missing, and stops when the contributor needs to take action.
- **show:** report, changing nothing.
- **delete**, **drop**, **destroy**, **clean**, and **nuke** are destructive. No other verb destroys anything.

### Direct invocation

Any command can be run directly. Each command's **direct** level says whether that's the best workflow:

- **intended:** contributors run it directly, as part of their usual workflows.
- **focused:** contributors usually run a broader command instead, but running this one directly makes sense for a narrowly focused feedback loop, typically against one project. For example, while fixing a unit test, `unit-test` against the project gives faster feedback than `test`, which runs every fast suite.
- **discouraged:** it exists mainly for other commands to run. Running it directly likely means running an overly granular step, where a broader command is the better workflow, such as `check` rather than `typecheck`.

A command whose direct level isn't `intended` has an `indirectReason`, which names the better workflow. A task runner SHOULD hide `discouraged` commands from its default listing.

### CI variants

Some commands have a **CI variant**, which is how they behave when the `CI` environment variable equals `true`. Typically, a CI variant is stricter or more thorough, or never changes a lockfile.

### Deploy environment selection

Commands that act on a deploy env. act on the selected one, which is:

1. the `DEPLOY_ENV` environment variable, if it's set
2. otherwise, `DEPLOY_ENV` in the Git-ignored `.env` file at the repo root, a local config that `select-deploy-env` writes

To act on another deploy env. for one command, set the environment variable inline, such as `DEPLOY_ENV=staging`. In CI, the environment variable is the only source, and commands MUST NOT fall back to a default.

### Behavior

- Commands SHOULD be idempotent and convergent: safe to rerun, and quick when there's nothing to do.
- Commands SHOULD change nothing beyond what their names say. `check`, `check-*`, `show-*`, `preview`, `preview-*`, `audit-deps`, `test`, and `verify` MUST NOT change tracked files or any object's setup.
- Only commands named with a destructive verb MAY destroy data or resources.
- `clean` and `nuke` MUST NOT delete local config or secrets files, which can hold values that a contributor can't regenerate.
- A `prep-*` command MUST stop when it needs the contributor to take action, such as filling in a secret, and say what to do.
- When a command needs an upstream object's setup, it SHOULD fail fast if that setup is missing, naming the `prep-*` command that fixes it, rather than doing the setup itself. Typically, it runs that object's `check-*` first.
- A failure SHOULD name its cause, and the command that fixes it, if there is one.
- A command that runs as another command's prerequisite SHOULD print nothing when it finds nothing wrong.
- A command that changes a deployed instance or its configuration MUST ask the contributor to confirm which deploy env. it's about to change, unless `CI` equals `true`.
- Canonical commands SHOULD NOT be defined in a package manifest's scripts, such as `scripts` in `package.json`, which couples them to one package manager. Those scripts SHOULD hold only the package manager's lifecycle hooks, such as `prepare`.

### CI

- When the `CI` environment variable equals `true`, commands MUST NOT prompt, and a command with a CI variant MUST behave as its `ciVariant` describes.
- Running `verify` with `CI` set to `true`, or `full-verify` where the repo provides it, SHOULD reproduce what the CI pipeline verifies, so that contributors can run it before pushing.

## Command specs

### Reading the specs

Each command is specified as YAML, with these fields:

```yaml
example-command:
  desc: What the command does.
  examples: Concrete things it does in a particular repo. # optional
  scope: repo-global | one-project | global-or-project
  direct: intended | focused | discouraged
  indirectReason: The better workflow. # required unless direct is intended
  runs: [other-command] # optional: canonical commands it runs first, in order
  ciVariant: How it behaves differently when CI equals true. # optional
  equivalents: # optional
    tool-key: the tool's own command that does the same
  ciEquivalents: # optional: only where the CI variant maps to a different command
    tool-key: the tool's command for the CI variant
```

A command that runs others gets their CI variants too.

### Setup

```yaml
prep:
  desc: Prep everything a contributor needs to work, by running each object's prep command in setup order. Habitually run it after cloning, after switching commits, and at the start of each development session.
  scope: global-or-project # given a project, it also preps the repo-global objects that the project depends on
  direct: intended
  runs:
    [prep-deps, prep-configs, prep-secrets, prep-host, prep-session, prep-db]
```

### Workstation

```yaml
check-workstation:
  desc: Validate that the workstation has the prerequisite tools, at the versions that the repo pins.
  examples: The task runner is installed and trusts the repo's config, and tools that it doesn't install, such as Podman, are present.
  scope: repo-global
  direct: discouraged
  indirectReason: Run prep-deps or prep, which check the workstation before fetching dependencies.
  equivalents:
    npm: npm doctor
    pnpm: pnpm doctor
    aws-cdk: cdk doctor
```

### Dependencies

```yaml
prep-deps:
  desc: Check the workstation, then fetch dependencies.
  scope: global-or-project
  direct: intended
  runs: [check-workstation, fetch-deps]

fetch-deps:
  desc: Fetch dependencies, updating any lockfile that no longer matches its manifest.
  scope: global-or-project
  direct: discouraged
  indirectReason: Run prep-deps, which checks the workstation first, so that a missing or wrong tool fails fast, with a clear fix.
  ciVariant: Fetches exactly what the lockfiles record, and fails if a lockfile no longer matches its manifest.
  equivalents:
    npm: npm install
    pnpm: pnpm install
    yarn: yarn install
    dotnet: dotnet restore
    pip: pip install -r requirements.txt
    uv: uv sync
    bundler: bundle install
    go: go mod download
    cargo: cargo fetch
    opentofu: tofu init -backend=false
    pulumi: pulumi install
  ciEquivalents:
    npm: npm ci
    pnpm: pnpm install --frozen-lockfile
    yarn: yarn install --immutable
    dotnet: dotnet restore --locked-mode
    uv: uv sync --locked
    bundler: BUNDLE_FROZEN=true bundle install
    cargo: cargo fetch --locked
    opentofu: tofu init -backend=false -lockfile=readonly

check-deps:
  desc: Quickly check that dependencies have been fetched, without checking whether they match the manifests or lockfiles.
  examples: Check that node_modules, .venv, or OpenTofu's .terraform folder exists.
  scope: global-or-project
  direct: discouraged
  indirectReason: Commands that use the dependencies run it first, and prep-deps fetches anything that's missing.

check-lockfiles:
  desc: Validate that the lockfiles match the dependency manifests.
  scope: global-or-project
  direct: discouraged
  indirectReason: Run verify, which runs it if it's fast. If it isn't, verify with CI set to true, or full-verify, runs it.
  equivalents:
    uv: uv lock --check
    go: go mod tidy -diff

show-outdated-deps:
  desc: List dependencies that have newer versions, changing nothing.
  scope: global-or-project
  direct: intended
  equivalents:
    npm: npm outdated
    pnpm: pnpm outdated
    dotnet: dotnet list package --outdated
    pip: pip list --outdated
    uv: uv tree --outdated
    bundler: bundle outdated
    go: go list -u -m all
    cargo: cargo outdated

audit-deps:
  desc: Report dependencies that have known vulnerabilities, changing nothing.
  scope: global-or-project
  direct: intended
  equivalents:
    npm: npm audit
    pnpm: pnpm audit
    yarn: yarn npm audit
    dotnet: dotnet list package --vulnerable --include-transitive
    pip: pip-audit
    bundler: bundle-audit check --update
    go: govulncheck ./...
    cargo: cargo audit

upgrade-deps:
  desc: Upgrade dependencies to the newest versions that their manifests allow, and update the lockfiles.
  scope: global-or-project
  direct: intended
  equivalents: # dotnet has no command that stays within the allowed versions
    npm: npm update
    pnpm: pnpm update
    pip: pip install --upgrade -r requirements.txt
    uv: uv lock --upgrade
    bundler: bundle update
    go: go get -u ./...
    cargo: cargo update
    opentofu: tofu init -backend=false -upgrade

delete-deps:
  desc: Delete fetched dependencies.
  scope: global-or-project
  direct: discouraged
  indirectReason: Run nuke, which also deletes the caches and output built from the dependencies.
  equivalents:
    npm: rm -rf node_modules
    pnpm: rm -rf node_modules
    uv: rm -rf .venv
    opentofu: rm -rf .terraform
```

### Configs

```yaml
init-configs:
  desc: Create any missing local config files from their checked-in examples.
  examples: Copy example.env to .env.
  scope: repo-global
  direct: discouraged
  indirectReason: Run prep-configs, which also checks the restored files, and says what to fill in.
  ciVariant: Does nothing, since CI provides config values itself, typically as environment variables.

check-configs:
  desc: Validate that each local config file exists, parses, and holds valid values.
  scope: repo-global
  direct: discouraged
  indirectReason: Run prep-configs, which restores any missing files before checking them all.
  ciVariant: Validates the config values that CI provides, typically as environment variables, instead of the local files.

prep-configs:
  desc: Restore any missing local config files, then check them all, stopping to say what to fill in.
  scope: repo-global
  direct: intended
  runs: [init-configs, check-configs]
```

### Secrets

Secrets that vary by deploy env. are restored and checked for the [selected deploy env.](#deploy-environment-selection)

```yaml
init-secrets:
  desc: Create any missing local secrets files from their checked-in examples, encrypting them if the repo encrypts secrets.
  examples: Copy an example secrets file, then encrypt it with SOPS.
  scope: repo-global
  direct: discouraged
  indirectReason: Run prep-secrets, which also checks the restored files, and says what to fill in.
  ciVariant: Does nothing, since CI provides secrets itself, typically as environment variables.

check-secrets:
  desc: Validate that each local secrets file exists, decrypts, and holds no placeholder values.
  scope: repo-global
  direct: discouraged
  indirectReason: Run prep-secrets, which restores any missing files before checking them all.
  ciVariant: Validates the secrets that CI provides, typically as environment variables, instead of the local files.

prep-secrets:
  desc: Restore any missing local secrets files, then check them all, stopping to say what to fill in.
  scope: repo-global
  direct: intended
  runs: [init-secrets, check-secrets]
```

### Host

```yaml
link-host:
  desc: Wire up the repo with machine-level tools.
  examples: Trust a dev certificate, register local URLs, or link the repo with global tools.
  scope: repo-global
  direct: discouraged
  indirectReason: Run prep-host, which links only what's missing.
  equivalents:
    dotnet: dotnet dev-certs https --trust

check-host:
  desc: Validate that the repo is wired up with machine-level tools.
  scope: repo-global
  direct: discouraged
  indirectReason: Run prep-host, which also links anything that's missing.
  equivalents:
    dotnet: dotnet dev-certs https --check --trust

prep-host:
  desc: Check the host's wiring, and link anything that's missing.
  scope: repo-global
  direct: intended
```

### Session

```yaml
start-session:
  desc: Bring up, or sign into, the local dev tools' sessions.
  examples: Start the Podman machine, or sign in to the AWS CLI.
  scope: global-or-project
  direct: discouraged
  indirectReason: Run prep-session, which starts only the sessions that aren't up.
  equivalents:
    pulumi: pulumi login
    serverless: serverless login

check-session:
  desc: Validate that the local dev tools' sessions are up and signed in.
  scope: global-or-project
  direct: discouraged
  indirectReason: Run prep-session, which also starts any sessions that aren't up.
  equivalents:
    pulumi: pulumi whoami

prep-session:
  desc: Check the local dev tools' sessions, and start any that aren't up.
  scope: global-or-project
  direct: intended
  ciVariant: Only checks the sessions, since the pipeline provides them.

stop-session:
  desc: Bring down, or sign out of, the local dev tools' sessions.
  examples: Stop supporting services and the Podman machine, or sign out of CLIs.
  scope: global-or-project
  direct: intended
  equivalents:
    pulumi: pulumi logout
```

### Database

```yaml
create-db:
  desc: Create the local database if it doesn't exist, without a schema.
  scope: global-or-project
  direct: discouraged
  indirectReason: Run prep-db, which also migrates and seeds the database.
  runs: [check-deps]
  equivalents:
    rails: bin/rails db:create
    sqlx: sqlx database create
    postgres: createdb <name> # fails if the database exists

migrate-db:
  desc: Apply pending schema migrations to the local database, keeping its data.
  scope: global-or-project
  direct: discouraged
  indirectReason: Run prep-db, which creates the database first if it's missing, and seeds it after migrating.
  runs: [check-deps]
  equivalents:
    dotnet: dotnet ef database update
    prisma: prisma migrate deploy
    drizzle: drizzle-kit migrate
    django: python manage.py migrate
    alembic: alembic upgrade head
    rails: bin/rails db:migrate
    goose: goose up
    golang-migrate: migrate -path <dir> -database <url> up
    sqlx: sqlx migrate run
    diesel: diesel migration run

seed-db:
  desc: Load development seed data into the local database, upserting so that reruns don't duplicate it.
  scope: global-or-project
  direct: discouraged
  indirectReason: Run prep-db, which brings the schema up to date before seeding. Seeds upsert, so rerunning prep-db reapplies them.
  runs: [check-deps]
  equivalents:
    prisma: prisma db seed
    django: python manage.py loaddata <fixture>
    rails: bin/rails db:seed

drop-db:
  desc: Delete the local database.
  scope: global-or-project
  direct: intended
  runs: [check-deps]
  equivalents:
    dotnet: dotnet ef database drop
    rails: bin/rails db:drop
    sqlx: sqlx database drop
    postgres: dropdb --if-exists <name>

prep-db:
  desc: Bring the local database up to date by creating, migrating, then seeding it.
  scope: global-or-project
  direct: intended
  runs: [create-db, migrate-db, seed-db]
  equivalents:
    dotnet: dotnet ef database update # seeds only through UseSeeding, in EF Core 9 or later
    rails: bin/rails db:prepare # seeds only when it creates the database
    sqlx: sqlx database setup # doesn't seed
    diesel: diesel database setup # doesn't seed
```

### Infra

A repo of only infrastructure MAY name these commands `preview`, `provision`, and `destroy`, as [Implied objects](#implied-objects) describes.

```yaml
preview-infra:
  desc: Show the changes that provision-infra would make to the project's infrastructure in the selected deploy env., without making them.
  scope: one-project
  direct: intended
  runs: [check-deps, check-deploy-env]
  equivalents:
    opentofu: tofu plan
    pulumi: pulumi preview
    aws-cdk: cdk diff

provision-infra:
  desc: Create or update the project's infrastructure in the selected deploy env., after showing the changes and asking for confirmation.
  scope: one-project
  direct: intended
  runs: [check-deps, check-deploy-env]
  ciVariant: Applies the changes without asking for confirmation.
  equivalents:
    opentofu: tofu apply
    pulumi: pulumi up
    aws-cdk: cdk deploy
  ciEquivalents:
    opentofu: tofu apply -auto-approve -input=false
    pulumi: pulumi up --yes
    aws-cdk: cdk deploy --require-approval never

destroy-infra:
  desc: Destroy the project's infrastructure in the selected deploy env., after asking for confirmation.
  scope: one-project
  direct: intended
  runs: [check-deps, check-deploy-env]
  ciVariant: Destroys without asking for confirmation.
  equivalents:
    opentofu: tofu destroy
    pulumi: pulumi destroy
    aws-cdk: cdk destroy
    serverless: serverless remove
  ciEquivalents:
    opentofu: tofu destroy -auto-approve -input=false
    pulumi: pulumi destroy --yes
    aws-cdk: cdk destroy --force
```

### Deploy environments

```yaml
select-deploy-env:
  desc: Select the named deploy env. for commands to act on, by writing DEPLOY_ENV to the .env file. It fails if the repo doesn't define that deploy env.
  scope: repo-global
  direct: intended
  equivalents:
    opentofu: tofu workspace select <name>
    pulumi: pulumi stack select <name>

show-deploy-env:
  desc: Show the selected deploy env., and where the selection comes from.
  scope: repo-global
  direct: intended
  equivalents:
    opentofu: tofu workspace show
    pulumi: pulumi stack --show-name

check-deploy-env:
  desc: Validate that a deploy env. is selected, and that the repo defines it.
  scope: repo-global
  direct: discouraged
  indirectReason: Run show-deploy-env, which also says where the selection comes from.
  ciVariant: Accepts the selection only from the DEPLOY_ENV environment variable
```

### Dev loop

```yaml
start:
  desc: Start apps and services, reloading them when files change, where the project supports it. Without a project, start the whole system.
  scope: global-or-project
  direct: intended
  runs: [check-deps, check-host, check-session]
  equivalents:
    npm: npm start
    pnpm: pnpm start
    yarn: yarn start
    dotnet: dotnet watch
    go: go run .
    cargo: cargo run

debug:
  desc: Start an app or service with a debugger attached, or ready to attach. If that's impossible from a shell, exit nonzero and say how to debug it instead, such as which editor launch configuration to use.
  scope: one-project
  direct: intended
  runs: [check-deps, check-host, check-session]

format:
  desc: Format all auto-formattable files.
  scope: repo-global
  direct: discouraged
  indirectReason: Editors format files on save, and a pre-commit hook formats the files that a commit changes.
  runs: [check-deps]
  equivalents:
    dotnet: dotnet format
    go: go fmt ./...
    cargo: cargo fmt
    opentofu: tofu fmt -recursive
```

### Verification

Long-running steps, typically integration and e2e tests, and `check-lockfiles` where it's slow, run in CI but not, by default, while developing. How a repo includes them depends on what its task orchestrator supports:

- If it can vary a command's prerequisites by whether `CI` equals `true`, then `test`'s CI variant runs the long-running test suites, and `verify`'s runs those and `check-lockfiles`.
- Otherwise, the repo provides `full-test` and `full-verify` to run them, while `test` and `verify` never do.

Which steps are long-running varies by repo. `smoke-test` runs against a deploy env., so none of these commands runs it.

```yaml
check:
  desc: Run all syntax checks, type checks, and linting.
  scope: global-or-project
  direct: intended
  runs: [check-syntax, typecheck, lint] # or a build, where the compiler is what checks
  ciVariant: Also applies stricter checks that would be intrusive while developing, such as failing on warnings, or on unused imports and variables.
  equivalents:
    dotnet: dotnet build
    go: go vet ./...
    cargo: cargo clippy
    opentofu: tofu validate
  ciEquivalents:
    dotnet: dotnet build -p:TreatWarningsAsErrors=true
    cargo: cargo clippy -- -D warnings

check-syntax:
  desc: Validate that files parse, regardless of their formatting.
  scope: global-or-project
  direct: discouraged
  indirectReason: Run check, which runs syntax checks along with type checks and linting.
  runs: [check-deps]

typecheck:
  desc: Run type-aware syntax checks.
  scope: global-or-project
  direct: discouraged
  indirectReason: Run check, which runs type checks along with syntax checks and linting.
  runs: [check-deps]

lint:
  desc: Run linters.
  scope: global-or-project
  direct: discouraged
  indirectReason: Run check, which runs linting along with syntax checks and type checks.
  runs: [check-deps]

test:
  desc: Run the fast automated test suites.
  scope: global-or-project
  direct: intended
  runs: [unit-test, component-test] # the fast suites, typically
  ciVariant: Also runs the long-running suites, where the task orchestrator can vary a command's prerequisites by CI. Otherwise, full-test runs them.
  equivalents:
    npm: npm test
    pnpm: pnpm test
    yarn: yarn test
    dotnet: dotnet test
    go: go test -short ./...
    cargo: cargo test
    opentofu: tofu test
  ciEquivalents:
    go: go test ./...

full-test: # only where the task orchestrator can't vary test's prerequisites by CI
  desc: Run all automated test suites, including the long-running ones.
  scope: global-or-project
  direct: intended
  runs: [test, integration-test, e2e-test] # the long-running suites, typically
  equivalents:
    go: go test ./...

unit-test:
  desc: Run unit tests, which target individual functions or classes.
  scope: global-or-project
  direct: focused
  indirectReason: Run test, which runs every fast suite. While iterating on a project's unit tests, run unit-test against that project.
  runs: [check-deps]

component-test:
  desc: Run component tests, which target interconnected units, with their boundaries mocked or replaced by in-memory stand-ins.
  scope: global-or-project
  direct: focused
  indirectReason: Run test, which runs every fast suite. While iterating on a project's component tests, run component-test against that project.
  runs: [check-deps]
  equivalents:
    cypress: cypress run --component

integration-test:
  desc: Run integration tests, which target the implementation with real connections to external systems, such as databases, mail servers, or other hosts.
  scope: global-or-project
  direct: focused
  indirectReason: Before pushing, run verify with CI set to true, or full-verify, which run every suite. While iterating on a project's integration tests, run integration-test against that project.
  runs: [check-deps, check-session]

e2e-test:
  desc: Run end-to-end tests, which exercise user journeys through the whole running system, typically in a browser.
  scope: global-or-project
  direct: focused
  indirectReason: Before pushing, run verify with CI set to true, or full-verify, which run every suite. While iterating on a project's end-to-end tests, run e2e-test against that project.
  runs: [check-deps, check-host, check-session]
  equivalents:
    playwright: playwright test
    cypress: cypress run

smoke-test:
  desc: Run smoke tests against the project in the selected deploy env., to confirm that a deployment basically works.
  scope: one-project
  direct: intended
  runs: [check-deps, check-deploy-env]

verify:
  desc: Run all checks and the fast tests.
  scope: global-or-project
  direct: intended
  runs: [check, check-lockfiles, test] # check-lockfiles only where it's fast
  ciVariant: Also runs check-lockfiles where it's too slow to run while developing, if the task orchestrator can vary a command's prerequisites by CI.

full-verify: # only where the repo provides full-test
  desc: Run all checks and all tests, including the long-running ones.
  scope: global-or-project
  direct: intended
  runs: [check, check-lockfiles, full-test]
```

### Delivery

When one tool provisions infrastructure and deploys code in a single step, such as AWS CDK, Pulumi, or the Serverless Framework, `deploy` runs that step. Because of that overlap, in a repo that drops `-infra` from its infra commands, a `deploy` command names its own object, such as `deploy-app`, as [Implied objects](#implied-objects) describes.

```yaml
build:
  desc: Compile or transpile the project, after building the projects it depends on.
  scope: one-project
  direct: intended
  runs: [check-deps]
  equivalents:
    dotnet: dotnet build
    go: go build ./...
    cargo: cargo build

package:
  desc: Create the project's deployable artifact or publishable package.
  scope: one-project
  direct: intended
  runs: [build]
  equivalents:
    npm: npm pack
    pnpm: pnpm pack
    yarn: yarn pack
    dotnet: dotnet publish # dotnet pack for a library
    uv: uv build
    cargo: cargo package
    aws-cdk: cdk synth
    serverless: serverless package

publish:
  desc: Publish the project's package to its registry.
  scope: one-project
  direct: intended
  runs: [package]
  equivalents:
    npm: npm publish
    pnpm: pnpm publish
    yarn: yarn npm publish
    dotnet: dotnet nuget push
    uv: uv publish
    cargo: cargo publish

deploy:
  desc: Deploy the project to the selected deploy env., after asking for confirmation.
  scope: one-project
  direct: intended
  runs: [check-deploy-env, package]
  ciVariant: Deploys without asking for confirmation.
  equivalents:
    pulumi: pulumi up
    aws-cdk: cdk deploy
    serverless: serverless deploy
  ciEquivalents:
    pulumi: pulumi up --yes
    aws-cdk: cdk deploy --require-approval never
```

### Cleanup

```yaml
clean:
  desc: Delete tool caches, and generated, built, and packaged output.
  scope: global-or-project
  direct: intended
  equivalents:
    dotnet: dotnet clean
    cargo: cargo clean

nuke:
  desc: After asking for confirmation, delete everything that clean does, plus fetched dependencies, then list the ignored files that remain, for the contributor to delete by hand if they choose.
  scope: global-or-project
  direct: intended
  runs: [clean, delete-deps]
  ciVariant: Proceeds without asking for confirmation.
```
