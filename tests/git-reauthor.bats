# shellcheck shell=bash

source "$BATS_TEST_DIRNAME/test_util.sh"

setup_file() {
	test_util.setup_file
	test_util.install_command reauthor
}

setup() {
	test_util.cd_test
	test_util.git_init
	printf '%s\n' content > file.txt
	git add file.txt
	GIT_AUTHOR_NAME='Old Name' GIT_AUTHOR_EMAIL='old@example.com' \
	GIT_COMMITTER_NAME='Old Name' GIT_COMMITTER_EMAIL='old@example.com' \
		git commit -m 'old identity'
}

@test "reauthor rewrites matching author and committer identities" {
	FILTER_BRANCH_SQUELCH_WARNING=1 run git reauthor \
		--old-email old@example.com --correct-name 'New Name' \
		--correct-email new@example.com
	assert_success

	run git log -1 --format='%an <%ae>'
	assert_output 'New Name <new@example.com>'
	run git log -1 --format='%cn <%ce>'
	assert_output 'New Name <new@example.com>'
}

@test "reauthor can rewrite only the committer identity" {
	FILTER_BRANCH_SQUELCH_WARNING=1 run git reauthor \
		--old-email old@example.com --correct-name 'Committer Name' \
		--correct-email committer@example.com --type committer
	assert_success

	run git log -1 --format='%an <%ae>'
	assert_output 'Old Name <old@example.com>'
	run git log -1 --format='%cn <%ce>'
	assert_output 'Committer Name <committer@example.com>'
}
