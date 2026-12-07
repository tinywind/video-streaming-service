SHELL := bash

VERIFY_WORKERS ?= $(shell nproc 2>/dev/null | awk '{w=int($$1/2); if (w<1) w=1; print w}')
ifeq ($(strip $(VERIFY_WORKERS)),)
VERIFY_WORKERS := 4
endif

MVN ?= $(shell if [ -x ./mvnw ]; then printf '%s' ./mvnw; elif command -v mvn >/dev/null 2>&1; then command -v mvn; elif [ -d "$(HOME)/.m2/wrapper/dists" ]; then find "$(HOME)/.m2/wrapper/dists" -type f -path '*/apache-maven-*' -path '*/bin/mvn' -perm -100 2>/dev/null | LC_ALL=C sort -V | tail -n 1; fi)

.PHONY: help verify-push verify-full verify

help:
	@printf '%s\n' \
	  'make verify-push  Fast push gate (JS player unit tests, Java test-compile + non-integration unit tests; no Tomcat/H2 or WAR)' \
	  'make verify-full  Full verification (JS player unit tests + mvn clean verify with embedded Tomcat/H2 integration tests and WAR)' \
	  'make verify       Alias of verify-full'

verify-push:
	@test -n "$(MVN)" || (echo "Maven 3.9+ not found (set MVN=/path/to/mvn or install mvn)" >&2; exit 1)
	node --test --test-concurrency=$(VERIFY_WORKERS) src/test/js/player-controls.test.mjs
	"$(MVN)" -B -ntp -T "$(VERIFY_WORKERS)" test -DexcludedGroups=integration -DfailIfNoTests=false

verify-full:
	@test -n "$(MVN)" || (echo "Maven 3.9+ not found (set MVN=/path/to/mvn or install mvn)" >&2; exit 1)
	node --test --test-concurrency=$(VERIFY_WORKERS) src/test/js/player-controls.test.mjs
	"$(MVN)" -B -ntp -T "$(VERIFY_WORKERS)" clean verify

verify: verify-full
