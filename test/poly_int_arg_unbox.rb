# A value with no static type (poly) reaching a builtin parameter that the
# runtime declares `mrb_int` used to be emitted raw, so the generated C
# assigned an sp_RbVal to an integer slot and clang/gcc rejected the build --
# a diagnostic pointing into generated C, with no Ruby location. An empty
# array literal as a parameter default is the easy way to produce such a
# value: `def f(bytes: [])` gives the parameter no element type, so `bytes[i]`
# lowers to the polymorphic accessor and stays boxed. The integer slots now
# unbox the same way String#getbyte's index already did.

# The reported shape: String#setbyte's value slot.
def set_all(bytes: [])
  s = String.new("\xFF" * 4)
  4.times { |i| s.setbyte(i, bytes[i]) }
  s
end
p set_all(bytes: [1, 2, 3, 4]).bytes

# Poly-ness propagates into a callee whose parameter has no default.
def set_all_via(bytes)
  s = String.new("\xFF" * 4)
  4.times { |i| s.setbyte(i, bytes[i]) }
  s
end

def set_all_fwd(bytes: []) = set_all_via(bytes)
p set_all_fwd(bytes: [5, 6, 7, 8]).bytes

# String slots: the index of setbyte, both byteslice arities, rindex's
# start offset, to_i's base, split's limit.
def string_slots(a: [])
  s = String.new("abcdefgh")
  t = String.new("abcdefgh")
  t.setbyte(a[0], 88)
  p t
  p s.byteslice(a[0], 2)
  p s.byteslice(1, a[0])
  p s.byteslice(a[0])
  p "abcabc".rindex("a", a[2])
  p "ff".to_i(a[3])
  p "a,b,c".split(",", a[0])
end
string_slots(a: [1, 2, 3, 16])

# Array slots: index reads that go through a helper, the in-place removals,
# and the combination family's tuple size.
def array_slots(a: [])
  n = a[0]
  arr = [10, 20, 30, 40, 50]
  p arr.dig(n)
  p arr.delete_at(n)
  p arr
  p [1, 2, 3, 4].slice!(n, 2)
  p [1, 2, 3, 4].slice!(n)
  p [1, 2, 3].combination(n).to_a
  p [1, 2, 3].permutation(n).to_a
  p [1, 2, 3].repeated_combination(n).to_a
  p [1, 2, 3, 4].rotate!(n)
end
array_slots(a: [2])

# `count(v)` compares against a slot typed by the array's element kind, so
# each kind needs its own unbox.
def counts(a: [])
  p [1, 2, 2, 3].count(a[0])
  p [1.5, 2.5, 2.5].count(a[1])
  p %w[x y y].count(a[2])
end
counts(a: [2, 2.5, "y"])

# Integer.sqrt's argument and the blockless upto/downto limits.
def int_slots(a: [])
  n = a[0]
  p Integer.sqrt(n)
  p 1.upto(n).to_a
  p 5.downto(n).to_a
end
int_slots(a: [4])

# A non-empty default still carries an element type, and dropping the
# default types the parameter from the call site -- both keep working.
def typed_default(bytes: [0])
  s = String.new("\xFF" * 2)
  2.times { |i| s.setbyte(i, bytes[i]) }
  s
end
p typed_default(bytes: [9, 10]).bytes

def typed_from_callsite(bytes)
  s = String.new("\xFF" * 2)
  2.times { |i| s.setbyte(i, bytes[i]) }
  s
end
p typed_from_callsite([11, 12]).bytes
