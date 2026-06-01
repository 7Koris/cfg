#!/usr/bin/env fish

set AUDIO_DIR "$HOME/Music/Ambient"
set POLL_INTERVAL 10
set MPV_PID ""

set played_files

function pick_random_file
    set files (find -L $AUDIO_DIR -type f \( -name "*.mp3" -o -name "*.flac" -o -name "*.ogg" -o -name "*.wav" -o -name "*.m4a" \) 2>/dev/null)
    if test (count $files) -eq 0
        echo "No audio files found in $AUDIO_DIR" >&2
        exit 1
    end
    # filter out recently played
    set candidates
    for f in $files
        if not contains $f $played_files
            set candidates $candidates $f
        end
    end
    # if all played, reset
    if test (count $candidates) -eq 0
        set played_files
        set candidates $files
    end
    set chosen $candidates[(random 1 (count $candidates))]
    set played_files $played_files $chosen
    echo $chosen
end

function start_playback
    set file (pick_random_file)
    mpv --no-video --really-quiet --volume=0 --input-ipc-server=$SOCKET "$file" &
    set MPV_PID $last_pid
    for vol in 5 10 15 20 25 30 35 40 45 50 55 60 65 70 75 80 85 90 95 100
        sleep 0.1
        echo '{ "command": ["set_property", "volume", '$vol'] }' | socat - $SOCKET 2>/dev/null
    end
end

function other_audio_playing
    pw-dump 2>/dev/null | python3 -c "
import json, sys
data = json.load(sys.stdin)
for node in data:
    if node.get('type') != 'PipeWire:Interface:Node':
        continue
    props = node.get('info', {}).get('props', {})
    if props.get('media.class') != 'Stream/Output/Audio':
        continue
    if node.get('info', {}).get('state') != 'running':
        continue
    name = props.get('application.name', '')
    if name == 'mpv':
        continue
    if str(props.get('pulse.corked', 'false')).lower() == 'true':
        continue
    print('yes')
    sys.exit(0)
sys.exit(1)
"
end

function start_playback
    set file (pick_random_file)
    mpv --no-video --really-quiet "$file" &
    set MPV_PID $last_pid
end

function stop_playback
    if test -n "$MPV_PID"
        kill $MPV_PID 2>/dev/null
        set MPV_PID ""
    end
end

function is_mpv_running
    if test -z "$MPV_PID"
        return 1
    end
    kill -0 $MPV_PID 2>/dev/null
end

trap stop_playback EXIT INT TERM

while true
    if other_audio_playing
        if is_mpv_running
            stop_playback
        end
    else
        if not is_mpv_running
            start_playback
        end
    end
    sleep $POLL_INTERVAL
end