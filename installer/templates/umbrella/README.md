# <%= @app_module %>

A [Light Framework](https://github.com/D-Town44/Light-Framework) application.

## Getting started

```bash
mix setup<%= if @phx do %>
iex -S mix phx.server   # http://localhost:4000/api/health<% end %>
```
<%= if @db do %>
Postgres must be running locally with a `postgres` user whose password is `postgres` (see
`config/dev.exs`).
<% end %>
## Layout

| App | Layer |
|-----|-------|
| `apps/<%= @api_app %>` | Inbound API |
| `apps/workflows` | Workflows |
| `apps/activities` | Activities |
| `apps/queries` | Queries |
| `apps/shared_db` | SharedDB |<%= if @example_client do %>
| `apps/example_client` | Outbound client (example) |<% end %>

[LightDocs.md](LightDocs.md) explains what each layer does, where new code goes and the rules
that keep the layers apart.

## Before pushing

```bash
mix precommit
```
