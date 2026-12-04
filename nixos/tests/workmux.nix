{ pkgs, ... }:

{
  name = "workmux";
  meta.maintainers = pkgs.workmux.meta.maintainers;

  nodes.machine = {
    imports = [ ./common/user-account.nix ];

    programs.tmux = {
      enable = true;
      # /run/user/1000 does not outlive a `su -l alice` call, so the socket would vanish
      secureSocket = false;
    };
    programs.git = {
      enable = true;
      config.user = {
        name = "Alice Foobar";
        email = "alice@localhost";
      };
    };

    environment.systemPackages = [
      pkgs.workmux
      # Types "$@" at the prompt of tmux window main:runner, so the command gets
      # TMUX/TMUX_PANE the way a user's would. Mirrors its stdout, stderr and exit status.
      (pkgs.writeShellScriptBin "in-tmux" ''
        set -eu
        dir=$(mktemp -d)
        chan=''${dir##*/}
        printf '%q ' "$@" > "$dir/cmd"
        # stdin is /dev/null so workmux's first-run nerdfont prompt cannot block
        tmux send-keys -t main:runner -l "bash $dir/cmd </dev/null >$dir/out 2>$dir/err; echo \$? >$dir/rc; tmux wait-for -S $chan"
        tmux send-keys -t main:runner Enter
        timeout 60 tmux wait-for "$chan" || { tmux capture-pane -p -t main:runner >&2; exit 1; }
        cat "$dir/err" >&2
        cat "$dir/out"
        exit "$(cat "$dir/rc")"
      '')
    ];
  };

  testScript = ''
    import json
    import shlex

    def as_alice(cmd):
        return "su -l alice -c " + shlex.quote(cmd)

    def alice(cmd):
        return machine.succeed(as_alice(cmd))

    def workmux(*args):
        return alice("in-tmux workmux " + shlex.join(args))

    def worktrees():
        return {w["branch"]: w for w in json.loads(workmux("list", "--json"))}

    window_open = as_alice("tmux list-windows -t main -F '#{window_name}' | grep -qx wm-feature")

    machine.wait_for_unit("multi-user.target")
    alice("git init -q -b main repo && git -C repo commit -q --allow-empty -m init")
    alice("tmux new-session -d -s main -n runner -c ~/repo")

    with subtest("add creates a worktree and opens a tmux window in it"):
        workmux("add", "feature")
        machine.wait_until_succeeds(window_open)
        wt = worktrees()["feature"]
        assert wt["is_open"], wt
        path = wt["path"]
        cwd = alice("tmux display-message -p -t main:wm-feature '#{pane_current_path}'").strip()
        assert cwd == path, f"{cwd} != {path}"

    with subtest("close keeps the worktree and open brings its window back"):
        workmux("close", "feature")
        machine.wait_until_fails(window_open)
        machine.succeed(f"test -d {path}")
        assert not worktrees()["feature"]["is_open"]
        workmux("open", "feature")
        machine.wait_until_succeeds(window_open)
        assert worktrees()["feature"]["is_open"]

    with subtest("merge puts the branch on main and removes worktree, branch and window"):
        alice(f"cd {path} && echo hi > feature.txt && git add feature.txt && git commit -qm 'feature work'")
        workmux("merge", "feature")
        machine.wait_until_fails(window_open)
        machine.wait_until_succeeds(f"test ! -e {path}")
        alice("git -C repo log --format=%s main | grep -qx 'feature work'")
        machine.fail(as_alice("git -C repo rev-parse --verify -q refs/heads/feature"))
        assert list(worktrees()) == ["main"], worktrees()
  '';
}
