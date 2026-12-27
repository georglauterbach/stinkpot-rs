//! Runs the Bash hook in an interactive shell

use ::std::{env, fs, io::Write as _, path, process};

#[test]
#[expect(clippy::expect_used, reason = "tests panic on setup failure")]
fn hook_records_commands_with_their_own_status() {
    let binary = path::Path::new(env!("CARGO_BIN_EXE_stinkpot"));
    let directory = env::temp_dir().join(format!("stinkpot-hook-test-{}", process::id()));
    fs::create_dir_all(&directory).expect("create scratch directory");
    let database = directory.join("history.sqlite");
    let history = directory.join("bash_history");

    let run = |history_control: &str, commands: &str| {
        let _ = fs::remove_file(&database);
        fs::write(&history, "#100\nfrom an old session\n").expect("write history file");

        let binary_directory = binary.parent().expect("binary has a parent directory");
        let search_path = env::var("PATH").expect("PATH is set");
        let mut shell = process::Command::new("bash")
            .args(["--noprofile", "--norc", "-i"])
            .env("HOME", &directory)
            .env("HISTFILE", &history)
            .env("HISTCONTROL", history_control)
            .env(
                "PATH",
                format!("{}:{search_path}", binary_directory.display()),
            )
            .env("STINKPOT_DB_FILE", &database)
            .env_remove("PROMPT_COMMAND")
            .stdin(process::Stdio::piped())
            .stdout(process::Stdio::null())
            .stderr(process::Stdio::null())
            .spawn()
            .expect("start bash");
        let mut stdin = shell.stdin.take().expect("stdin is piped");
        write!(stdin, " source <(stinkpot init bash)\n\n{commands}\n").expect("send commands");
        drop(stdin);
        shell.wait().expect("wait for bash");

        let output = process::Command::new(binary)
            .arg("list")
            .env("STINKPOT_DB_FILE", &database)
            .output()
            .expect("list history");
        let output = String::from_utf8(output.stdout).expect("output is UTF-8");
        let mut entries: Vec<String> = output
            .lines()
            .filter_map(|line| line.split_once("  ").map(|(_, entry)| entry.to_owned()))
            .collect();
        entries.sort_unstable();
        entries
    };

    // the second run of a repeated command updates its exit status, an empty line does not
    let repeated = "test -e marker\ntouch marker\ntest -e other\n\n: > other\n\
                    [ -e third ] || ! : > third\n[ -e third ] || ! : > third\nfalse\n\n";
    let expected = [
        "(0)  : > other",
        "(0)  [ -e third ] || ! : > third",
        "(0)  touch marker",
        "(1)  false",
        "(1)  test -e marker",
        "(1)  test -e other",
    ];
    for history_control in ["ignoreboth", "ignoredups", "erasedups", ""] {
        for file in ["marker", "other", "third"] {
            let _ = fs::remove_file(directory.join(file));
        }
        let commands = format!("cd \"${{HOME}}\"\n{repeated}");
        let entries = run(history_control, &commands);
        let entries: Vec<&str> = entries
            .iter()
            .map(String::as_str)
            .filter(|entry| !entry.contains("cd ") && !entry.contains("source "))
            .collect();
        assert_eq!(entries, expected, "HISTCONTROL={history_control}");
    }

    // a hidden command is neither recorded nor mistaken for a re-run (except with `ignoreboth`)
    assert_eq!(run("ignorespace", "true\n false\n"), ["(0)  true"]);

    let _ = fs::remove_dir_all(&directory);
}
