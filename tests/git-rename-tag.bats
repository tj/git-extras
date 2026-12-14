# shellcheck shell=bash

source "$BATS_TEST_DIRNAME/test_util.sh"

setup_file() {
	test_util.setup_file
	test_util.install_command rename-tag
}

setup() {
	test_util.cd_test
	git init --bare "$BATS_TEST_TMPDIR/origin.git"
	test_util.git_init
	git commit --allow-empty -m 'initial'
	git remote add origin "$BATS_TEST_TMPDIR/origin.git"
	git tag old-tag
	git push origin old-tag
}

@test "rename-tag replaces a tag locally and remotely" {
	run git rename-tag old-tag new-tag
	assert_success

	run git tag --list
	assert_output 'new-tag'
	run git --git-dir="$BATS_TEST_TMPDIR/origin.git" tag --list
	assert_output 'new-tag'
}

@test "rename-tag preserves the old tags when the local destination exists" {
	git tag new-tag

	run git rename-tag old-tag new-tag
	assert_failure

	run git rev-parse --verify refs/tags/old-tag
	assert_success
	run git --git-dir="$BATS_TEST_TMPDIR/origin.git" tag --list
	assert_output 'old-tag'
}

@test "rename-tag preserves the old tags when the destination push is rejected" {
	git commit --allow-empty -m 'different revision'
	git tag new-tag
	git push origin new-tag
	git tag -d new-tag

	run git rename-tag old-tag new-tag
	assert_failure

	run git rev-parse --verify refs/tags/old-tag
	assert_success
	run git --git-dir="$BATS_TEST_TMPDIR/origin.git" rev-parse --verify refs/tags/old-tag
	assert_success
}
