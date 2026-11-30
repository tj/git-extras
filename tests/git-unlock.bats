# shellcheck shell=bash

source "$BATS_TEST_DIRNAME/test_util.sh"

setup_file() {
	test_util.setup_file
	test_util.install_command unlock
}

setup() {
	test_util.cd_test
	test_util.git_init
	printf '%s\n' 'original' > config.yml
	git add config.yml
	git commit -m "Initial commit"
	git update-index --skip-worktree config.yml
	printf '%s\n' 'local value' > config.yml
}

@test "clears the skip-worktree flag so local changes are visible" {
	run git unlock config.yml
	assert_success

	run git status --short
	assert_success
	assert_output " M config.yml"
}
