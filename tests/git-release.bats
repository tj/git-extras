# shellcheck shell=bash

source "$BATS_TEST_DIRNAME/test_util.sh"

setup_file() {
	test_util.setup_file
	test_util.install_command release
}

setup() {
	test_util.cd_test
	git init --bare "$BATS_TEST_TMPDIR/origin.git"
	test_util.git_init
	git commit --allow-empty -m 'initial'
	git remote add origin "$BATS_TEST_TMPDIR/origin.git"
	git push -u origin main
}

@test "release creates a release commit and pushes the tag and branch" {
	run git release 1.2.3 -r origin -m 'Ship it'
	assert_success

	run git log -1 --format=%s
	assert_output 'Ship it'
	run git tag --list 1.2.3
	assert_output '1.2.3'
	run git --git-dir="$BATS_TEST_TMPDIR/origin.git" rev-parse refs/tags/1.2.3
	assert_success
	run git --git-dir="$BATS_TEST_TMPDIR/origin.git" rev-parse refs/heads/main
	local_head=$(git rev-parse main)
	assert_output "$local_head"
}
