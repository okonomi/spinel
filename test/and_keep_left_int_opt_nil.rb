# `a && b` keeps the falsy left operand; a nullable-int left at its nil
# sentinel must read back as nil (falsy), not as an Integer carrying the
# sentinel bits -- which made `sp && sp < n` truthy when sp was nil.
sp = "x".index(" ")
c = sp && sp < 5
puts c ? "truthy" : "falsy"
p c

eq = "xy".index("y")
d = eq && eq < 5
puts d ? "truthy" : "falsy"
p d

# the shape that bit: pick the earlier of "=" / " " in a flag spec
eq2 = "--only=LIST".index("=")
sp2 = "--only=LIST".index(" ")
cut = eq2
cut = sp2 if !cut || (sp2 && sp2 < cut)
p cut
