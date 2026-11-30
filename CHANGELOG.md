# Changelog

All notable engineering milestones in **ThreadTales** are documented here.

## [v0.10.0] - 2026-11-04

### Added
- **2P Lobby & Session Architecture (`Core/`, `Lobby/`, `UI/`):**
  - `UThreadTalesSessionSubsystem` with Steam Online sessions (`OnlineSubsystemSteam`, `SteamSockets`, AppID `480` `MatchType` filtering) and local split-screen co-op with gamepad device routing and role persistence across level travel.
  - `AThreadTalesLobbyPodium` 3D character podiums with dynamic weapon equip/unequip previews and `USceneCaptureComponent2D` Render Target feeds.
  - `UThreadTalesVirtualCursor` screen-space virtual cursor for Player 2 gamepad navigation in the local co-op lobby.
- **Checkpoints & HUD:**
  - `AThreadTalesSpawnPoint` bonfire checkpoints with team-wide active sync, respawn handling, and passive GAS health regeneration.
  - `UThreadTalesEnemyOverheadWidget` and `UThreadTalesTargetLockWidget` with circular target switching.

## [v0.9.5] - 2026-10-24

### Added
- **Ranged Bow System & Ballistics (`Abilities/`, `Combat/`, `Data/`):**
  - Three-phase bow draw/hold/release abilities (`GA_BowDraw`, `GA_BowRelease`, `GA_BowQuickCombo`) driven by `UThreadTalesBowConfig`.
  - `AThreadTalesWeapon_Bow`, `AThreadTalesProjectile_Arrow`, and `UThreadTalesBowTrajectoryComponent` ballistic arc predictor.
- **Enemy AI & StateTree (`AI/`):**
  - `AThreadTalesAIController` with `UAIPerceptionComponent` (Sight, Hearing, Damage) and a 2-player co-op `ThreatTable` with hysteresis and decay.
  - Custom C++ `StateTree` tasks for chasing, strafing, windup telegraphs, parry stagger, posture break, and airborne juggle states.
- **Contextual Interactions (`Combat/`, `Data/`):**
  - Replicated `UThreadTalesInteractableComponent` and `IThreadTalesTriggerableInterface` for world mechanisms (levers, doors, chests, gates) with hand IK alignment.

## [v0.9.0] - 2026-09-30

### Added
- **Core Character & GAS Combat (`Abilities/`, `Characters/`):**
  - Unified `AThreadTalesBaseCharacter` hierarchy (`AThreadTalesCharacter`, `AThreadTalesEnemyCharacter`, `AThreadTalesDummy`) with `UThreadTalesAttributeSet` (`Health`, `Stamina`, `Poise`, plus server-side `Damage`/`PoiseDamage` meta-attributes).
  - Combo-window melee attacks (`GA_Melee`), timed parry/block (`GA_Block`), 8-directional I-Frame evade (`GA_Evade`), air evade, and double jump.
- **Vertical Traversal & Animation (`Characters/`, `Animation/`):**
  - Spatial 3D ledge sensing (`FThreadTalesLedgeDetector`), 8-directional jump finder, kinematic interpolation, braced/freehang climbing, shimmying, and `MotionWarping` / `PoseSearch` integration (`UThreadTalesMotionMatchingLibrary`, `GASPALS`).
