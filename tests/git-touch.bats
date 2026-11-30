# shellcheck shell=bash

source "$BATS_TEST_DIRNAME/test_util.sh"

setup_file() {
	test_util.setup_file
	test_util.install_command touch
}

setup() {
	test_util.cd_test
	test_util.git_init
	git commit --allow-empty -m "Initial commit"
}

@test "creates files and stages them" {
	run git touch first.txt second.txt
	assert_success
	assert_file_exists first.txt
	assert_file_exists second.txt

	run git diff --cached --name-only
	assert_success
	assert_line "first.txt"
	assert_line "second.txt"
}
