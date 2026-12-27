"""With this Orca goes through websites in Hemoglobin by headings, links, tables and lines, as in other browsers. Up to version 48 it
looks for it in ~/.local/share/orca/orca-scripts, and later only beside its own: in orca/scripts, where Python has Orca."""

import orca
from orca.scripts import default, web


class Script(web.Script):
    """What the script for websites leaves to others, the default one does."""


def _both(name):
    return lambda self, *event: getattr(web.Script, name)(self, *event) or getattr(default.Script, name)(self, *event)


for _name in vars(web.Script):
    if _name.startswith(("on", "_on_")) or _name in ("locusOfFocusChanged", "locus_of_focus_changed"):
        setattr(Script, _name, _both(_name))


if getattr(getattr(orca, "orca_platform", None), "version", "").startswith("48."):
    _insert = Script.on_text_inserted

    def _inserted(self, event):
        # Say All can have remembered a status as having no text before its first announcement.
        if event.detail1 == 0:
            self.utilities._treatAsTextObject.pop(hash(event.source), None)
        return _insert(self, event)

    Script.on_text_inserted = _inserted
