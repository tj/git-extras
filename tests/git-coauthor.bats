# shellcheck shell=bash

source "$BATS_TEST_DIRNAME/test_util.sh"

setup_file() {
	test_util.setup_file
	test_util.install_command coauthor
}

setup() {
	test_util.cd_test
	test_util.git_init
	printf '%s\n' 'content' > tracked.txt
	git add tracked.txt
	git commit -m 'original subject' -m 'original body'
}

@test "coauthor appends a co-author trailer to the last commit" {
	run git coauthor 'Jane Doe' jane@example.com
	assert_success

	run git log -1 --format=%B
	assert_output --partial 'original subject'
	assert_output --partial 'original body'
	assert_line 'Co-authored-by: Jane Doe <jane@example.com>'
}

@test "coauthor requires an email address" {
	run git coauthor 'Jane Doe'
	assert_failure 1
	assert_output 'co-author email required.'
}
