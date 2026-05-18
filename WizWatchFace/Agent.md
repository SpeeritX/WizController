# Agent Notes

This project is a Garmin Connect IQ watch app intended to control WiZ lights through a phone companion app. The watch should use Garmin companion communication APIs to send small commands to the phone; the phone app should act as middleware that discovers WiZ bulbs and talks to them over LAN UDP.

## Repository Layout

- `source/WizApp.mc`: Connect IQ app entry point. Creates `WizView` with `WizDelegate`, and exposes `WizGlanceView`.
- `source/WizView.mc`: Main watch view. Currently loads `Rez.Layouts.MainLayout` and delegates redraw to `View.onUpdate`.
- `source/WizDelegate.mc`: Main input delegate. The layout button behavior calls `onButton1()`, which currently transmits `"off"` with `Toybox.Communications.transmit`.
- `source/WizMenuDelegate.mc`: Menu input delegate. Currently logs placeholder menu item selections.
- `source/WizGlanceView.mc`: Glance view. Currently clears the screen to black.
- `resources/layouts/layout.xml`: Main layout. Contains a prompt label and a button with `behavior="onButton1"`.
- `resources/menus/menu.xml`: Main menu with two placeholder items.
- `resources/strings/strings.xml`: App and UI strings.
- `resources/drawables/`: Launcher icon resources.
- `manifest.xml`: Generated Garmin manifest. App type is `watch-app`, min API is `6.0.0`, target product is `fenix843mm`, and `Communications` permission is enabled.
- `monkey.jungle`: Connect IQ project file. Points at `manifest.xml`.

There is also a sibling Android project at `../WizAndroidApp`. It is not inside this watch project, but it is important context for the intended architecture.

## Current State

The watch app is still scaffold-level:

- It can render the default layout.
- It can open a placeholder menu.
- It sends the literal string `"off"` via `Toybox.Communications.transmit` when the main button is pressed.
- It does not yet handle responses from the phone companion app.
- It does not yet model bulb state, selected bulb, brightness, color, scenes, or errors.

The Android sibling app already contains WiZ LAN control logic:

- `../WizAndroidApp/app/src/main/java/com/srithar/wizbulb/WizBulbController.kt`
- Uses UDP port `38899`.
- Discovers bulbs by broadcasting `{"method":"getPilot","params":{}}`.
- Sends power, color, scene, and status commands.
- Represents bulb status with `WizState`.

The Android app currently appears to be a standalone Compose UI app, not yet a Garmin Connect IQ companion service. Future work likely needs to add Garmin mobile SDK integration on Android so it can receive watch messages and call `WizBulbController`.

## Intended Architecture

Keep the watch thin:

1. Watch UI collects a user intent: power toggle, scene, color, brightness, discover, or refresh status.
2. Watch sends a compact command through `Toybox.Communications`.
3. Android companion receives the command.
4. Android companion maps the command to WiZ UDP calls through `WizBulbController`.
5. Android companion sends a small status/result payload back to the watch.
6. Watch updates UI/glance state from the returned result.

Do not try to make the watch talk directly to WiZ bulbs over UDP. The watch app has the `Communications` permission, but the existing LAN/UDP discovery and control belongs on the Android side.

## Suggested Message Contract

Prefer structured dictionaries or compact JSON-like payloads over bare strings such as `"off"`. Keep payloads small and stable.

Example watch-to-phone commands:

```text
{ "type": "power", "value": true }
{ "type": "power", "value": false }
{ "type": "status" }
{ "type": "discover" }
{ "type": "scene", "sceneId": 16 }
{ "type": "color", "r": 255, "g": 0, "b": 0 }
{ "type": "brightness", "value": 75 }
```

Example phone-to-watch responses:

```text
{ "ok": true, "type": "power", "state": true }
{ "ok": true, "type": "status", "state": true, "dimming": 75, "r": 255, "g": 0, "b": 0, "sceneId": 0 }
{ "ok": false, "type": "power", "error": "No bulb selected" }
{ "ok": true, "type": "discover", "bulbs": ["192.168.1.201"] }
```

If implementing this, define constants/helpers for command names instead of scattering string literals across delegates and companion code.

## Garmin / Monkey C Notes

- This is a Connect IQ `watch-app`, not a watch face despite the directory name.
- Use Monkey C syntax and Toybox APIs. Avoid Java/Kotlin assumptions in watch code.
- `Rez.*` resources are generated from XML resources; resource IDs must match between XML and Monkey C references.
- Layout button behaviors are mapped to methods on the active `BehaviorDelegate`.
- `Communications.transmit(...)` is asynchronous; always provide a listener and surface success/failure in UI where possible.
- Keep watch-side work lightweight. Network retries, discovery, and WiZ protocol details should live in the Android companion app.
- Be mindful of device constraints: small screen, limited inputs, limited memory, short interactions.

## Build And Verification

The Garmin SDK CLI tools were not available on this shell PATH during analysis:

```text
monkeyc not found
monkeydo not found
```

If the Garmin Connect IQ SDK is installed and on PATH, typical verification should include:

```sh
monkeyc -f monkey.jungle -o bin/Wiz.prg -d fenix843mm
monkeydo bin/Wiz.prg fenix843mm
```

Depending on local SDK setup, a developer key may be required with `-y path/to/developer_key.der`. The Garmin VS Code extension can also build/run this project from `monkey.jungle`.

For Android companion work, use the sibling project:

```sh
cd ../WizAndroidApp
./gradlew test
./gradlew assembleDebug
```

Only run Android commands from the Android project root.

## Coding Guidelines For Future Agents

- Preserve generated-file warnings in `manifest.xml`. Prefer Garmin tooling or very careful minimal edits for manifest changes.
- Prefer adding small command helpers/classes before expanding UI behavior.
- Keep resources and strings in `resources/` instead of hardcoding user-facing text.
- Use `System.println` only for development diagnostics; important errors should be visible on the watch UI.
- When changing input behavior, update both the XML layout/menu resource and the corresponding delegate.
- When adding companion-message handling, document the message schema in both watch and Android code.
- Do not commit generated `bin/` or `build/` outputs; they are ignored by `.gitignore`.
- There is an unrelated untracked file at `../watch-face-concept-art.svg` observed during analysis. Do not modify or remove it unless the user asks.

## Good Next Steps

1. Replace the bare `"off"` transmit with a typed command helper.
2. Add watch UI actions for on/off and status refresh.
3. Add response handling and watch-side state display.
4. Add Android Garmin companion integration that receives watch commands.
5. Route companion commands into `WizBulbController`.
6. Add a simple selected-bulb persistence story on Android, then expose discover/select from the watch if needed.
