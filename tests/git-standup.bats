# shellcheck shell=bash

source "$BATS_TEST_DIRNAME/test_util.sh"

setup_file() {
	test_util.setup_file
	test_util.install_command standup
}

setup() {
	test_util.cd_test
	test_util.git_init
	git commit --allow-empty -m "Report recent date"
}

@test "reports matching commits from the requested author and range" {
	run git standup -a Name -d 1 -D iso-strict
	assert_success
	assert_line -p "Report recent date"
	assert_line -p "<Name>"
}
