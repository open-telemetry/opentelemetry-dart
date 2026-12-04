// Copyright The OpenTelemetry Authors
// SPDX-License-Identifier: Apache-2.0

/// The name of an attribute, typed by the kind of value it takes.
///
/// At runtime an [AttributeKey] is just its [name], a plain [String]. It can
/// be passed anywhere an API expects a `String` attribute name, at no cost.
///
/// The generated semantic-convention keys are [AttributeKey]s. Define your
/// own for attributes that are not part of the semantic conventions:
///
/// ```dart
/// const cartId = AttributeKey<String>('myapp.cart.id');
/// span.setStringAttribute(cartId, 'abc');
/// ```
extension type const AttributeKey<T extends Object>(String name)
    implements String {}
