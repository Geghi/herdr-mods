# Spaces with Pinned

Clone of Herdr's `spaces` sidebar mod (`mods/my-spaces`) that adds a PINNED section above ACTIVE.

- Hover a space row: a pin icon appears on the right. Click it to pin; click again to unpin.
- Pinned spaces with no agent sit in PINNED (above ACTIVE), not under their machine.
- A pinned space that has an agent open moves to ACTIVE; when the agent closes it returns to PINNED.
- PINNED is foldable like ACTIVE; pins are kept in localStorage (`spaces.pinned`), per machine.
- The narrow rail shows no PINNED section.

Use it by pointing a layout's sidebar block at `my-spaces`. Layouts are not synced.
