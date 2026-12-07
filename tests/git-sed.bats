# shellcheck shell=bash

source "$BATS_TEST_DIRNAME/test_util.sh"

setup_file() {
	test_util.setup_file
	test_util.install_command sed
}

setup() {
	test_util.cd_test
	test_util.git_init
	mkdir -p docs src
	printf '%s\n' 'old value; old value' > docs/example.txt
	printf '%s\n' 'old value' > src/example.txt
	git add .
	git commit -m "Initial commit"
}

@test "replaces every match within a pathspec" {
	run git sed -f g old new -- docs/
	assert_success

	run cat docs/example.txt
	assert_output "new value; new value"

	run cat src/example.txt
	assert_output "old value"
}
