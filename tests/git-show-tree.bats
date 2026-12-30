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
	printf '%s\n' "Initial content" > README
	git add README
	git commit -m "Initial commit"
}

@test "deprecated show-tree produces the same graph as show-graph" {
	assert_equal "$(readlink "$BATS_TEST_DIRNAME/../bin/git-show-tree")" git-show-graph
	run git show-graph
	assert_success
	assert_line -p "Initial commit"
	local graph="$output"

	run git show-tree
	assert_success
	assert_output "$graph"
}
