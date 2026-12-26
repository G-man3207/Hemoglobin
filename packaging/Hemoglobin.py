"""Orca reads websites in Hemoglobin with this as in other browsers, line by line too. Up to version 48 it looks for it in
~/.local/share/orca/orca-scripts, and later only beside its own: in orca/scripts, where Python has it."""

from orca.scripts import default, web


class Script(web.Script):
    """What the script for websites leaves to others, the default one does."""


def _both(name):
    return lambda self, *event: getattr(web.Script, name)(self, *event) or getattr(default.Script, name)(self, *event)


for _name in vars(web.Script):
    if _name.startswith(("on", "_on_")) or _name in ("locusOfFocusChanged", "locus_of_focus_changed"):
        setattr(Script, _name, _both(_name))
