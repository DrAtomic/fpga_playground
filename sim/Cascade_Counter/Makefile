PROJ = Cascade_Counter

SRCS = ../../src/$(PROJ).vhd \
	$(PROJ)_TB.vhd

all: test

test:
	ghdl -a --std=08 $(SRCS)
	ghdl -e --std=08 $(PROJ)_4Bit
	ghdl -r --std=08 $(PROJ)_TB --wave=$(PROJ).ghw

clean:
	rm -rf *work* *.ghw
