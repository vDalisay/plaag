"""Rebuild the lantern_watchman model and its animation review sheets."""
from pathlib import Path
import sys

sys.dont_write_bytecode = True
sys.path.insert(0, str(Path(__file__).resolve().parent))
from ink_folk import build

build('lantern_watchman')
