# shellcheck shell=bash

source "$BATS_TEST_DIRNAME/test_util.sh"

setup_file() {
	test_util.setup_file
	test_util.install_command delete-branch
}

setup() {
	test_util.cd_test
	test_util.git_init
	git commit --allow-empty -m 'initial commit'
	git init --bare "$BATS_TEST_TMPDIR/remote.git" >/dev/null
	git remote add origin "$BATS_TEST_TMPDIR/remote.git"
	git checkout -b feature
	git push -u origin feature >/dev/null
	git checkout main
}

@test "delete-branch deletes matching local and remote branches" {
	run git delete-branch feature
	assert_success

	run git show-ref --verify refs/heads/feature
	assert_failure
	run git --git-dir="$BATS_TEST_TMPDIR/remote.git" show-ref --verify refs/heads/feature
	assert_failure
}
