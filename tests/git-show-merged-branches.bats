# shellcheck shell=bash

source "$BATS_TEST_DIRNAME/test_util.sh"

setup_file() {
	test_util.setup_file
	test_util.install_command show-merged-branches
}

setup() {
	test_util.cd_test
	test_util.git_init
	git commit --allow-empty -m "Initial commit"
	git branch merged-work
	git checkout -b unmerged-work
	git commit --allow-empty -m "Unmerged work"
	git checkout main
}

@test "lists merged branches and excludes the default branch" {
	run git show-merged-branches
	assert_success
	assert_output "merged-work"
}
