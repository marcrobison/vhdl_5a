BUILDDIR=build

run:
	mkdir -p $(BUILDDIR)
	ghdl -a --workdir=$(BUILDDIR) --std=93c ./src/adder.vhdl ./src/adder_tb.vhdl
	ghdl -r --workdir=$(BUILDDIR) adder4_tb --wave=$(BUILDDIR)/adder_tb.ghw
	gtkwave $(BUILDDIR)/adder_tb.ghw
