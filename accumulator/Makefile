BUILDDIR=build
RTL_TOP=accumulator
RTL_SRCS=./src/accumulator.vhdl

.PHONY: run

run:
	mkdir -p $(BUILDDIR)
	ghdl -a --workdir=$(BUILDDIR) --std=93c ./src/accumulator.vhdl ./src/accumulator_tb.vhdl
	ghdl -r --workdir=$(BUILDDIR) accumulator_tb --wave=$(BUILDDIR)/accumulator_tb.ghw
	surfer $(BUILDDIR)/accumulator_tb.ghw 

include ../rtl.mk

clean:
	rm -rf $(BUILDDIR)
