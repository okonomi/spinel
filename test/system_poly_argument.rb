# Regression: a `system` argument whose static type unifies to poly across
# call sites (once from a poly hash value, once from a string literal) must
# still reach system()'s argv as a real C string, not a boxed sp_RbVal that
# fails to compile as `const char *`.

def run(arg)
  system("ruby", "-e", "puts ARGV[0]", arg)
end

h = {}
h[:a] = "poly-value"
h[:b] = 1

run(h[:a])
run("literal-value")
