# Changelog

## Unreleased

### Added

- `use Light.Workflow`, which warns at compile time about private functions in a workflow
  (opt out per module with `allow_private: true`).
- `use Light.Activity`, `use Light.Query` and `use Light.Client` to tag the other layers.
- `Light.layer/1` and `Light.layers/0`.
- `light_installer` archive with `mix light.install`, which generates an umbrella with the API,
  Workflows, Activities, Queries and SharedDB apps (plus an example client), and `LightDocs.md`.
  Flags: `--phx`, `--db`, `--example-client`, `--examples`, `--agent-files`, `--app`, `--module`,
  `--install`, `--light-path`, `--light-git`, `--force`.
