#!/usr/bin/env python3
"""Dry-run by default. Deletes ONLY YYYY-MM-DD.log files older than retention days.
Explicit --apply required; review selection first. Never traverses symlinks.
"""
import argparse
from datetime import date, datetime
from pathlib import Path
import re
import sys
p=argparse.ArgumentParser()
p.add_argument('--root',required=True,help='Absolute archive directory, not queue directory')
p.add_argument('--days',type=int,default=14)
p.add_argument('--apply',action='store_true')
a=p.parse_args()
root=Path(a.root)
if not root.is_absolute() or not root.is_dir() or root.is_symlink() or a.days<2:
    sys.exit('ERROR: require an existing absolute, non-symlink directory and --days >= 2')
resolved=root.resolve()
if resolved == Path('/') or resolved == Path('/data') or 'rsyslog-queue' in resolved.parts:
    sys.exit('ERROR: unsafe archive root')
pattern=re.compile(r'^(\d{4}-\d{2}-\d{2})\.log$')
cutoff=(date.today().toordinal()-a.days)
for f in sorted(root.rglob('*')):
    if 'rsyslog-queue' in f.parts or f.is_symlink() or not f.is_file(): continue
    m=pattern.fullmatch(f.name)
    if not m: continue
    try: day=date.fromisoformat(m.group(1))
    except ValueError: continue
    if day.toordinal() > cutoff or day >= date.today(): continue
    # Skip files recently modified, even if filename is old.
    if datetime.fromtimestamp(f.stat().st_mtime).date().toordinal() > cutoff: continue
    print(('DELETE' if a.apply else 'DRY-RUN'),f)
    if a.apply: f.unlink()
