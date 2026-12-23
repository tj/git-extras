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

teardown() {
	git config --global --unset-all git-extras.bulk.spacing 2>/dev/null || true
	git config --global --unset-all git-extras.bulk.separator 2>/dev/null || true
}

expected_rule() {
	local ch="$1" width out="" i
	width=$(tput cols 2>/dev/null)
	[[ "$width" =~ ^[0-9]+$ ]] && [ "$width" -gt 0 ] || width="${COLUMNS:-80}"
	[[ "$width" =~ ^[0-9]+$ ]] && [ "$width" -gt 0 ] || width=80
	for ((i = 0; i < width; i++)); do
		out+="$ch"
	done
	printf '%s' "$out"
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

@test "bulk -s/--spacing adds blank line after repo output and --no-spacing disables it" {
	run git bulk -w local -s rev-parse --is-inside-work-tree
	assert_success
	[[ "$output" == *$'\ntrue\n\n'* ]]

	run git bulk -w local --spacing rev-parse --is-inside-work-tree
	assert_success
	[[ "$output" == *$'\ntrue\n\n'* ]]

	run git bulk -w local -s --no-spacing rev-parse --is-inside-work-tree
	assert_success
	[[ "$output" != *$'\n\n'* ]]
}

@test "bulk -d/--divider prints a full-width dash rule before each repository header" {
	local expected
	expected=$(expected_rule '-')

	run git bulk -w local -d rev-parse --is-inside-work-tree
	assert_success
	assert_line "$expected"

	run git bulk -w local --divider rev-parse --is-inside-work-tree
	assert_success
	assert_line "$expected"
}

@test "bulk --separator supports built-in, single-char, multibyte, custom, and disabled styles" {
	run git bulk -w local --separator=line rev-parse --is-inside-work-tree
	assert_success
	assert_line "$(expected_rule '-')"

	run git bulk -w local --separator=dash rev-parse --is-inside-work-tree
	assert_success
	assert_line "$(expected_rule '-')"

	run git bulk -w local --separator=true rev-parse --is-inside-work-tree
	assert_success
	assert_line "$(expected_rule '-')"

	run git bulk -w local --separator=double rev-parse --is-inside-work-tree
	assert_success
	assert_line "$(expected_rule '=')"

	run git bulk -w local --separator=star rev-parse --is-inside-work-tree
	assert_success
	assert_line "$(expected_rule '*')"

	run git bulk -w local --separator=# rev-parse --is-inside-work-tree
	assert_success
	assert_line "$(expected_rule '#')"

	run git bulk -w local --separator=─ rev-parse --is-inside-work-tree
	assert_success
	assert_line "$(expected_rule '─')"

	run env LC_ALL=C git bulk -w local --separator=─ rev-parse --is-inside-work-tree
	assert_success
	assert_line "$(expected_rule '─')"

	run git bulk -w local '--separator==== REPO ===' rev-parse --is-inside-work-tree
	assert_success
	assert_line "=== REPO ==="

	run git bulk -w local --separator=double --separator=none rev-parse --is-inside-work-tree
	assert_success
	refute_line "$(expected_rule '=')"

	run git bulk -w local --separator=double --separator=false rev-parse --is-inside-work-tree
	assert_success
	refute_line "$(expected_rule '=')"

	run git bulk -w local --separator=double --separator= rev-parse --is-inside-work-tree
	assert_success
	refute_line "$(expected_rule '=')"

	run git bulk -w local --separator=double --no-separator rev-parse --is-inside-work-tree
	assert_success
	refute_line "$(expected_rule '=')"
}

@test "bulk --separator requires = for a style and never consumes the next argument" {
	run git bulk -w local --separator rev-parse --is-inside-work-tree
	assert_success
	assert_line "$(expected_rule '-')"
	assert_line "true"

	run git bulk --separator -w local rev-parse --is-inside-work-tree
	assert_success
	assert_line "$(expected_rule '-')"
	assert_line "true"

	run git bulk -w local --separator double rev-parse --is-inside-work-tree
	assert_failure
	assert_line --partial "error: unknown GIT command: double"
}

@test "bulk reads git-extras.bulk.spacing and git-extras.bulk.separator config defaults" {
	git config --global git-extras.bulk.spacing true
	git config --global git-extras.bulk.separator double

	run git bulk -w local rev-parse --is-inside-work-tree
	assert_success
	assert_line "$(expected_rule '=')"
	[[ "$output" == *$'\ntrue\n\n'* ]]

	run git bulk -w local --no-spacing --no-separator rev-parse --is-inside-work-tree
	assert_success
	refute_line "$(expected_rule '=')"
	[[ "$output" != *$'\n\n'* ]]
}

@test "bulk -q/--quiet suppresses separator and spacing output" {
	run git bulk -w local -q -s -d rev-parse --is-inside-work-tree
	assert_success
	refute_line "$(expected_rule '-')"
	refute_line --partial 'executing'
	[[ "$output" != *$'\n\n'* ]]
	assert_output $'Selected single workspace mode in workspace: local\nCore command "rev-parse" accepted.\ntrue\ntrue'
}
