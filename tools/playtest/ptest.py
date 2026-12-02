"""ptest.py GAME MODE(pad|remote) MINUTES SLOT: play using only that controller's keys."""

import json
import os
import sys
from pathlib import Path

import pmdplay as p

PAD_DEFAULTS = {
    'up': 'e', 'down': 'z', 'left': 'Left', 'right': 'Right',
    'a': 'Space', 'b': 'Return', 'x': 'h', 'y': 'i',
    'lb': 'Left Shift', 'rb': 'Keypad +', 'back': 'Escape', 'start': 'Return',
}


def padkeys(game):
    bindings = dict(PAD_DEFAULTS)
    for item in game['remap'].split(','):
        if item.startswith('pad:') and '=' in item:
            button, key = item[4:].split('=', 1)
            bindings[button] = key

    directions = [bindings.pop(button) for button in ('up', 'down', 'left', 'right')]
    actions = [key for key in dict.fromkeys(bindings.values()) if key not in p.NEVER and key not in directions]
    return directions, actions


def main():
    name, mode, minutes, slot = sys.argv[1:]
    slot = int(slot)
    p.prepare()
    game = p.load_games()[name]
    if mode == 'pad':
        controls = padkeys(game)
    elif mode == 'remote':
        controls = ['Left', 'Right', 'Up', 'Down'], ['Return']
    else:
        raise SystemExit('mode must be pad or remote')

    starts = json.loads(Path(__file__).with_name('starts.json').read_text())
    out = os.path.expanduser(f'~/tmp/playtest/out15/{mode}')
    session = p.Session(game, float(minutes), 18400 + slot, f':{400 + slot}', out, False, slot + 1,
                        device_controls=controls, start_keys=starts.get(name, {}).get(mode))
    notes = session.run(verbose=False)
    if 'error' in notes:
        raise SystemExit(notes['error'])
    print(f"done {name:<10} {mode:<6} keys={notes['keys_sent']} died={notes['died']} "
          f"left={notes['left_game']} stuck={notes['stuck']}", flush=True)


if __name__ == '__main__':
    main()
