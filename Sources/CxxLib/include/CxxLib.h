#pragma once

namespace mylib {

struct MyStruct final {
  int value;

  // C++20 defaulted in-class friend `operator==`. Per [class.compare.default]
  // this generates a non-member `operator==` at namespace scope.
  friend bool operator==(const MyStruct& lhs, const MyStruct& rhs) = default;
};

// --- Workaround (uncomment to make the link succeed) ----------------------
// Comment out the in-class friend above and uncomment the out-of-class
// `inline` definition below. The repro will then build and print `true`.
//
// inline bool operator==(const MyStruct& lhs, const MyStruct& rhs) {
//   return lhs.value == rhs.value;
// }

} // namespace mylib
