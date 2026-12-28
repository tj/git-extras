# shellcheck shell=bash

source "$BATS_TEST_DIRNAME/test_util.sh"

setup_file() {
	test_util.setup_file
	test_util.install_command show-graph
	test_util.install_command show-tree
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

@test "deprecated show-tree produces the same graph as show-graph" {
	assert_equal "$(readlink "$BATS_TEST_DIRNAME/../bin/git-show-tree")" git-show-graph
	run git show-graph
	assert_success
	local graph="$output"

	run git show-tree
	assert_success
	assert_output "$graph"
}
