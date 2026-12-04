// Copyright The OpenTelemetry Authors
// SPDX-License-Identifier: Apache-2.0

/// OpenTelemetry client-side semantic conventions for Dart.
///
/// Attribute keys and values owned by the [client-side semantic conventions
/// registry](https://github.com/open-telemetry/semantic-conventions-client-side),
/// for browser and mobile apps. The core conventions are in
/// `package:opentelemetry_semantics/opentelemetry_semantics.dart`; both can be
/// imported together.
///
/// Client namespace classes have a `Client` suffix, such as
/// `BrowserClientAttributes` next to the core `BrowserAttributes`, so their
/// names don't depend on which namespaces the core registry has.
///
/// Not released yet.
library;

export 'src/attribute_key.dart';
export 'src/client/client.dart';
