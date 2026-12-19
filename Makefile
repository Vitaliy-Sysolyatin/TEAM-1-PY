PYTHON ?= python
PYTEST = $(PYTHON) -m pytest

.PHONY: test ui api db integration smoke regression
test:
	$(PYTEST)

ui api db integration:
	$(PYTEST) tests/$@

smoke regression:
	$(PYTEST) -m $@
