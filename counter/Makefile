BUILDDIR=build
RTL_TOP=counter4
RTL_SRCS=./src/counter.vhdl
TB_SRCS=./src/counter_tb.vhdl
WF=counter_tb.ghw

.PHONY: run

run:
	mkdir -p $(BUILDDIR)
	ghdl -a --workdir=$(BUILDDIR) --std=93c $(RTL_SRCS) $(TB_SRCS)
	ghdl -r --workdir=$(BUILDDIR) $(RTL_TOP) --wave=$(BUILDDIR)/$(WF)
	gtkwave $(BUILDDIR)/$(WF)

include ../rtl.mk
