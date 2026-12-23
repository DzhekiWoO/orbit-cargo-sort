# Orbit Cargo Sort (MVP)

3D sci-fi cargo sorting prototype built with **Godot 4.8**.

Created as a practical sandbox for Game QA portfolio: demonstrating understanding of game engine architecture (signals, resources, collisions, UI), manual test design (checklists/test cases), and future test automation (GUT).

## Features
- Click-to-select & click-to-place sorting mechanic (`Energy`, `O2`, `Fuel`).
- Spawn system with minimum distance check to prevent overlapping hitboxes.
- Smooth `Tween` animation placing cargo into grid slots on matching shelves.
- Shelf completion highlight, `Label3D` counters, and full level reset via `Restart` button.

## Project Structure
- `features/cargo_item/` — cargo item scene (`Area3D`) and `CargoData` (`Resource`).
- `features/shelf/` — target shelf with slot layout and `Label3D` counter.
- `features/warehouse_game/` — main orchestrator scene connecting signals, spawning, and HUD.
- `resources/` — `.tres` cargo definitions (`energy_cell`, `fuel_canister`, `oxygen_tank`).

## QA Artifacts
Test checklist and bug reports are maintained in the main QA portfolio repository:
👉 [game-qa-portfolio](https://github.com/DzhekiWoO/game-qa-portfolio)

## How to Run
1. Open **Godot 4.8**.
2. Import `project.godot`.
3. Run `res://features/warehouse_game/warehouse.tscn` (`F6`).
