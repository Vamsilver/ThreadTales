# ThreadTales

**Co-op Action-Adventure built with Unreal Engine 5.7 (C++ / GAS / StateTree AI / Motion Matching / Steam & Split-Screen Co-op)**

> **Source-Only Repository:** This public repository contains the complete **C++ source code (`Source/ThreadTales/`)**, project configuration (`Config/`), `Plugins/GASPALS`, and `.uproject` definition for architectural review. Binary assets (`Content/`, `*.uasset`, `*.umap`) are tracked on a private GitLab LFS server.

---

## Gameplay Showreel

> **Watch in Full HD (60 FPS):**  
> **[Watch on YouTube](https://www.youtube.com/watch?v=5FWR5H_m0Uo)** | **[Watch on Google Drive](https://drive.google.com/file/d/1PHn-aUbboQbwkMk6IsxL7PhkfH22Pdaz/view?usp=sharing)**

https://github.com/user-attachments/assets/201c37a5-00c8-4c6c-a6fc-326cbbe4da8e

---

## Team & Ownership Breakdown

ThreadTales was developed by a 2-developer team with architectural mentorship (TeachMeSkills):

| Contributor | Role | Scope of Work |
|---|---|---|
| **Roman Vasilev (`Vamsilver`)** | **Gameplay & Systems Programmer (C++)** | Engineered the C++ gameplay codebase from scratch across **10 modules (203 `.h`/`.cpp` files, ~40.5k lines)**: GAS combat & attribute pipeline, ranged bow ballistics, 3D ledge traversal & climbing kinematics, StateTree enemy AI & 2P threat controller, Steam/split-screen session subsystem, 3D lobby podiums, server-authoritative replication, and event-driven UMG UI + P2 virtual cursor. |
| **Teammate (`SalemFord`)** | **Level Design, Environment & BP Integration** | Level blocking (`LvL_Blocking`), landscape/foliage/materials/decals, environment asset integration, audio setup, and level-side Blueprint trigger/puzzle actors. |
| **Contributor (`Lamapotato`)** | **Creature Asset Integration** | Imported and retargeted insect creature meshes/animations (`Insect_Characters`) and assisted with a traversal angle fix. |

---

## Architecture & Engineered Systems

### 1. GAS Combat, Weapons & Posture Economy (`Abilities/`, `Combat/`, `Data/`)
- **Core GAS Setup:** `UThreadTalesAbilitySystemComponent` and `UThreadTalesAttributeSet` managing replicated `Health`, `MaxHealth`, `Stamina`, `MaxStamina`, `Poise`, and `MaxPoise`, plus server-side meta-attributes (`Damage`, `PoiseDamage`).
- **Parry & Block Resolution:** Server-authoritative parry deflection and guard mitigation handled inside `UThreadTalesAttributeSet::PostGameplayEffectExecute`, triggering stagger and parry counter windows.
- **Native Gameplay Tags & Configs:** Centralized `ThreadTalesGameplayTags` (`NativeGameplayTags`) and data assets (`UThreadTalesPostureConfig`, `UThreadTalesStaminaConfig`, `UThreadTalesBowConfig`).
- **Melee & Defense Abilities:**
  - `UThreadTalesGA_Melee` — combo chains driven by `UAnimNotifyState_ComboWindow`, `UAnimNotifyState_WeaponHitbox`, and `UAnimNotifyState_EarlyLocomotionCancel`, plus dodge/sprint attacks.
  - `UThreadTalesGA_Block` — timed parry window and directional blocking.
  - `UThreadTalesGA_Evade` & `UThreadTalesGA_AirEvade` — 8-directional camera-relative dodges with I-Frames (`State.Combat.Invulnerable`) and early locomotion cancel curves.
  - `UThreadTalesGA_DoubleJump` & `UThreadTalesGA_Interact`.
- **Ranged Bow System & Target Lock:**
  - `AThreadTalesWeapon_Bow` with 3-phase draw tension (`UThreadTalesGA_BowDraw`, `UThreadTalesGA_BowRelease`, `UThreadTalesGA_BowQuickCombo`), `AThreadTalesProjectile_Arrow`, and `UThreadTalesBowTrajectoryComponent` ballistic arc predictor.
  - `AThreadTalesWeapon_Sword` and `AThreadTalesWeapon_Slingshot`.
  - `UThreadTalesTargetLockComponent` with wrap-around circular target switching and distance-scaled reticle tracking.

### 2. Vertical Traversal & Animation Pipeline (`Characters/`, `Animation/`)
- **Modular Climbing Architecture:** `UThreadTalesTraversalComponent` delegates world sensing to `FThreadTalesLedgeDetector`, jump reachability to `ThreadTalesLedgeJumpFinder`, kinematic interpolation to `FThreadTalesClimbingKinematics`, and state execution to `UThreadTalesLedgeClimbingHandler` and `ThreadTalesClimbingTransitions`.
- **Capabilities:** 3D spatial ledge scanning, 8-directional ledge jumps, braced vs. freehang suspension, shimmying, and inner/outer corner transitions with server-validated RPCs.
- **Animation Integration:** `UMotionWarpingComponent` alignment (climbing & contextual interactions), `UThreadTalesMotionMatchingLibrary` (`PoseSearch` + `Chooser` + `Plugins/GASPALS`), `UThreadTalesBowMontageHelper`, `UThreadTalesMirrorAnimHelper`, and custom `AnimNotify`/`AnimNotifyState` tracks.

### 3. Enemy AI & 2P Co-op Threat System (`AI/`, `Characters/`)
- **Perception & Co-op Aggro:** `AThreadTalesAIController` combines `UAIPerceptionComponent` (Sight, Hearing, Damage) with a 2-player `ThreatTable` using composite scoring, hysteresis, and threat decay for dynamic co-op target switching.
- **UE5 StateTree AI:** `AThreadTalesEnemyCharacter` runs `UStateTreeComponent` with custom C++ tasks (`FStateTreeTask_EnemyChaseTarget`, `FStateTreeTask_EnemyStrafeAroundTarget`, `FStateTreeTask_EnemyStagger`, `FStateTreeTask_EnemyPostureBreak`, `EnemyAttackTask`, `EnemyWindupTask`, `EnemyFaceTargetTask`, `EnemyAirTasks`) driven by `UThreadTalesEnemyConfig` (including runtime difficulty scaling and airborne knockdown/juggle handling).
- **Training Sparring Dummy:** `AThreadTalesDummy` with configurable idle/windup/parry-window/strike/recovery state machine for combat calibration.

### 4. Co-op Multiplayer, Sessions, Lobby & World Interactions (`Core/`, `Lobby/`, `Combat/`)
- **Steam & Local Split-Screen Co-op:** `UThreadTalesSessionSubsystem` supports Steam Online 2P sessions (`OnlineSubsystemSteam`, `SteamSockets`, AppID `480` `MatchType` filtering) and local split-screen (`StartLocalCoop`/`StopLocalCoop`, gamepad device offset routing, SteamInput hook release, and role persistence across level travel via `AThreadTalesPlayerState`).
- **Server Authority & Replication:** `DOREPLIFETIME`, `RepNotify`, and Server/Multicast RPCs across attributes, equipment (`UThreadTalesEquipmentComponent`), traversal states, weapons, and world actors.
- **Checkpoints & 3D Lobby:**
  - `AThreadTalesSpawnPoint` — Souls-like bonfire checkpoints with single-active team sync, respawn transforms, and passive GAS health regeneration.
  - `AThreadTalesLobbyPodium` — 3D character pedestals spawning live weapons and rendering to UI via `USceneCaptureComponent2D` Render Targets.
- **Data-Driven World Triggers:** `UThreadTalesInteractableComponent`, `UThreadTalesInteractionConfig`, and `IThreadTalesTriggerableInterface` for replicated levers, doors, chests, and gates with hand IK alignment.

### 5. Event-Driven UMG UI & Gamepad Input (`UI/`, `Input/`)
- **Gameplay HUD & Widgets:** `UThreadTalesHUDWidget` (local player + co-op partner vitals driven by character/ASC delegates), `UThreadTalesStatBarWidget`, `UThreadTalesBowReticleWidget`, `UThreadTalesEnemyOverheadWidget`, `UThreadTalesTargetLockWidget`, `UThreadTalesInteractionPromptWidget`.
- **Menu, Lobby & P2 Virtual Cursor:** `UThreadTalesMenuWidget`, `UThreadTalesLobbyWidget`, `UThreadTalesLobbySlotWidget`, `UThreadTalesUIInputSubsystem`, `FThreadTalesMenuInputProcessor`, and `UThreadTalesVirtualCursor` (screen-space virtual cursor enabling Player 2 gamepad navigation in the local co-op lobby).
- **Tag-Mapped Input:** `UThreadTalesInputConfig`, `UThreadTalesInputComponent`, and `UThreadTalesAbilityInputDispatcher` binding Enhanced Input actions to `GameplayTags`.

---

## Project Structure

```text
ThreadTales/
├── Config/                      # Engine, Game, Input, and GameplayTag configurations
├── Plugins/
│   └── GASPALS/                 # Game Animation Sample / PoseSearch overlay configuration
├── Source/ThreadTales/
│   ├── Abilities/               # ASC, AttributeSet, GameplayEffects, Melee/Bow/Evade/Block GAs
│   ├── AI/                      # AIController (Perception + Threat), EnemyConfig, StateTree tasks
│   ├── Animation/               # Motion Matching helper, Bow montage helper, AnimNotify / States
│   ├── Characters/              # BaseCharacter, Player, Enemy, Dummy, Traversal & Ledge Climbing
│   ├── Combat/                  # Weapons (Sword, Bow, Slingshot), Arrow projectiles, TargetLock, Interactables
│   ├── Core/                    # GameModes, PlayerController, PlayerState, SessionSubsystem, SpawnPoint, Tags
│   ├── Data/                    # DataAssets (BowConfig, InteractionConfig)
│   ├── Input/                   # Tag-mapped Enhanced Input component & config
│   ├── Lobby/                   # 3D Lobby Podiums with Render Target capture
│   ├── UI/                      # HUD, Reticle, Overhead bars, Lobby/Menu widgets, Virtual Cursor
│   ├── ThreadTales.Build.cs     # UE 5.7 module dependencies (GAS, StateTree, PoseSearch, MotionWarping, Steam)
│   └── ThreadTales.*            # Module entry point, log categories, Decal library
├── Build.bat                    # UnrealBuildTool wrapper (Win64 Development Editor)
├── CHANGELOG.md                 # Engineering milestone log
└── ThreadTales.uproject         # Unreal Engine 5.7 project descriptor
```

---

## Notes on Building & Inspecting

- **Engine:** Unreal Engine **5.7**
- **IDE:** JetBrains Rider (recommended) or Visual Studio 2022 (`Win64`)
- **Clone URL:**
  ```bash
  git clone https://github.com/Vamsilver/ThreadTales.git
  ```
- Because binary `.uasset` and `.umap` content is not mirrored to GitHub, this repository is structured for **code inspection and architecture review**. Compiling locally requires the full `Content/` directory from the project's primary LFS repository.

---

## Default Controls (Keyboard & Mouse + Gamepad)

| Action | Input (Keyboard + Mouse) |
|---|---|
| Move | `W`, `A`, `S`, `D` |
| Look | Mouse |
| Jump / Mantle Up | `Space` |
| Drop from Ledge / Crouch | `C` |
| Light Attack | `Left Mouse Button` |
| Aim / Ranged Attack | `Right Mouse Button` |
| Evade (I-Frame) | `Left Shift` / `Alt` |
| Interact | `E` |

*(Full controller support is configured via Enhanced Input Mapping Contexts, including local 2P split-screen gamepad routing and P2 lobby virtual cursor navigation.)*

---

## License

All rights reserved © 2026 ThreadTales Team. Shared publicly for technical portfolio and code review.
