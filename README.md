<p align="center">
  <img src="docs/images/splash.png" alt="TvNotify: Control4 notifications on Android TVs (illustration)" width="100%">
</p>

<p align="center">
  <a href="../../releases/latest"><img src="https://img.shields.io/github/v/release/ThePopolou/TvNotify?label=version&color=0288d1" alt="Latest version"></a>
  <img src="https://img.shields.io/badge/Control4%20OS-3.3%2B-455a64" alt="Control4 OS 3.3+">
  <img src="https://img.shields.io/badge/requires-TvOverlay-03a9f4" alt="Requires TvOverlay">
</p>

<p align="center">
  <b>Pop-up notifications, camera snapshots and status badges on every Android TV in a Control4 home.</b><br>
  <a href="#-download">Download</a> ·
  <a href="#-quick-start">Quick start</a> ·
  <a href="#-screenshots">Screenshots</a> ·
  <a href="#-how-it-works">How it works</a> ·
  <a href="#-faq">FAQ</a> ·
  <a href="#-licence">Licence</a>
</p>

---

## ✨ What it does

TvNotify is a pair of Control4 DriverWorks drivers for the [TvOverlay](https://github.com/gugutab/TvOverlay) app on Android TV and Google TV devices.


| Feature | Details |
|---|---|
| 🔔&nbsp;**Notifications&nbsp;&amp;&nbsp;alerts** | Title, message, icon and colour, in any corner. 14 ready-made alert styles: doorbell, motion, water leak, package and more. Close a popup early with *Dismiss Notification*. |
| 📷&nbsp;**Camera&nbsp;snapshots** | Show a still or live stream from any Control4 camera, including cameras on an NVR. The camera's own address and login are read automatically. Built-in formats for Hikvision, Dahua / Amcrest, Foscam, Reolink and Axis, plus your own. |
| 📌&nbsp;**Status&nbsp;badges** | Small fixed badges such as *Garage open* that stay on screen until cleared, or expire on a timer. |
| 📱&nbsp;**TV&nbsp;Notifications&nbsp;page** | Send from the Control4 app on iOS and Android: one tap for saved messages, or type your own. See every popup and badge on screen and where, with a live countdown, and dismiss or clear it early. Tap any TV to see what's on it or mute it, and send anything again from History. Works in light and dark mode. |
| 🔕&nbsp;**Per&#8209;TV&nbsp;mute** | Mute any TV for 30 min, 1 hr, 2 hrs, a custom time or until unmuted. Fire / Smoke, Water Leak and Security alerts still get through by default, and badges always show. |
| 🏠&nbsp;**Whole&#8209;home&nbsp;targeting** | One Controller for up to 12 TVs, with up to 6 subgroups such as *Upstairs* or *Kids' rooms*, and online status for each TV. It can add and connect the room drivers for your TVs in one step. |
| ⚙️&nbsp;**Programming** | Send from any event: doorbell pressed, motion detected, alarm armed. Up to 20 saved presets, each sent with one command. Events, variables, Conditionals and Loops for messages, badges and TV status. |
| 🌡️&nbsp;**Live&nbsp;values** | Put the current value of any Control4 variable into a message, e.g. *Lounge is 21.5°C* or *Kitchen – TV is back online*. |
| 🔌&nbsp;**Other&nbsp;drivers** | Your own Control4 drivers can send through TvNotify with `C4:SendToDevice`, using the same commands as Programming. |


## 📸 Screenshots

<p align="center">
  <img src="docs/images/tvnotify_page.gif" alt="TV Notifications page in the Control4 app: the Simple view scrolling a long room list, and the Advanced view opening a TV's panel, then On screen now and History" width="720">
</p>

<p align="center">
  <b>Simple</b>: what's on screen and where, one-tap quick messages and a free-text box &nbsp;·&nbsp;<br>
  <b>Advanced</b>: tap a TV to see what's on it, dismiss or clear it, or mute it; On screen now and History to send again; pick TVs and message type, then save it as a preset
</p>

<p align="center"><i>What it looks like on the TV (illustrations):</i></p>

| | |
|:---:|:---:|
| <img src="docs/images/features/live_temperature.png" alt="Live values: The Master Bedroom is 23°C (illustration)" width="400"> | <img src="docs/images/features/tv_online.png" alt="Member Online: The Kitchen TV is now online (illustration)" width="400"> |
| <img src="docs/images/features/oven_timer.png" alt="Sent by another driver: Oven timer, 5 minutes left (illustration)" width="400"> | <img src="docs/images/features/alarm_zone.png" alt="Security alert with the zone name (illustration)" width="400"> |
| <img src="docs/images/features/water_leak.png" alt="Ready-made Water Leak alert (illustration)" width="400"> | <img src="docs/images/features/badge_garage.png" alt="Garage open badge (illustration)" width="400"> |
| <img src="docs/images/features/dismiss_before.png" alt="Doorbell alert: someone is at the front door (illustration)" width="400"> | <img src="docs/images/features/dismiss_after.png" alt="Dismiss Notification: the doorbell alert closed early (illustration)" width="400"> |
| <img src="docs/images/features/camera_snapshot.png" alt="Camera snapshot: someone is at the Front Door (illustration)" width="400"> | <img src="docs/images/features/camera_stream.gif" alt="Live camera stream: a visitor walking past the Front Door camera (illustration)" width="400"> |

## 🧩 How it works

```mermaid
flowchart LR
  A["[Control4 app]<br/>TV Notifications page"]
  P["[Programming]<br/>doorbell/motion/alarms"]
  K["[CCTV Source]<br/>Cameras / NVR"]
  C["TvNotify<br/>Controller"]
  subgraph RD[" "]
    R1["Room driver<br/>Kitchen"]
    R2["Room driver<br/>Bedroom"]
    R3["Room driver<br/>Living Room"]
  end
  subgraph TVs["TV endpoints"]
    T1["[TvOverlay]<br/>on Android TV"]
    T2["[TvOverlay]<br/>on Android TV"]
    T3["[TvOverlay]<br/>on Android TV"]
  end
  P --> C
  A --> C
  K -. snapshot .-> R3
  C --> R1
  C --> R2
  C --> R3
  R1 --> T1
  R2 --> T2
  R3 --> T3
  classDef tv fill:#0288d1,stroke:#1b2329,stroke-width:4px,color:#ffffff
  class T1,T2,T3 tv
  style TVs fill:none,stroke:#0288d1,stroke-dasharray:4 3
  style RD fill:none,stroke:none
```

| Driver | File | Role |
|---|---|---|
| **TvNotify for Android TV** (room driver) | `tvnotify_android_tv.c4z` | One per TV. Talks to TvOverlay on the TV endpoint over its REST API (port 5001). Can be used on its own. |
| **TvNotify Controller** | `tvnotify_controller.c4z` | Sends to several room drivers at once, holds the presets, provides the *TV Notifications* button in the Control4 app, and can add room drivers for you. |

## 📦 Download

Download **`TvNotify_vX.Y.Z.zip`** from the latest **[release](../../releases/latest)** and unzip it. It contains both drivers, `tvnotify_android_tv.c4z` and `tvnotify_controller.c4z`.

> [!IMPORTANT]
> Keep the file names as they are. Composer identifies a driver by its file name, so updates are only recognised under the same name.

## ✅ Requirements

- Control4 OS **3.3.0 or later** and Composer Pro.
- [TvOverlay](https://github.com/gugutab/TvOverlay) installed on each Android TV, with its setup complete (permissions granted; the app opens without prompts).
- Each TV already in the project with its own driver (for example the manufacturer's driver) that holds its IP address. A DHCP reservation for each TV is recommended.

## 🚀 Quick start

**1. Room driver (one per TV)**

1. In Composer, add **TvNotify** to the room the TV is in.
2. Under *TV Connection*, choose the TV's driver in **TV Driver**. The room driver reads the TV's IP address from it. Leave **TV Port** at 5001.
3. Press **Send Test Notification** (Actions tab). A pop-up appears on the TV and *Status* shows **Online**.
4. *Optional:* for camera pop-ups, leave *Camera Snapshots* at **Auto Detect** / **Use Device's Own Settings**. Each camera's address and login come from the project.

**2. Controller (optional, for several TVs)**

1. Add **TvNotify Controller** to the project, in any room.
2. Add the other room drivers: under *Add Room Drivers*, tick the TVs in **Select TVs** (including the first room driver's TV) and click **Set**. Each new room driver is placed in its TV's room, paired with that TV and connected to the Controller; the first one is connected too.
3. *Optional:* set up subgroups and presets in its properties.
4. Show the button in each room: *Room Properties → Navigator → Device Visibility*, tick **TvNotify Controller**, then refresh the Navigators.

Full instructions, properties and commands are in each driver's **Documentation** tab in Composer.

## 🛠️ Programming

| Room driver commands | Controller commands |
|---|---|
| Send Notification · Send Alert · Send Camera Notification · Send Fixed Notification · Remove Fixed Notification · Remove All Fixed Notifications · Set Overlay · Set Notification Settings · Set Settings · Set MQTT · Send Raw JSON · Mute · Unmute · Dismiss Notification | Send Preset · Clear Preset Badge · Send Notification · Send Alert · Send Camera Notification · Send Fixed Notification · Remove Fixed Notification · Remove All Fixed Notifications · Set Overlay · Set Notification Settings · Send Raw JSON · Mute · Unmute · Dismiss Notification |
| **Events:** Notification Sent · Request Failed · TV Online · TV Standby · TV Offline · Badge Shown · Badge Cleared · Badge Expired · TV Muted · TV Unmuted · Notification Dismissed | **Events:** Member Online · Member Standby · Member Offline · All Members Online · Not All Members Online · Message Sent · Badge Shown · Badge Cleared · Badge Expired |
| **Conditionals:** Badges on screen · Badge on screen with ID · Last badge ID · TV is · TV state · TV mute is | **Conditionals:** Last preset sent · Last badge preset · Online TVs · Online member · TVs · Badge on screen from |

## 💡 What can you do with this driver?

### <img src="docs/images/room_driver.png" width="20" height="20" alt=""> Room driver (one TV)

- **Motion at the back door:** *When the garden motion sensor trips* → **Living Room → TvNotify → Send Camera Notification** with the garden camera, **Output → Stream**, for a live view of what set it off.
- **Doorbell in the kitchen:** *When the doorbell is pressed* → **Kitchen → TvNotify → Send Alert**, **Alert Type → Doorbell**.
- **Doorbell answered:** *When the front door opens* → **Kitchen → TvNotify → Dismiss Notification**, with **Notification ID** left blank to close the last popup it sent.
- **Quiet bedroom at night:** *Every day at 22:00* → **Main Bedroom → TvNotify → Mute**, **Duration → Custom**, **Minutes → 540**. Smoke and water alarms still get through.

### <img src="docs/images/controller.png" width="20" height="20" alt=""> Controller (several TVs)

- **Doorbell with camera, on every TV:** *When the doorbell is pressed* → **TvNotify Controller → Send Camera Notification** with the porch camera, to *All Members*.
- **Close the camera view when the door opens:** *When the front door opens* → **TvNotify Controller → Dismiss Notification** to *All Members*, with **Notification ID** left blank. The last popup sent, such as the doorbell camera view, closes on every TV.
- **Washing machine finished:** *When the laundry power monitor drops below 5 W* → **Send Preset → "Washing done"** to *Upstairs TVs*.
- **Bedtime reminder:** *Every weekday at 20:30* → **Send Preset → "Bedtime"** to the *Kids' rooms* subgroup only.
- **Garage open badge:** *When the garage door opens* → **Send Preset → "Garage open"** (a badge). *When it closes* → **Clear Preset Badge → "Garage open"**.
- **One tap from the Control4 app:** save "Dinner is ready" as a preset, then anyone can open **TV Notifications** in the Control4 app and tap it as a quick message to send it to every TV. No programming needed.
- **App message plays a chime:** *When TvNotify Controller → Message Sent* and *last preset sent = 2* ("Dinner is ready") → play a dinner bell on the kitchen and lounge speakers.
- **Outside temperature at breakfast:** *Every day at 07:30* → **Send Notification** to *Downstairs*: "Good morning – it's {VAR:Weather:TEMPERATURE_C}°C outside".
- **TV back online:** *When TvNotify Controller → Member Online* → **Send Notification** to *All Members*: "{VAR:TvNotify Controller:LAST_CHANGED_MEMBER} is back online".

**From your own driver:** a cooking timer in a kitchen appliance driver could call
`C4:SendToDevice(controllerId, "SEND_ALERT", { ["Alert Type"] = "Reminder", Title = "Oven", Message = "5 minutes left" })`.
Full details are in the Controller's **Documentation** tab.

Conditionals are also available on Composer's **Loops** tab, for example *While badge on screen from = Preset 4* → wait 10 minutes → send a reminder.

## ❓ FAQ

<details>
<summary><b>Badges don't appear on the TV, but pop-ups do</b></summary>

In TvOverlay, fixed notifications follow the clock's visibility by default. If the clock is set to 0% (hidden), badges are hidden too. Set **Fixed Notification Visibility** with the *Set Notification Settings* command, or raise **Clock Visibility** with *Set Overlay*.
</details>

<details>
<summary><b>The room driver says it can't read the TV's IP address</b></summary>

Some TV drivers don't share their address. Enter it in **Manual IP Address (fallback)**. **Dump TV Driver Info** (Actions tab) writes a report to the Lua output explaining why.
</details>

<details>
<summary><b>A camera snapshot fails with a login error</b></summary>

Run **Dump Camera Info** (Actions tab) for that camera. Its *CAMERA SETTINGS* and *LOGIN* lines show which address and login were used. Passwords are hidden.
</details>

<details>
<summary><b>Why does a dismissed popup show "– cleared"?</b></summary>

TvOverlay has no way to remove a popup. *Dismiss Notification* replaces it with a short message that closes after a second. Change the text with **Dismiss Message** on the room driver. Popups sent by TvNotify can be dismissed while they are still showing (see the room driver's *Dismissing notifications* for popups from other apps).

This is not the case for badges. TvOverlay can remove a badge directly, so *Remove Fixed Notification*, *Clear Preset Badge* and **Clear** on the TV Notifications page remove it straight away, with no message.
</details>

<details>
<summary><b>The TV Notifications button doesn't appear in the app</b></summary>

Tick **TvNotify Controller** in the room's *Navigator → Device Visibility*, then refresh the Navigators. The page only works inside the Control4 app, not in a desktop browser.
</details>

## ☕ Support

If TvNotify is useful to you, you can support its development:

<a href="https://buymeacoffee.com/popolou"><img src="https://img.buymeacoffee.com/button-api/?text=Buy%20me%20a%20coffee&emoji=&slug=popolou&button_colour=FFDD00&font_colour=000000&font_family=Cookie&outline_colour=000000&coffee_colour=ffffff" alt="Buy me a coffee" height="40"></a>

## 📄 Licence

Copyright © 2026 popolou.

TvNotify is free for non-commercial use under the [PolyForm Noncommercial License 1.0.0](LICENSE). You're welcome to install it in your own system, change it and share it.

**Commercial use**, such as installing TvNotify for paying clients as a Control4 dealer or integrator, is not about stopping its use, but about knowing who is using TvNotify professionally. I don't want a large integrator turning it into a paid service or product without asking me first.

- **Independent dealers and integrators:** you have my permission to use TvNotify commercially. Just let me know you're using it.
- **Larger dealers and companies:** please get in touch and ask before using it commercially.

If you're not sure which applies to you, do please reach out and ask. You can start a discussion in the [Commercial use](../../discussions/categories/commercial-use) category, or email me via my [GitHub profile](https://github.com/ThePopolou).

Finally, any and all contributions are welcome. By contributing, you agree that your contribution is released under the same licence. Donations are equally welcome if you find this project helpful.
