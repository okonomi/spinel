# Regression: a `system` argument whose static type unifies to poly across
# call sites (once from a poly hash, once from a string literal) must still
# reach system()'s argv as a real C string, not a boxed sp_RbVal that fails
# to compile as `const char *`.

def run_echo(arg)
  system("ruby", "-e", "puts ARGV[0]", arg)
end

h = {}
h[:name] = "poly-branch"
h[:count] = 1

run_echo(h[:name])
run_echo("literal-branch")
