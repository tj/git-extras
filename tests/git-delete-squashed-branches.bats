# shellcheck shell=bash

source "$BATS_TEST_DIRNAME/test_util.sh"

setup_file() {
	test_util.setup_file
	test_util.install_command delete-squashed-branches
}

setup() {
	test_util.cd_test
	test_util.git_init
	printf '%s\n' original > file
	git add file
	git commit -m 'initial commit'
	git checkout -b squashed-feature
	printf '%s\n' changed >> file
	git commit -am 'feature change'
	git checkout main
	printf '%s\n' changed >> file
	git commit -am 'squash feature change'
}

@test "delete-squashed-branches deletes branches whose changes match the target" {
	run git delete-squashed-branches --proceed
	assert_success

	run git branch --list squashed-feature
	assert_output ''
	run git branch --show-current
	assert_output main
}
