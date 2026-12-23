# Toolchain
VERILATOR  ?= verilator
LINT_FLAGS ?= --sv --lint-only

# Sources
CORE_PKG := core/rtl/nb64_pkg.sv
CORE_RTL := $(filter-out $(CORE_PKG), $(wildcard core/rtl/*.sv))
CORE_SVA := $(wildcard core/sva/*.sv)

SOC_RTL  := $(wildcard soc/rtl/*.sv)
SOC_SVA  := $(wildcard soc/sva/*.sv)

# Targets
CORE_FLISTS  := $(wildcard core/flist/nb64_*.f)
LINT_TARGETS := $(patsubst core/flist/nb64_%.f,lint-%,$(CORE_FLISTS))

.DEFAULT_GOAL := help
.PHONY: help $(LINT_TARGETS)

help:
	@echo "Targets:"
	@echo "    help           Show this help message (default)"
	@echo "    lint-<unit>    Lint a functional unit using core/flist/nb64_<unit>.f"
	@echo ""
	@echo "Variables:"
	@echo "    VERILATOR     Verilator executable (default: $(VERILATOR))"
	@echo "    LINT_FLAGS    Flags passed to Verilator (default: $(LINT_FLAGS))"
	@echo ""
	@echo "Examples:"
	@echo "    make lint-gpr"
	@echo "    make lint-exu LINT_FLAGS=\"--sv --lint-only --Wall\""

$(LINT_TARGETS): lint-%: core/flist/nb64_%.f
	$(VERILATOR) $(LINT_FLAGS) --top-module nb64_$* -f $<
