# shellcheck shell=bash

source "$BATS_TEST_DIRNAME/test_util.sh"

setup_file() {
	test_util.setup_file
	test_util.install_command wip
}

setup() {
	test_util.cd_test
	test_util.git_init
	printf '%s\n' 'keep tracked' > tracked.txt
	git add tracked.txt
	git commit -m "Initial commit"
	printf '%s\n' 'work in progress' >> tracked.txt
	printf '%s\n' 'new work' > untracked.txt
}

@test "commits all tracked and untracked work" {
	run git wip
	assert_success

	run git log -1 --format=%s
	assert_output "WIP"

	run git status --porcelain
	assert_output ""

	run git ls-tree -r --name-only HEAD
	assert_line "tracked.txt"
	assert_line "untracked.txt"
}
