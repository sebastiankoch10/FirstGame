"""Render the upper temple's named parts through the shared contact camera."""

import importlib.util
import os
from pathlib import Path


root=Path(__file__).resolve().parents[1]
source=root.parent/"level1/quellen/render_bausatz_wald.py"
spec=importlib.util.spec_from_file_location("kontaktkamera",source)
contact=importlib.util.module_from_spec(spec)
spec.loader.exec_module(contact)
contact.ROOT=root
contact.TEMP=Path(os.environ["TEMP"])/"FirstGame-TempelBausatz-Panels"

if __name__=="__main__":
    contact.main()
