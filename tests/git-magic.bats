# shellcheck shell=bash

source "$BATS_TEST_DIRNAME/test_util.sh"

setup_file() {
	test_util.setup_file
	test_util.install_command magic
}

setup() {
	test_util.cd_test
	test_util.git_init
	git commit --allow-empty -m 'initial'
}

@test "magic stages all files and records the staged summary" {
	printf '%s\n' new > new.txt
	printf '%s\n' tracked > tracked.txt
	git add tracked.txt

	run bash -c "printf '\n' | git magic -a"
	assert_success

	run git status --porcelain
	assert_output ''
	run git show --format=%B --no-patch
	assert_output --partial 'A  new.txt'
	assert_output --partial 'A  tracked.txt'
}

@test "magic reports when there is nothing to stage" {
	run git magic -a
	assert_success
	assert_output 'No changes to commit'
}
