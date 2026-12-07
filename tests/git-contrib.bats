# shellcheck shell=bash

source "$BATS_TEST_DIRNAME/test_util.sh"

setup_file() {
	test_util.setup_file
	test_util.install_command contrib
}

setup() {
	test_util.cd_test
	test_util.git_init
	git config user.name 'Alice Example'
	git config user.email alice@example.com
	printf '%s\n' 'Alice contribution' > contributions.txt
	git add contributions.txt
	git commit -m 'Alice contribution'
	git config user.name 'Bob Example'
	git config user.email bob@example.com
	printf '%s\n' 'Bob contribution' >> contributions.txt
	git add contributions.txt
	git commit -m 'Bob contribution'
}

@test "contrib lists commits matching an author query" {
	run git contrib alice@example.com
	assert_success
	assert_output --partial 'Alice Example (1):'
	assert_output --partial 'Alice contribution'
	refute_output --partial 'Bob contribution'
}
