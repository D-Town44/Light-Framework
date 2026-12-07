# Changelog

## Unreleased

### Added

- `use Light.Workflow`, which warns at compile time about private functions in a workflow
  (opt out per module with `allow_private: true`).
- `use Light.Activity`, `use Light.Query` and `use Light.Client` to tag the other layers.
- `Light.layer/1` and `Light.layers/0`.
