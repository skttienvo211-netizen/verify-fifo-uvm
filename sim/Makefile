# Chay tu thu muc sim/: make help
SHELL       := /bin/bash
.SHELLFLAGS := -o pipefail -c

ROOT        := $(abspath $(dir $(lastword $(MAKEFILE_LIST)))/..)

VERILATOR   ?= verilator
UVM_HOME    ?=

TEST        ?= fifo_all_test
SEED        ?= 1
VERBOSITY   ?= UVM_MEDIUM
BUG         ?=

BUILD_DIR   := sim/build$(if $(BUG),_$(BUG))
LOG_DIR     := sim/logs
RUN_TAG     := $(TEST)_$(SEED)$(if $(BUG),_$(BUG))
EXE         := $(ROOT)/$(BUILD_DIR)/Vtb_top

SRCS        := $(shell find $(ROOT)/rtl $(ROOT)/dv -name '*.sv') $(ROOT)/sim/dv.f $(ROOT)/sim/rtl.f

REGRESS_TESTS := fifo_smoke_test fifo_full_empty_test fifo_simul_rw_test fifo_reset_test fifo_all_test
RAND_SEEDS    := 1 2 3 4 5 6 7 8
BUGS          := FIFO_BUG_WRITE_WHEN_FULL FIFO_BUG_READ_WHEN_EMPTY FIFO_BUG_SIMUL_RW_FULL \
                 FIFO_BUG_AF_OFF_BY_ONE FIFO_BUG_RDATA_NOT_HELD

VFLAGS      := --binary --timing --assert --coverage --timescale 1ns/1ps -Wno-fatal \
               -j $$(nproc) --top-module tb_top --Mdir $(BUILD_DIR) \
               +incdir+$(UVM_HOME) +define+UVM_NO_DPI $(if $(BUG),+define+$(BUG))

.PHONY: help check-uvm lint rtl_check build sim regress coverage bug_hunt report_summary waves clean

help:
	@echo "make lint                         RTL lint (Verilator -Wall, must be warning-free)"
	@echo "make rtl_check                    quick UVM-free RTL sanity test (needs iverilog)"
	@echo "make build   UVM_HOME=<uvm src>   build the UVM testbench"
	@echo "make sim     TEST=<name> SEED=<n> run one test (default: fifo_all_test, seed 1)"
	@echo "make regress                      all directed tests + random test over several seeds"
	@echo "make coverage                     merge coverage of all runs in sim/logs, print summary"
	@echo "make bug_hunt                     inject each RTL mutation, the testbench must FAIL"
	@echo "make report_summary               extract UVM & coverage metrics for docs/04_verification_report.md"
	@echo "make waves   TEST=<name>          rebuild with tracing, writes fifo.vcd"
	@echo "tests: fifo_smoke_test fifo_full_empty_test fifo_simul_rw_test fifo_reset_test fifo_rand_test fifo_all_test"

check-uvm:
	@test -n "$(UVM_HOME)" || (echo "Set UVM_HOME to the UVM src directory (contains uvm_pkg.sv)"; exit 1)
	@test -f "$(UVM_HOME)/uvm_pkg.sv" || (echo "Cannot find $(UVM_HOME)/uvm_pkg.sv"; exit 1)

# Kiem tra lint RTL (phai sach warning)
lint:
	cd $(ROOT) && $(VERILATOR) --lint-only -Wall --top-module fifo_sync -f sim/rtl.f

rtl_check:
	cd $(ROOT) && iverilog -g2012 -o sim/rtl_check.vvp rtl/fifo_sync.sv dv/rtl_check/tb_fifo_sync_basic.sv
	cd $(ROOT) && vvp sim/rtl_check.vvp | tee sim/rtl_check.log
	@grep -q "TEST PASSED" $(ROOT)/sim/rtl_check.log

$(EXE): $(SRCS)
	cd $(ROOT) && $(VERILATOR) $(VFLAGS) -f sim/rtl.f $(UVM_HOME)/uvm_pkg.sv -f sim/dv.f

build: check-uvm $(EXE)

sim: check-uvm $(EXE)
	@mkdir -p $(ROOT)/$(LOG_DIR)
	cd $(ROOT) && ./$(BUILD_DIR)/Vtb_top +UVM_TESTNAME=$(TEST) +UVM_VERBOSITY=$(VERBOSITY) +UVM_NO_RELNOTES \
	  +verilator+seed+$(SEED) +verilator+rand+reset+2 \
	  +verilator+coverage+file+$(LOG_DIR)/$(RUN_TAG).dat 2>&1 | tee $(LOG_DIR)/$(RUN_TAG).log
	@grep -q "TEST PASSED" $(ROOT)/$(LOG_DIR)/$(RUN_TAG).log || (echo "==> $(RUN_TAG): FAILED"; exit 1)
	@echo "==> $(RUN_TAG): PASSED"

regress: check-uvm $(EXE)
	@rm -f $(ROOT)/$(LOG_DIR)/*.dat $(ROOT)/$(LOG_DIR)/*.log
	@fail=0; \
	for t in $(REGRESS_TESTS); do $(MAKE) --no-print-directory sim TEST=$$t SEED=1 > /dev/null || fail=$$((fail+1)); done; \
	for s in $(RAND_SEEDS); do $(MAKE) --no-print-directory sim TEST=fifo_rand_test SEED=$$s > /dev/null || fail=$$((fail+1)); done; \
	echo "---------------- regression summary ----------------"; \
	for f in $(ROOT)/$(LOG_DIR)/*.log; do \
	  printf "%-45s %s\n" "$$(basename $$f)" "$$(grep -o 'TEST PASSED\|TEST FAILED' $$f | tail -1)"; done; \
	echo "failing runs: $$fail"; test $$fail -eq 0

coverage:
	@ls $(ROOT)/$(LOG_DIR)/*.dat >/dev/null 2>&1 || (echo "No coverage .dat files found in $(LOG_DIR); run make sim or make regress first"; exit 1)
	cd $(ROOT) && verilator_coverage --write $(LOG_DIR)/merged.dat $$(ls $(LOG_DIR)/*.dat | grep -v merged)
	cd $(ROOT) && verilator_coverage --annotate sim/coverage_annotated --annotate-all --annotate-min 1 $(LOG_DIR)/merged.dat | tee sim/coverage_summary.log
	@echo "DUT-only annotated source: sim/coverage_annotated/fifo_sync.sv  ('%00' marks uncovered points)"

# Chen tung loi vao RTL, testbench phai bat duoc (FAIL)
bug_hunt: check-uvm
	@missed=0; \
	for b in $(BUGS); do \
	  $(MAKE) --no-print-directory build BUG=$$b > /dev/null || { echo "$$b : BUILD ERROR"; exit 1; }; \
	  if $(MAKE) --no-print-directory sim BUG=$$b TEST=fifo_all_test SEED=1 > /dev/null 2>&1; then \
	    echo "$$b : MISSED (testbench did not fail)"; \
	    missed=$$((missed+1)); \
	  else \
	    log="$(ROOT)/$(LOG_DIR)/fifo_all_test_1_$${b}.log"; \
	    if grep -qE "TEST FAILED|%Error" "$$log"; then \
	      uvm_err=$$(grep -E "^UVM_ERROR :" "$$log" | awk '{print $$3}'); \
	      sva_err=$$(grep -c "%Error" "$$log" || true); \
	      echo "$$b : caught (UVM_ERROR=$${uvm_err:-0}, SVA_errors=$${sva_err:-0})"; \
	    else \
	      echo "$$b : FAILED WITHOUT ERROR MARKER (check $$log)"; \
	      exit 1; \
	    fi; \
	  fi; \
	done; \
	echo "missed mutations: $$missed"; test $$missed -eq 0

report_summary:
	@echo "=== UVM regression metrics (for docs/04_verification_report.md) ==="
	@for f in $(ROOT)/$(LOG_DIR)/*.log; do \
	  [ -f "$$f" ] || continue; \
	  case "$$(basename $$f)" in *FIFO_BUG_*) continue ;; esac; \
	  sb=$$(grep -m1 "FIFO_SB" "$$f" | sed -E 's/.*\[FIFO_SB\] //'); \
	  cov=$$(grep -m1 "FIFO_COV" "$$f" | sed -E 's/.*\[FIFO_COV\] //'); \
	  err=$$(grep -m1 "^UVM_ERROR :" "$$f" | awk '{print $$3}'); \
	  fat=$$(grep -m1 "^UVM_FATAL :" "$$f" | awk '{print $$3}'); \
	  res=$$(grep -oE "TEST (PASSED|FAILED)" "$$f" | tail -1); \
	  printf "%-30s | %-11s | err=%s fat=%s | %s\n" "$$(basename $$f)" "$${res:-UNKNOWN}" "$${err:-?}" "$${fat:-?}" "$${sb:-}"; \
	  if [ -n "$$cov" ]; then printf "  -> %s\n" "$$cov"; fi; \
	done
	@if [ -f $(ROOT)/sim/coverage_annotated/fifo_sync.sv ]; then \
	  uncov=$$(grep -c "^%00" $(ROOT)/sim/coverage_annotated/fifo_sync.sv || true); \
	  echo "=== RTL annotated uncovered lines (%00) in fifo_sync.sv: $$uncov ==="; \
	fi

waves: check-uvm
	cd $(ROOT) && $(VERILATOR) $(VFLAGS) --trace +define+WAVES -f sim/rtl.f $(UVM_HOME)/uvm_pkg.sv -f sim/dv.f
	cd $(ROOT) && ./$(BUILD_DIR)/Vtb_top +UVM_TESTNAME=$(TEST) +UVM_VERBOSITY=$(VERBOSITY) +UVM_NO_RELNOTES +verilator+seed+$(SEED)

clean:
	rm -rf $(ROOT)/sim/build* $(ROOT)/sim/logs $(ROOT)/sim/coverage_annotated $(ROOT)/sim/*.vvp $(ROOT)/sim/*.log $(ROOT)/fifo.vcd
