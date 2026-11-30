# shellcheck shell=bash

source "$BATS_TEST_DIRNAME/test_util.sh"

setup_file() {
	test_util.setup_file
	test_util.install_command delete-tag
}

setup() {
	test_util.cd_test
	test_util.git_init
	git commit --allow-empty -m 'initial commit'
	git init --bare "$BATS_TEST_TMPDIR/remote.git" >/dev/null
	git remote add origin "$BATS_TEST_TMPDIR/remote.git"
	git tag v1
	git tag v2
	git push origin refs/tags/v1 refs/tags/v2 >/dev/null
}

@test "delete-tag deletes multiple local and remote tags" {
	run git delete-tag v1 v2
	assert_success

	run git tag --list
	assert_output ''
	run git --git-dir="$BATS_TEST_TMPDIR/remote.git" tag --list
	assert_output ''
}
