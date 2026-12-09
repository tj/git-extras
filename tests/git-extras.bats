# shellcheck shell=bash

source "$BATS_TEST_DIRNAME/test_util.sh"

setup_file() {
	test_util.setup_file
	test_util.install_command extras

	export HOME="$BATS_FILE_TMPDIR/home"
	export XDG_CACHE_HOME="$BATS_FILE_TMPDIR/cache"
	export XDG_CONFIG_HOME="$BATS_FILE_TMPDIR/config"
}

setup() {
	test_util.cd_test
	mkdir -p "$HOME" "$XDG_CACHE_HOME" "$XDG_CONFIG_HOME"
}

@test "prints the installed git-extras version" {
	run git extras --version
	assert_success
	assert_output --regexp '^[0-9]+\.[0-9]+\.[0-9]+'
}

run_windows_update() {
	local fixture_dir="$BATS_TEST_TMPDIR"
	mkdir -p "$fixture_dir/bin" "$fixture_dir/update"
	cat > "$fixture_dir/bash-env" <<'SH'
cd() {
	if [[ $1 == /tmp ]]; then
		builtin cd "$FIXTURE_DIR/update"
	else
		builtin cd "$@"
	fi
}
rm() {
	local path=${!#}
	if [[ $path == /tmp/git-extras ]]; then
		path="$FIXTURE_DIR/update/git-extras"
	fi
	if [[ $path == ./git-extras && $PWD == "$FIXTURE_DIR/update" ]]; then
		path="$FIXTURE_DIR/update/git-extras"
	fi
	[[ $path == "$FIXTURE_DIR/update/git-extras" ]] || return 92
	command rm -rf -- "$path"
}
SH
	cat > "$fixture_dir/bin/git" <<'SH'
#!/usr/bin/env bash
case "$1" in
	clone)
		mkdir git-extras
		printf '#!/usr/bin/env bash\nexit "$INSTALL_STATUS"\n' > git-extras/install.cmd
		chmod +x git-extras/install.cmd
		;;
	rev-list|describe) echo v7.5.0 ;;
	checkout) ;;
	extras) echo 7.5.0 ;;
	*) exit 91 ;;
esac
SH
	printf '#!/usr/bin/env bash\necho MINGW64_NT\n' > "$fixture_dir/bin/uname"
	chmod +x "$fixture_dir/bin/"*

	run env FIXTURE_DIR="$fixture_dir" INSTALL_STATUS="$1" \
		BASH_ENV="$fixture_dir/bash-env" PATH="$fixture_dir/bin:$PATH" \
		bash "$BATS_TEST_DIRNAME/../bin/git-extras" update
}

@test "git extras update on Windows preserves an installer error after cleanup" {
	run_windows_update 37
	assert_failure 37
	refute_output --partial 'updated git-extras'
	[ ! -d "$BATS_TEST_TMPDIR/update/git-extras" ]
}

@test "git extras update on Windows still reports a successful installation" {
	run_windows_update 0
	assert_success
	assert_output --partial 'updated git-extras'
	[ ! -d "$BATS_TEST_TMPDIR/update/git-extras" ]
}
