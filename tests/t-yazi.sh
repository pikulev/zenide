#!/usr/bin/env bash
# Enter открывает файл под курсором, даже с выделением в другой папке.
set -u
. "$(dirname "$0")/lib.sh"
trap t_teardown EXIT

echo 't-yazi: открытие файла под курсором'
t_setup
t_load_conf
ln -s "$REPO_ROOT/ide/yazi" "$XDG_CONFIG_HOME/yazi"
mkdir -p "$FIX/prompts" "$FIX/collector"
printf 'OLD_SELECTION\n' > "$FIX/prompts/old.txt"
printf '{"marker":"POSTS_UNDER_CURSOR"}\n' > "$FIX/collector/posts.jsonl"
z window files
ywin="$(t_win yazi)"
yid="$(zt show -wv -t "$ywin" @zenide_yazi_id)"
for _ in $(seq 1 60); do
    t_pane yazi | grep -q 'NOR' && break
    sleep 0.1
done
ya emit-to "$yid" reveal "$FIX/prompts/old.txt"
for _ in $(seq 1 60); do
    t_pane yazi | grep -q 'prompts/old.txt' && break
    sleep 0.1
done
zt send-keys -t "$ywin" Space
sleep 0.2
ya emit-to "$yid" reveal "$FIX/collector/posts.jsonl"
for _ in $(seq 1 60); do
    t_pane yazi | grep -q 'collector/posts.jsonl' && break
    sleep 0.1
done
assert_has 'курсор на posts.jsonl' "$(t_pane yazi)" collector/posts.jsonl
zt send-keys -t "$ywin" Enter
for _ in $(seq 1 60); do
    t_pane hx | grep -q 'NOR' && break
    sleep 0.1
done
assert_has 'Enter открыл файл под курсором' "$(t_pane hx)" POSTS_UNDER_CURSOR
assert_not_has 'Enter не открыл старое выделение' "$(t_pane hx)" OLD_SELECTION

exit "$FAILED"
