# Regression: a local variable whose static type widens to poly (a
# reassignment to a different type) must still reach system()'s argv as a
# real C string, not a boxed sp_RbVal that fails to compile as `const char *`.

x = "literal-value"
x = 1 if ARGV.length > 100
system("ruby", "-e", "puts ARGV[0]", x)
