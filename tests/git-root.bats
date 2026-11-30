# shellcheck shell=bash

source "$BATS_TEST_DIRNAME/test_util.sh"

setup_file() {
	test_util.setup_file
	test_util.install_command root
}

setup() {
	test_util.cd_test
	test_util.git_init
}

@test "prints the repository root and the path relative to it" {
	local root
	root=$(git rev-parse --show-toplevel)
	mkdir -p nested/deeper
	cd nested/deeper

	run git root
	assert_success
	assert_output "$root"

	run git root --relative
	assert_success
	assert_output "nested/deeper/"
}
