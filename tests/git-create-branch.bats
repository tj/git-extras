# shellcheck shell=bash

source "$BATS_TEST_DIRNAME/test_util.sh"

setup_file() {
	test_util.setup_file
	test_util.install_command create-branch
}

setup() {
	test_util.cd_test
	test_util.git_init
	git commit --allow-empty -m 'initial commit'
	git init --bare "$BATS_TEST_TMPDIR/remote.git" >/dev/null
	git remote add origin "$BATS_TEST_TMPDIR/remote.git"
	git push -u origin main >/dev/null
}

@test "create-branch with a remote publishes and tracks the branch" {
	run git create-branch --remote origin feature
	assert_success

	run git branch --show-current
	assert_output feature
	run git rev-parse --abbrev-ref '@{upstream}'
	assert_output 'origin/feature'
	run git --git-dir="$BATS_TEST_TMPDIR/remote.git" rev-parse --verify refs/heads/feature
	assert_success
}

@test "create-branch tracks an existing remote branch after a rejected push" {
	git checkout --detach
	git commit --allow-empty -m 'remote feature commit'
	local remote_tip
	remote_tip=$(git rev-parse HEAD)
	git push origin HEAD:refs/heads/feature
	git checkout main
	git commit --allow-empty -m 'local main commit'

	run git create-branch --remote origin feature
	assert_success

	run git branch --show-current
	assert_output feature
	run git rev-parse --abbrev-ref '@{upstream}'
	assert_output 'origin/feature'
	run git rev-parse HEAD
	assert_output "$remote_tip"
	run git --git-dir="$BATS_TEST_TMPDIR/remote.git" rev-parse refs/heads/feature
	assert_output "$remote_tip"
}

@test "create-branch with an invalid start point does not publish the current HEAD" {
	run git create-branch --remote origin --from origin/missing feature
	assert_failure

	run git branch --show-current
	assert_output main
	run git show-ref --verify --quiet refs/heads/feature
	assert_failure
	run git --git-dir="$BATS_TEST_TMPDIR/remote.git" show-ref --verify --quiet refs/heads/feature
	assert_failure
}
