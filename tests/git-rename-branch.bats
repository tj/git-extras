# shellcheck shell=bash

source "$BATS_TEST_DIRNAME/test_util.sh"

setup_file() {
	test_util.setup_file
	test_util.install_command rename-branch
}

setup() {
	test_util.cd_test
	git init --bare "$BATS_TEST_TMPDIR/origin.git"
	test_util.git_init
	git commit --allow-empty -m 'initial'
	git remote add origin "$BATS_TEST_TMPDIR/origin.git"
	git push -u origin main
	git checkout -b old-name
	git commit --allow-empty -m 'feature'
	git push -u origin old-name
}

@test "rename-branch renames the current local and tracked remote branch" {
	run git rename-branch new-name
	assert_success

	run git branch --show-current
	assert_output 'new-name'
	run git config branch.new-name.remote
	assert_output 'origin'
	run git --git-dir="$BATS_TEST_TMPDIR/origin.git" show-ref --verify --quiet refs/heads/new-name
	assert_success
	run git --git-dir="$BATS_TEST_TMPDIR/origin.git" show-ref --verify --quiet refs/heads/old-name
	assert_failure
}
