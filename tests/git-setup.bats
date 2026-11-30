# shellcheck shell=bash

source "$BATS_TEST_DIRNAME/test_util.sh"

setup_file() {
	test_util.setup_file
	test_util.install_command setup
}

setup() {
	test_util.cd_test
	git config --global user.name "Name"
	git config --global user.email "name@example.com"
}

@test "creates a repository and commits its existing files" {
	mkdir project
	printf '%s\n' 'initial content' > project/README

	run git setup -m "Bootstrap project" project
	assert_success

	run git -C project log -1 --format=%s
	assert_output "Bootstrap project"

	run git -C project ls-tree -r --name-only HEAD
	assert_output "README"

	run cat project/README
	assert_output "initial content"
}
