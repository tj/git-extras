# shellcheck shell=bash

source "$BATS_TEST_DIRNAME/test_util.sh"

setup_file() {
	test_util.setup_file
	test_util.install_command cp
}

setup() {
	test_util.cd_test
	test_util.git_init
	printf '%s\n' 'history to preserve' > original.txt
	git add original.txt
	git commit -m 'add original file'
	original_commit=$(git rev-parse HEAD)
}

@test "cp creates a copy while retaining the original and its history" {
	run git cp original.txt copies/copy.txt
	assert_success

	run cat copies/copy.txt
	assert_output 'history to preserve'
	run cat original.txt
	assert_output 'history to preserve'
	run git log --all --follow --format=%s -- copies/copy.txt
	assert_output --partial '--Duplicate original.txt history into copies/copy.txt'

	run git blame --line-porcelain copies/copy.txt
	assert_output --partial "$original_commit"
}

@test "cp refuses to overwrite an existing destination" {
	printf '%s\n' 'existing' > destination.txt

	run git cp original.txt destination.txt
	assert_failure 40
	assert_output --partial 'destination.txt already exists.'
	run cat destination.txt
	assert_output existing
}
