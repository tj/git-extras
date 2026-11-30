# shellcheck shell=bash

source "$BATS_TEST_DIRNAME/test_util.sh"

setup_file() {
	test_util.setup_file
	test_util.install_command rename-remote
}

setup() {
	test_util.cd_test
	test_util.git_init
	git remote add upstream "$BATS_TEST_TMPDIR/upstream.git"
	git remote add origin "$BATS_TEST_TMPDIR/origin.git"
}

@test "rename-remote replaces a conflicting remote name" {
	run git rename-remote upstream origin
	assert_success

	run git remote get-url origin
	assert_output "$BATS_TEST_TMPDIR/upstream.git"
	run git remote get-url upstream
	assert_failure
}

@test "rename-remote rejects an unknown source remote" {
	run git rename-remote missing renamed
	assert_failure
	assert_output "remote missing doesn't exist"
}
