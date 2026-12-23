# Semantic-convention code generation

`lib/src/core/` and `lib/src/client/` are generated with
[OTel Weaver](https://github.com/open-telemetry/weaver). Do not edit them by
hand.

```bash
tool/semconv/generate.sh          # regenerate
tool/semconv/generate.sh --check  # fail if the committed code is out of date
```

The script needs Docker and network access. It runs the `dart` Weaver target
in `templates/registry/dart/` once per registry, formats the result with
`dart format` and fails if `dart analyze --fatal-infos` reports an issue. CI
runs the check.

## Updating a registry or Weaver

The Weaver image (pinned by digest) and the core and client registry versions
are pinned at the top of `generate.sh`. Change a pin, run `generate.sh`, and
commit the result. Attributes move from core to the client registry, so check
that the client version matches the core version.

Keys and values that the registry marks `code_generation.exclude` are not
generated. The registry uses this for deprecated ids whose generated names
would equal their replacement's, such as `cloud.platform` value `azure_vm`
next to `azure.vm`.

If the new code fails `dart analyze`, `generate.sh` puts the old code back.

## Checks that can fail generation

The filter in `templates/registry/dart/weaver.yaml` computes every Dart name
and fails generation, with a message that names the cause, when:

- two keys of a namespace, two values of a value list, or two public types
  get the same Dart name. A deprecated key or value whose name equals an
  active one gets a `Deprecated` suffix instead.
- a type name would shadow a `dart:core` type, or clash with a common
  Flutter, `dart:io` or web type (`flutter_types`, `platform_types`): a file
  that imports both libraries and uses that name would fail with
  `ambiguous_import`. Namespace classes listed in
  `suffixed_namespace_classes` get an `Attributes` suffix instead
  (`Error` -> `ErrorAttributes`); add a new clashing namespace there. For a
  Flutter clash, a deprecated attribute's value type gets a `Deprecated`
  suffix instead (`state` -> `StateDeprecated`).
- a key or value id cannot become a Dart identifier, or a key name is a Dart
  reserved word.
- a value list mixes value types, or has boolean or double values.
- the lowercase template key lists are out of date (see below).

## Lowercase template keys

The registry has no structured field that says a template key (such as
`http.request.header.<key>`) must be lowercase. Only the brief says
"(lowercase)". The keys to lowercase are listed in
`lowercase_template_keys` in `weaver.yaml`. Generation fails when a brief
says "(lowercase)" but the key is in neither that list nor
`case_sensitive_template_keys`, or when a listed key no longer exists. Add
the key to one of the lists, with a comment in the second case.

## Docs

Registry Markdown is adapted for dartdoc: relative `/docs/` links point to
GitHub at the pinned version, GitHub alerts (`> [!WARNING]`) become
`**Warning:**` paragraphs, and bracketed text that dartdoc would read as an
unresolved reference becomes code. `dart doc` reports no warnings.
