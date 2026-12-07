# Light Framework

Light Framework organises an Elixir backend so it stays **scalable, maintainable and
extendable**. An application is an umbrella of small apps, one per layer, and every layer has
one job.

## The layers

| Layer | Job | Examples |
|-------|-----|----------|
| **Inbound APIs** | Accept a request, authenticate it, and pass its parameters to a workflow (or to a query, for read-only calls). | Web server (REST, GraphQL, gRPC, webhooks), event-bus consumers, SQS consumers |
| **Workflows** | Orchestrate business logic. Read like a checklist of high-level steps; no low-level detail and **no private functions**. | `ProcessNewUser`, `CancelOrder` |
| **Activities** | The smallest unit of business logic. One folder per database table. | Write to a table, transform a map or struct, format data |
| **Queries** | Read from a data store. One folder per database table. | Reading from Postgres |
| **SharedDB** | The Repo, schemas and migrations everything else shares. | `SharedDB.Repo`, `SharedDB.Schemas.User` |
| **Outbound clients** | Translate parameters into calls to one external API. No business logic. | Email, SMS, data-vendor clients |

Dependencies point one way:

```
                 API
              │       │
              ▼       │
          workflows ──┼──> Outbound clients
          │       │   │
          ▼       ▼   ▼
   activities    queries
          │       │
          ▼       ▼
          shared_db
```

Each layer is its own umbrella app and only lists the apps it may call as dependencies, so the
compiler warns when a module reaches across a boundary it should not.

## Getting started

Install the generator (a Mix archive, like Phoenix's `phx_new`) and create a project:

```bash
mix archive.install hex light_installer   # or, from this repo: cd installer && MIX_ENV=prod mix do archive.build + archive.install
mix light.install my_app
cd my_app
mix setup
mix test
```

`mix light.install` creates an umbrella with one app per layer:

```
my_app/
  LightDocs.md            # the conventions, for people and AI agents
  AGENTS.md, CLAUDE.md    # point agents at LightDocs.md
  apps/
    my_app_api/           # inbound API (Phoenix JSON API)
    workflows/
    activities/
    queries/
    shared_db/            # Repo, schemas, migrations (Postgres)
    example_client/       # an outbound client built on Req
```

| Option | Default | Effect |
|--------|---------|--------|
| `--phx` / `--no-phx` | on | Inbound API as a Phoenix JSON API, or as a plain OTP app for consumers you add |
| `--db` / `--no-db` | on | Postgres + Ecto in `shared_db` |
| `--example-client` / `--no-example-client` | on | `apps/example_client` |
| `--examples` / `--no-examples` | on | A working "register a user" slice through every layer, with tests |
| `--agent-files` / `--no-agent-files` | on | `AGENTS.md` and `CLAUDE.md` |
| `--app`, `--module` | from the path | OTP app and base module names |
| `--install` / `--no-install` | ask | Run `mix deps.get` afterwards |
| `--light-path PATH`, `--light-git` | Hex | Where generated apps get `:light` from |

Every generated project passes its own `mix precommit` (compile with warnings as errors, format,
`credo --strict`, tests) out of the box.

## The library

The `:light` package marks each module with its layer:

```elixir
defmodule Workflows.RegisterUser do
  use Light.Workflow

  alias Activities.Users.CreateUser
  alias Activities.Users.NormalizeEmail

  def run(params) do
    with {:ok, params} <- NormalizeEmail.run(params),
         {:ok, user} <- CreateUser.run(params) do
      {:ok, user}
    end
  end
end
```

`use Light.Workflow` warns at compile time for every private function in a workflow: a private
function there is a sign that a new activity is needed. Compile with `--warnings-as-errors` to
enforce it, or opt a single module out with `use Light.Workflow, allow_private: true`.

`use Light.Activity`, `use Light.Query` and `use Light.Client` tag the other layers, and
`Light.layer/1` reports which layer a module belongs to.

```elixir
def deps do
  [
    {:light, "~> 0.1"}
  ]
end
```

## Development

This repository holds two packages:

- `/` is `:light`, the library generated projects depend on.
- `/installer` is `:light_installer`, the archive that provides `mix light.install`
  (see [installer/README.md](installer/README.md)).

```bash
mix deps.get && mix precommit                      # the library
cd installer && mix precommit                      # the installer's unit tests
cd installer && mix test --only integration        # generate projects and run their precommit
```

## License

MIT. See [LICENSE](LICENSE).
