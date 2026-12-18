# Shared RTL schematic viewer: GHDL -> Yosys (ghdl plugin) -> netlistsvg -> SVG
#
# In a project Makefile set, then include:
#   RTL_TOP  = <top entity>
#   RTL_SRCS = <synthesizable sources, no testbenches>
#   include ../rtl.mk
#
# Targets:
#   make rtl        build build/<top>.svg and open it
#   make rtl-svg    build the SVG only
#   make rtl FLAT=1 flatten hierarchy into one schematic
#   make quartus-rtl  open the design in Quartus's RTL Viewer (see bottom)

BUILDDIR   ?= build
VHDL_STD   ?= 93c
NETLISTSVG ?= netlistsvg
VIEWER     ?= xdg-open

RTL_NAME := $(RTL_TOP)$(if $(FLAT),_flat)
RTL_JSON := $(BUILDDIR)/$(RTL_NAME).json
RTL_SVG  := $(BUILDDIR)/$(RTL_NAME).svg
PREP     := prep -top $(RTL_TOP)$(if $(FLAT), -flatten)

.PHONY: rtl rtl-svg

rtl: $(RTL_SVG)
	$(VIEWER) $< >/dev/null 2>&1 &

rtl-svg: $(RTL_SVG)

$(RTL_JSON): $(RTL_SRCS) | $(BUILDDIR)
	yosys -q -m ghdl -p 'ghdl --std=$(VHDL_STD) $(RTL_SRCS) -e $(RTL_TOP); $(PREP); write_json $@'

# netlistsvg's default skin warns about "s:alias" on every net; hide that noise
$(RTL_SVG): $(RTL_JSON)
	$(NETLISTSVG) $< -o $@ 2>&1 | grep -v 's:alias' || true
	@test -s $@

$(BUILDDIR):
	mkdir -p $@

# ---------------------------------------------------------------------------
# Quartus RTL Viewer
#   make quartus-rtl    elaborate in Quartus (CLI) then open its RTL Viewer
#   make quartus-elab   only run Analysis & Elaboration (errors in terminal)
# Override QUARTUS_FAMILY / QUARTUS_DEVICE if needed (13.1 here has Cyclone V only)

QUARTUS_FAMILY ?= Cyclone V
QUARTUS_DEVICE ?=
QUARTUS_BIN    ?= $(dir $(shell command -v quartus))
QDIR           := $(BUILDDIR)/quartus
QSF            := $(QDIR)/$(RTL_TOP).qsf
QELAB          := $(QDIR)/.elab_done
RTL_MK_DIR     := $(dir $(lastword $(MAKEFILE_LIST)))

.PHONY: quartus-rtl quartus-elab

quartus-rtl: $(QELAB)
	QUARTUS=$(QUARTUS_BIN)quartus $(RTL_MK_DIR)scripts/quartus-rtl.sh $(QDIR) $(RTL_TOP)

quartus-elab: $(QELAB)

$(QSF): $(MAKEFILE_LIST) | $(BUILDDIR)
	mkdir -p $(QDIR)
	echo 'PROJECT_REVISION = "$(RTL_TOP)"' > $(QDIR)/$(RTL_TOP).qpf
	{ echo 'set_global_assignment -name FAMILY "$(QUARTUS_FAMILY)"'; \
	  $(if $(QUARTUS_DEVICE),echo 'set_global_assignment -name DEVICE $(QUARTUS_DEVICE)';) \
	  echo 'set_global_assignment -name TOP_LEVEL_ENTITY $(RTL_TOP)'; \
	  echo 'set_global_assignment -name VHDL_INPUT_VERSION VHDL_1993'; \
	  $(foreach s,$(RTL_SRCS),echo 'set_global_assignment -name VHDL_FILE $(abspath $(s))';) \
	} > $@

$(QELAB): $(QSF) $(RTL_SRCS)
	@cd $(QDIR) && LC_ALL=C $(QUARTUS_BIN)quartus_map --64bit $(RTL_TOP) --analysis_and_elaboration \
		> elab.log 2>&1; status=$$?; \
		grep -E '^ *(Error|Warning|Critical)|was (un)?successful' elab.log; exit $$status
	touch $@
