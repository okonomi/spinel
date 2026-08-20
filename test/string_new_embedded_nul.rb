# String.new(str) copied its content with sp_str_dup_external, which sizes the
# copy with strlen -- the same truncation #3473 fixed for repeat, unary plus and
# the justify family. A content string holding an embedded NUL came back short.
s = "a\0b"
n = String.new(s)
p n.bytes
p n.bytesize
p(n == s)
# the copy String.new hands back is mutable, and keeps the NUL through an append
n << "z"
p n.bytes
# two NULs, and the tail after the last one
t = "A\0B\0C"
p String.new(t).bytes
p String.new(t).bytesize
# the no-content and empty-content forms are unaffected
p String.new.bytes
p String.new("").bytesize
