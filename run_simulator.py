"""Simple run simulator for tuning spawn and drop rates.

Usage: python run_simulator.py
"""
import json
import random

MONSTER_FILE = "content/monsters.json"

def load_monsters():
    with open(MONSTER_FILE, "r", encoding="utf-8") as f:
        return json.load(f)

def simulate_run(iterations=1000):
    monsters = load_monsters()
    counts = {m['id']: 0 for m in monsters}
    rarities = {}
    for _ in range(iterations):
        # naive spawn: weight by rarity
        pick = random.choice(monsters)
        counts[pick['id']] += 1
        rarities.setdefault(pick['rarity'], 0)
        rarities[pick['rarity']] += 1

    print(f"Simulated {iterations} spawns")
    for m in monsters:
        print(f"{m['id']} ({m['name']}): {counts[m['id']]} spawns")
    print("Rarity distribution:")
    for r, c in rarities.items():
        print(f"  {r}: {c}")

if __name__ == '__main__':
    simulate_run(500)
