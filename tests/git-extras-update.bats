#!/usr/bin/env bats

setup() {
  export FIXTURE_DIR="$BATS_TEST_TMPDIR"
  export BASH_ENV="$FIXTURE_DIR/bash-env"
  mkdir -p "$FIXTURE_DIR/bin" "$FIXTURE_DIR/update"
  cat > "$BASH_ENV" <<'SH'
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
  cat > "$FIXTURE_DIR/bin/git" <<'SH'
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
  printf '#!/usr/bin/env bash\necho MINGW64_NT\n' > "$FIXTURE_DIR/bin/uname"
  chmod +x "$FIXTURE_DIR/bin/"*
  export PATH="$FIXTURE_DIR/bin:$PATH"
}

@test "git extras update on Windows preserves an installer error after cleanup" {
  export INSTALL_STATUS=37
  run bash "$BATS_TEST_DIRNAME/../bin/git-extras" update
  [ "$status" -eq 37 ]
  [[ $output != *'updated git-extras'* ]]
  [ ! -d "$FIXTURE_DIR/update/git-extras" ]
}

@test "git extras update on Windows still reports a successful installation" {
  export INSTALL_STATUS=0
  run bash "$BATS_TEST_DIRNAME/../bin/git-extras" update
  [ "$status" -eq 0 ]
  [[ $output == *'updated git-extras'* ]]
  [ ! -d "$FIXTURE_DIR/update/git-extras" ]
}
