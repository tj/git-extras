# shellcheck shell=bash

source "$BATS_TEST_DIRNAME/test_util.sh"

setup_file() {
	test_util.setup_file
	test_util.install_command show-graph
}

setup() {
	test_util.cd_test
	test_util.git_init
	git commit --allow-empty -m "Common base"
	git checkout -b feature
	git commit --allow-empty -m "Feature tip"
	git checkout main
	git commit --allow-empty -m "Main tip"
}

@test "shows decorated history from all branches" {
	run git show-graph
	assert_success
	assert_line -p "Feature tip"
	assert_line -p "feature)"
	assert_line -p "Main tip"
}
