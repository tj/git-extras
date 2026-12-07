# shellcheck shell=bash

source "$BATS_TEST_DIRNAME/test_util.sh"

setup_file() {
	export GIT_DIR="$BATS_FILE_TMPDIR/inherited.git"
	export GIT_WORK_TREE="$BATS_FILE_TMPDIR/inherited-work-tree"
	export GIT_INDEX_FILE="$BATS_FILE_TMPDIR/inherited-index"
	export GIT_COMMON_DIR="$BATS_FILE_TMPDIR/inherited-common"
	export GIT_CONFIG_COUNT=1
	export GIT_CONFIG_KEY_0=core.worktree
	export GIT_CONFIG_VALUE_0="$BATS_FILE_TMPDIR/inherited-work-tree"
	export GIT_GRAFT_FILE="$BATS_FILE_TMPDIR/inherited-grafts"
	export TMPDIR=/tmp

	test_util.setup_file
}

@test "setup_file resets inherited repository state and isolates temporary files" {
	[[ -z "${GIT_DIR+x}" ]]
	[[ -z "${GIT_WORK_TREE+x}" ]]
	[[ -z "${GIT_INDEX_FILE+x}" ]]
	[[ -z "${GIT_COMMON_DIR+x}" ]]
	[[ -z "${GIT_CONFIG_COUNT+x}" ]]
	[[ -z "${GIT_CONFIG_KEY_0+x}" ]]
	[[ -z "${GIT_CONFIG_VALUE_0+x}" ]]
	[[ -z "${GIT_GRAFT_FILE+x}" ]]
	assert_equal "$TMPDIR" "$BATS_FILE_TMPDIR/tmp"
	assert [ -d "$TMPDIR" ]
}
