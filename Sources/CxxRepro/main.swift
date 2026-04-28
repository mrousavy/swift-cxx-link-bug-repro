import CxxLib

func areEqual(_ a: mylib.MyStruct, _ b: mylib.MyStruct) -> Bool {
  return a == b
}

let s = mylib.MyStruct(value: 1)
print(areEqual(s, s))
