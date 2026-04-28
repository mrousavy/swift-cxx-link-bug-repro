# Swift/C++ interop link bug repro

Reproduction for https://github.com/swiftlang/swift/issues/88710

A minimal SwiftPM package that reproduces an undefined-symbol link error when
Swift's Cxx interop synthesizes `Equatable` for a C++ struct whose
`operator==` is declared as a defaulted in-class `friend` and is not
otherwise instantiated by any C++ translation unit.

## Run

```sh
swift build
```

## Expected behavior

The package should build and print `true`.

## Actual behavior

```
Undefined symbols for architecture arm64:
  "mylib::operator==(mylib::MyStruct const&, mylib::MyStruct const&)", referenced from:
      CxxRepro.areEqual(_: __C.mylib.MyStruct, _: __C.mylib.MyStruct) -> Swift.Bool in main.swift.o
ld: symbol(s) not found for architecture arm64
clang: error: linker command failed with exit code 1 (use -v to see invocation)
```

## Minimum trigger

A C++20 struct with a single field and a defaulted in-class `friend operator==`,
plus a Swift function that uses `==` on it:

```cpp
struct MyStruct final {
  int value;
  friend bool operator==(const MyStruct& lhs, const MyStruct& rhs) = default;
};
```

```swift
func areEqual(_ a: mylib.MyStruct, _ b: mylib.MyStruct) -> Bool {
  return a == b
}
```

The struct's field type does not matter (verified with `int` and with C++ `enum class`).
The number of fields does not matter (one is enough).

## Workaround

Declare `operator==` at namespace scope as `inline` instead of using the
defaulted in-class `friend`. The package then builds. See `Sources/CxxLib/include/CxxLib.h`
for the commented-out workaround.

## Environment

- Apple Swift 6.2.4 (swiftlang-6.2.4.1.4)
- Xcode 26.3, target `arm64-apple-macosx26.0`
- C++ standard: c++20

## Why this matters

Defaulted in-class `friend operator==` is the canonical C++20 way to write
equality. It's what every C++20 struct generator (incl. nitrogen, the codegen
behind [Nitro Modules](https://github.com/mrousavy/nitro)) emits today.
The result is that any Swift code that uses `==` on a Cxx-bridged struct
fails to link unless some C++ TU happens to instantiate the operator first.
The originally-reported instance was [react-native-vision-camera's
`HybridCameraDevice.swift`](https://github.com/mrousavy/react-native-vision-camera/blob/7586e98f53bea81db67035d7534da0249b4f7511/packages/react-native-vision-camera/ios/Hybrid%20Objects/Inputs/HybridCameraDevice.swift#L58-L68).
