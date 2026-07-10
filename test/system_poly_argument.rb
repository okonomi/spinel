# system()'s argv must unbox a poly-typed argument to const char *.

x = "literal-value"
x = 1 if ARGV.length > 100
system("ruby", "-e", "puts ARGV[0]", x)
