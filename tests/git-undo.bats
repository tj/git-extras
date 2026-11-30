# shellcheck shell=bash

source "$BATS_TEST_DIRNAME/test_util.sh"

setup_file() {
	test_util.setup_file
	test_util.install_command undo
}

setup() {
	test_util.cd_test
	test_util.git_init
	printf '%s\n' 'initial' > tracked.txt
	git add tracked.txt
	git commit -m "Initial commit"
	printf '%s\n' 'change' >> tracked.txt
	git commit -am "Second commit"
}

@test "removes the latest commit while keeping its changes staged" {
	run git undo
	assert_success

	run git log -1 --format=%s
	assert_output "Initial commit"

	run git diff --cached --name-only
	assert_output "tracked.txt"

	run cat tracked.txt
	assert_output $'initial\nchange'
}
