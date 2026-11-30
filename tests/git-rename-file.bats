# shellcheck shell=bash

source "$BATS_TEST_DIRNAME/test_util.sh"

setup_file() {
	test_util.setup_file
	test_util.install_command rename-file
}

setup() {
	test_util.cd_test
	test_util.git_init
	printf '%s\n' content > old-name.txt
	git add old-name.txt
	git commit -m 'add file'
}

@test "rename-file moves a tracked file and stages the rename" {
	run git rename-file old-name.txt new-name.txt
	assert_success
	assert_output "Successfully renamed 'old-name.txt' to 'new-name.txt'."

	[[ ! -e old-name.txt ]]
	run cat new-name.txt
	assert_output 'content'
	run git status --short
	assert_output --regexp '^R  old-name.txt -> new-name.txt$'
}

@test "rename-file refuses an untracked source" {
	printf '%s\n' new > untracked.txt

	run git rename-file untracked.txt destination.txt
	assert_failure
	assert_output --partial 'is not under version control'
	[[ -e untracked.txt ]]
}
