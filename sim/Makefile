#==============================================================================
# Makefile: AXI4-Lite Slave UVM Verification
#==============================================================================

# Defaults
SEED       ?= random
TEST       ?= axi4lite_write_read_test
VERBOSITY  ?= UVM_MEDIUM

# Source files
RTL_SRCS   = ../rtl/axi4lite_slave_pkg.sv \
             ../rtl/axi4lite_slave.sv

VERIF_SRCS = ../verif/axi4lite_if.sv \
             ../verif/sva/axi4lite_assertions.sv \
             ../verif/axi4lite_tb_pkg.sv \
             ../verif/tb_top.sv

ALL_SRCS   = $(RTL_SRCS) $(VERIF_SRCS)

#------------------------------------------------------------------------------
# Vivado xsim targets
#------------------------------------------------------------------------------
.PHONY: compile elaborate run all clean regression

compile:
	@echo "=== Compiling ==="
	xvlog --sv -L uvm $(ALL_SRCS) 2>&1 | tee compile.log
	@echo ""

elaborate: compile
	@echo "=== Elaborating ==="
	xelab tb_top -L uvm -debug typical -s tb_sim 2>&1 | tee elaborate.log
	@echo ""

run: elaborate
	@echo "=== Running test: $(TEST) ==="
	xsim tb_sim -runall \
		-testplusarg UVM_TESTNAME=$(TEST) \
		-testplusarg UVM_VERBOSITY=$(VERBOSITY) \
		-sv_seed $(SEED) \
		2>&1 | tee sim_$(TEST).log
	@echo ""
	@echo "=== Checking results ==="
	@grep -c "UVM_ERROR" sim_$(TEST).log || echo "No UVM_ERRORs found"
	@grep -c "UVM_FATAL" sim_$(TEST).log || echo "No UVM_FATALs found"
	@grep "TEST PASSED\|TEST FAILED" sim_$(TEST).log || echo "No pass/fail summary found"

all: run

#------------------------------------------------------------------------------
# Run all tests (regression)
#------------------------------------------------------------------------------
TESTS = axi4lite_write_read_test \
        axi4lite_error_test \
        axi4lite_strb_test \
        axi4lite_random_test

regression:
	@echo "=== Starting regression ==="
	@echo "Test,Result" > regression_results.csv
	@for test in $(TESTS); do \
		echo "--- Running $$test ---"; \
		$(MAKE) run TEST=$$test VERBOSITY=UVM_LOW 2>&1 | tee sim_$$test.log; \
		if grep -q "TEST PASSED" sim_$$test.log; then \
			echo "$$test,PASS" >> regression_results.csv; \
		else \
			echo "$$test,FAIL" >> regression_results.csv; \
		fi; \
	done
	@echo ""
	@echo "=== Regression Summary ==="
	@cat regression_results.csv
	@echo ""

#------------------------------------------------------------------------------
# Clean
#------------------------------------------------------------------------------
clean:
	rm -rf xsim.dir .Xil *.jou *.log *.pb *.wdb *.vcd webtalk* xvlog* xelab*
	rm -rf tb_sim regression_results.csv
