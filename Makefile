# These targets are commands, not files that make should check for changes.
.PHONY: format test

format:
	terraform fmt -check -recursive

# Test each Terraform configuration that has tests in its root or tests/ directory.
#
# - @ hides the recipe itself; backslashes join the lines into one shell command.
# - find starts at the repository root and prunes .git, provider caches, and
#   tests/ directories (tests/ belongs to its parent configuration).
# - For the remaining directories, -exec passes batches of paths as arguments
#   to sh -c; the first "sh" supplies the shell's $0, and {} + supplies paths.
# - The outer loop visits each path; the inner loop checks both Terraform test
#   file extensions in the configuration root and its default tests/ directory.
# - [ -f ... ] skips unmatched globs and non-files.
# - Once a test file is found, print the directory and run terraform test there.
# - exit propagates a Terraform failure; break avoids testing a directory twice.
# - $$ passes a literal $ through make to the shell (including shell variables).
test:
	@find . -type d \( -name .git -o -name .terraform -o -name tests \) -prune -o \
		-type d -exec sh -c '\
			for dir do \
				for test_file in "$$dir"/*.tftest.hcl "$$dir"/*.tftest.json \
					"$$dir"/tests/*.tftest.hcl "$$dir"/tests/*.tftest.json; do \
					if [ -f "$$test_file" ]; then \
						echo "Testing $$dir"; \
						terraform -chdir="$$dir" test || exit $$?; \
						break; \
					fi; \
				done; \
			done' sh {} +
