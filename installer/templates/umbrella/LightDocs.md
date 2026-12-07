# LightDocs: how <%= @app_module %> is organised

This project is built on **Light Framework**. Its code is split into layers, one umbrella app per
layer, and every layer has exactly one job. This document says what each layer is for, where new
code goes, and the rules that keep the layers apart. It is written for people and AI agents alike.
Read it before adding code.

## The layers at a glance

| Layer | App | Job | Starts with |
|-------|-----|-----|-------------|
| Inbound API | `apps/<%= @api_app %>` | Accept a request, authenticate it, pass its parameters to a workflow (or a query, for reads). | <%= if @phx do %>Phoenix controllers<% else %>Consumers you add<% end %> |
| Workflows | `apps/workflows` | Orchestrate business logic. Reads like a checklist. | `use Light.Workflow` |
| Activities | `apps/activities` | The smallest unit of business logic: write a row, transform data. | `use Light.Activity` |
| Queries | `apps/queries` | Read from the data store. Never write. | `use Light.Query` |
| SharedDB | `apps/shared_db` | <%= if @db do %>The Repo, Ecto schemas and migrations.<% else %>Structs shared by every layer (no database yet).<% end %> | |
| Outbound clients | `apps/<name>_client` | Translate parameters into calls to one external API. | `use Light.Client` |

## Who may call whom

```
              <%= @api_app %>
              │       │
              ▼       │
          workflows ──┼──> <name>_client
          │       │   │
          ▼       ▼   ▼
   activities    queries
          │       │
          ▼       ▼
          shared_db
```

| App | May depend on |
|-----|---------------|
| `<%= @api_app %>` | `workflows`, `queries` |
| `workflows` | `activities`, `queries`, outbound clients |
| `activities` | `shared_db` |
| `queries` | `shared_db` |
| `shared_db` | nothing in the umbrella |
| `<name>_client` | nothing in the umbrella |

Each app lists only these as `in_umbrella` dependencies in its `mix.exs`, so the compiler warns
when code reaches across a boundary, and `mix precommit` compiles with `--warnings-as-errors`.
**Never add an `in_umbrella` dependency that is not in this table.** If you feel you need one, the
code is in the wrong layer.

## The layers in detail

### Inbound API (`apps/<%= @api_app %>`)

Examples: a web server (REST, GraphQL, gRPC, webhooks), an event-bus consumer, an SQS consumer.

- Takes the request in, **authenticates** it, and passes its parameters on: to **one workflow**
  for anything that changes state, or to **one query** for a read-only call.
- Translates the result into a response (status code, JSON). It holds no business logic: no
  branching on business rules, no database access, no calls to activities or clients.
<%= if @phx do %>- HTTP routes live in `<%= @api_module %>.Router`. Authentication is the
  `<%= @api_module %>.Plugs.Authenticate` plug, which is a **placeholder**: it checks one shared
  bearer token (`API_TOKEN`). Replace it with your real scheme before going live.
- Controllers use `action_fallback <%= @api_module %>.FallbackController` so that an
  `{:error, reason}` from a workflow becomes the right HTTP response without extra code.
<% else %>- This project was generated without Phoenix (`--no-phx`). Start consumers from
  `<%= @api_module %>.Application` and give them public functions in this app that call a
  workflow or a query<%= if @examples do %> (see `<%= @api_module %>.Users`)<% end %>.
<% end %>
### Workflows (`apps/workflows`)

Examples: `ProcessNewUser`, `CancelOrder`, `RegisterUser`.

- Orchestrates business logic and **reads like a checklist**: load what is needed (queries), do
  each step (activities, outbound clients), return the result.
- Does not get into low-level detail. If a line needs explaining, it belongs in an activity with
  a name that explains it.
- **No private functions.** A private function in a workflow is a code smell: it means a new
  activity (or query) is needed. `use Light.Workflow` warns at compile time for every `defp`,
  and the precommit treats warnings as errors. Opting out (`use Light.Workflow,
  allow_private: true`) needs a comment saying why.
- One workflow per file: `lib/workflows/<verb_noun>.ex`, module `Workflows.<VerbNoun>`, entered
  through `run/1`, returning `{:ok, result}` or `{:error, reason}`.
- Chain steps with `with`, so the first failing step's `{:error, reason}` is the result.

```elixir
defmodule Workflows.CancelOrder do
  use Light.Workflow

  alias Activities.Orders.MarkCancelled
  alias Activities.Payments.RefundPayment
  alias Queries.Orders.GetOrder

  def run(order_id) do
    with {:ok, order} <- GetOrder.run(order_id),
         {:ok, order} <- MarkCancelled.run(order),
         {:ok, _refund} <- RefundPayment.run(order) do
      {:ok, order}
    end
  end
end
```

### Activities (`apps/activities`)

Examples: write to a table, transform a map or struct, format data.

- The **smallest unit of business logic**. One activity does one thing.
- **One folder per database table**: `lib/activities/<table>/`, e.g. `lib/activities/users/`.
  Logic that touches no table goes in a folder named for what it works on.
- One module per activity: `lib/activities/users/create_user.ex` →
  `Activities.Users.CreateUser`, entered through `run/1` (or `run/2`).
- Returns `{:ok, result}` or `{:error, reason}` when it can fail; a pure transformation may return
  its result directly.
- Does not call workflows, queries, clients or other activities. Composing steps is the
  workflow's job.
- Private functions are fine here.

### Queries (`apps/queries`)

Examples: read users by email, list an account's orders.

- Reads from the data store. **Never writes.**
- **One folder per database table**: `lib/queries/<table>/`, one module per query:
  `lib/queries/users/get_user_by_email.ex` → `Queries.Users.GetUserByEmail`, entered through
  `run/1`.
- Returns the record(s) or `nil`/`[]`. It does not raise for "not found".
- Called by the inbound API for read-only requests and by workflows to load what they act on.

### SharedDB (`apps/shared_db`)
<%= if @db do %>
- `SharedDB.Repo` (Postgres), Ecto schemas in `lib/shared_db/schemas/` (`SharedDB.Schemas.User`)
  and migrations in `priv/repo/migrations/`.
- Schemas hold fields and changesets only: no business logic.
- **Migrations are generated, never hand-written.** From `apps/shared_db`, run
  `mix ecto.gen.migration name_using_underscores`. A new migration's timestamp must be newer
  than every migration already merged; never edit a migration once it is merged, fix forward
  with a new one.
- `SharedDB.DataCase` (in `test/support`) is the test case for any test that touches the
  database, in any app.
<% else %>
- This project was generated without a database (`--no-db`). Shared structs go here. When you
  add a data store, its Repo, schemas and migrations go here too.
<% end %>
### Outbound clients (`apps/<name>_client`)

Examples: email clients, SMS clients, data-vendor clients.

- One app per external API, named `<name>_client`, with `use Light.Client` on its entry module.
- Takes parameters and translates them into calls to the external API, and the API's responses
  back into `{:ok, result}` / `{:error, reason}`.
- **No logic specific to this business.** A client should work unchanged in another project.
  Deciding when to call it, and with what, is a workflow's job.
- Depends on nothing else in the umbrella. Workflows depend on it.
<%= if @example_client do %>- `apps/example_client` is an example built on Req. Its tests stub the API with `Req.Test`
  (configured in `config/test.exs`); never let tests reach the real network.
<% end %>
## Where does my code go?

| I need to… | Put it in |
|------------|-----------|
| Accept a new kind of request (route, webhook, consumer) | Inbound API, calling one workflow or query |
| Check who is calling | Inbound API (authentication) |
| Do something that takes several steps | A new workflow |
| Write, update or delete a row | An activity in that table's folder |
| Transform, validate or format data | An activity |
| Read data | A query in that table's folder |
| Add a table or column | A migration and schema in SharedDB |
| Talk to a third-party API | A client app; call it from a workflow |
| Reuse a step two workflows share | An activity (or query) both call |

## Adding a feature, step by step

1. **Schema change?** Generate the migration in `apps/shared_db` and add or update the schema.
2. **Reads:** add a query per lookup under `apps/queries/lib/queries/<table>/`.
3. **Writes and transformations:** add an activity per step under
   `apps/activities/lib/activities/<table>/`.
4. **External calls:** add or extend a client app.
5. **Orchestrate:** add a workflow in `apps/workflows/lib/workflows/` that calls the steps above
   in order.
6. **Expose it:** add the route or consumer in the inbound API, calling the workflow.
7. **Test each layer:** activities and queries in isolation, the workflow end to end, the API for
   status codes and authentication.
8. Run `mix precommit`.
<%= if @examples do %>
The generated "register a user" slice shows every step: `SharedDB.Schemas.User`,
`Activities.Users.NormalizeEmail`<%= if @db do %>, `Activities.Users.CreateUser`,
`Queries.Users.GetUser`<% end %>, `Workflows.RegisterUser` and<%= if @phx do %> `<%= @api_module %>.UserController`<% else %> `<%= @api_module %>.Users`<% end %>,
each with tests.
<% end %>
## Naming

| Thing | File | Module |
|-------|------|--------|
| Workflow | `apps/workflows/lib/workflows/cancel_order.ex` | `Workflows.CancelOrder` |
| Activity | `apps/activities/lib/activities/orders/mark_cancelled.ex` | `Activities.Orders.MarkCancelled` |
| Query | `apps/queries/lib/queries/orders/get_order.ex` | `Queries.Orders.GetOrder` |
| Schema | `apps/shared_db/lib/shared_db/schemas/order.ex` | `SharedDB.Schemas.Order` |
| Client | `apps/payments_client/lib/payments_client.ex` | `PaymentsClient` |

Folders under `activities` and `queries` are named for the table, plural (`users`, `orders`).
Workflow, activity and query modules are named verb first for what they do.

## Rules for AI agents

- Read this file before writing code. Follow the layer rules even when a shortcut would compile.
- Never call a layer the dependency table does not allow, and never add an `in_umbrella`
  dependency to make a shortcut compile.
- Never add a private function to a workflow; extract an activity instead.
- Never write to the database from a query, and never call the Repo from a workflow or the API.
- Never put business logic in a client or in the inbound API.
- One module per workflow, activity and query, entered through `run/1`.
<%= if @db do %>- Generate migrations with `mix ecto.gen.migration` from `apps/shared_db`; never hand-write
  the timestamp or edit a merged migration.
<% end %>- Add tests next to the code, in the same app, mirroring its path.
- Run `mix precommit` and fix everything it reports before saying the work is done.

## Commands

```bash
mix setup        # fetch deps<%= if @db do %>, create and migrate the database<% end %>
mix test         # every app's tests
mix precommit    # compile (warnings as errors), unused deps, format, credo, tests<%= if @phx do %>
iex -S mix phx.server  # run the API on http://localhost:4000<% end %>
```
