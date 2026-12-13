"""CI gate: weak passwords must be rejected (variant: length 13, symbol required)."""

import sys

from app.security import check_password

WEAK = ["password", "Short1!aaaaa", "NoSymbolHere123", "alllowercase_123", "Admin123!"]
STRONG = ["Hackathon_Team_2026!"]

bad = [p for p in WEAK if check_password(p, 13)["ok"]] + [p for p in STRONG if not check_password(p, 13)["ok"]]
print("policy check:", "FAILED " + str(bad) if bad else "OK")
sys.exit(1 if bad else 0)
