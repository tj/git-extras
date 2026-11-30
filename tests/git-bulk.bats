# shellcheck shell=bash

source "$BATS_TEST_DIRNAME/test_util.sh"

setup_file() {
	test_util.setup_file
	test_util.install_command bulk
}

setup() {
	test_util.cd_test
	TERM=xterm
	export TERM

	mkdir -p workspace/one workspace/two
	git -C workspace/one init --initial-branch main >/dev/null
	git -C workspace/two init --initial-branch main >/dev/null

	run git bulk --addworkspace local "$BATS_TEST_TMPDIR/workspace"
	assert_success
}

@test "bulk runs a git command in every repository in a workspace" {
	run git bulk --quiet -w local config test.bulk-marker applied
	assert_success

	run git -C workspace/one config --get test.bulk-marker
	assert_output applied
	run git -C workspace/two config --get test.bulk-marker
	assert_output applied
}

@test "bulk lists and removes registered workspaces" {
	run git bulk --listall
	assert_success
	assert_output --partial "bulkworkspaces.local $BATS_TEST_TMPDIR/workspace"

	run git bulk --removeworkspace local
	assert_success
	run git bulk --listall
	assert_failure
	assert_output ''
}
