# light_installer

Provides `mix light.install`, which generates a new
[Light Framework](https://github.com/D-Town44/Light-Framework) umbrella project.

It is a Mix archive, like Phoenix's `phx_new`, kept separate from the `:light` library so that
the installer's modules never end up on the code path next to a project's own `:light`
dependency.

## Install

From Hex (once published):

```bash
mix archive.install hex light_installer
```

From a checkout of this repository:

```bash
cd installer
MIX_ENV=prod mix do archive.build + archive.install
```

## Use

```bash
mix light.install my_app
cd my_app
mix setup
mix test
```

See `mix help light.install` for every option: `--no-phx`, `--no-db`, `--no-example-client`,
`--no-examples`, `--no-agent-files`, `--app`, `--module`, `--light-path`, `--light-git`,
`--install`, `--force`.

## Development

```bash
mix test                      # unit tests: names, flags, every flag combination renders
mix test --only integration   # generates four projects and runs each one's `mix precommit`
```

The integration tests need Hex access and Postgres on `localhost` with the `postgres`/`postgres`
user.

Templates live in `templates/` and are embedded at compile time (archives have no `priv` to read
at run time). `LightInstaller.Generator`'s manifest lists every template, where it is written and
which flags it needs.
