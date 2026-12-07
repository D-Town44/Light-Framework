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
API ──> Workflows ──> Activities ──> SharedDB
 │          │                          ▲
 │          └──────> Queries ──────────┘
 └─────────────────> Queries
            Workflows ──> Outbound clients
```

Each layer is its own umbrella app and only lists the apps it may call as dependencies, so the
compiler warns when a module reaches across a boundary it should not.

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

```bash
mix deps.get
mix precommit   # compile --warnings-as-errors, format check, tests
```

## License

MIT. See [LICENSE](LICENSE).
