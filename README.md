<div align="center">

# 🎼 ScoreControl — MuseScore Plugin

**Git for sheet music, right inside MuseScore.**

Commit versions of your score, browse its history, and work on branches without leaving the editor.

![Version](https://img.shields.io/badge/version-0.1-0969da?style=flat-square)
![MuseScore](https://img.shields.io/badge/MuseScore_Studio-4.x-1a7f37?style=flat-square)
![QML](https://img.shields.io/badge/built_with-QML-41cd52?style=flat-square&logo=qt&logoColor=white)
![Status](https://img.shields.io/badge/status-in_development-d4a72c?style=flat-square)

[Installation](#-installing-the-plugin) •
[Capabilities](#-current-capabilities) •
[Roadmap](#-roadmap) •
[Development](#-development-setup) •
[Troubleshooting](#-troubleshooting)

</div>

---

## 📖 About

ScoreControl brings Git-style version control to music notation. This repository holds the **MuseScore plugin**: the panel inside MuseScore where you sign in, create a project for your score, and (soon) commit, pull, and switch branches.

The plugin is the client half of ScoreControl. It talks to the ScoreControl backend over its `/api` routes and to Supabase for authentication. It never writes to the database directly.

```
┌──────────────────────┐        HTTPS / JSON        ┌──────────────────────┐
│   MuseScore Studio   │  ───────────────────────▶  │  ScoreControl API    │
│  ┌────────────────┐  │                            │  (/api/projects ...) │
│  │ ScoreControl   │  │  ◀───────────────────────  └──────────┬───────────┘
│  │ plugin (QML)   │  │                                       │
│  └───────┬────────┘  │                                       ▼
└──────────┼───────────┘                            ┌──────────────────────┐
           └──────────── sign up / log in ────────▶ │  Supabase (Auth, DB, │
                                                    │  Storage)            │
                                                    └──────────────────────┘
```

---

## 📦 Installing the plugin

> [!NOTE]
> The plugin is developed for **MuseScore Studio 4.x**. It won't load in MuseScore 3, which doesn't ship the Qt Quick version the plugin uses.

### 1. Download the plugin file

Grab **`ScoreControlPlugin.qml`** from this repository, either by cloning:

```bash
git clone https://github.com/ScoreControl/musescore-plugin.git
```

or by opening the file on GitHub and choosing **Download raw file**.

> [!TIP]
> If your browser opens the `.qml` file as plain text instead of downloading it, right-click the link and choose **Save link as…**

### 2. Move it into MuseScore's plugins folder

Create a folder named `ScoreControl` inside your plugins folder and put `ScoreControlPlugin.qml` in it.

| OS | Default plugins folder |
| --- | --- |
| 🪟 Windows | `C:\Users\<you>\Documents\MuseScore4\Plugins\` |
| 🍎 macOS | `~/Documents/MuseScore4/Plugins/` |
| 🐧 Linux | `~/Documents/MuseScore4/Plugins/` |

You can check or change this location in **Preferences → General → Folders → Plugins**.

<details>
<summary><b>Tip for developers: symlink instead of copying</b></summary>

<br>

Link the folder to your clone so MuseScore always loads your latest edits:

```bash
# macOS / Linux
ln -s "$(pwd)" ~/Documents/MuseScore4/Plugins/ScoreControl
```

```powershell
# Windows (PowerShell, run as administrator)
New-Item -ItemType SymbolicLink -Path "$HOME\Documents\MuseScore4\Plugins\ScoreControl" -Target (Get-Location)
```

Restart MuseScore after editing the `.qml` file to pick up changes.

</details>

### 3. Enable it

1. Open (or restart) MuseScore Studio.
2. Go to **Home → Plugins** (or **Plugins → Manage plugins…**).
3. Select the ScoreControl plugin and click **Enable**.

### 4. Run it

1. Open a score, so you're on the **Score** tab.
2. Open the **Plugins** menu and choose the ScoreControl plugin. Its menu entry comes from the plugin's menu path, so it may be listed as **GitHub**.

To give it a keyboard shortcut, select it in **Home → Plugins** and choose **Edit shortcut**.

> [!IMPORTANT]
> For now, the plugin expects the ScoreControl backend at `http://localhost:3000`. Start it before you log in, or project features won't connect. See [Development setup](#-development-setup).

---

## ✨ Current capabilities

| | Feature | Status |
| :-: | --- | --- |
| 🔐 | **Sign up**: username, email, and password, with the same username rules as the website | ✅ Working |
| 🔑 | **Log in** with email and password | ✅ Working |
| ✉️ | **Forgot password**: sends a reset link by email | ✅ Working |
| 🚪 | **Log out**: ends both the Supabase and backend sessions | ✅ Working |
| 📁 | **Create a project** with a name, optional description, and first commit message; the backend creates its `main` branch | ✅ Working |
| 🏠 | **Home screen**: shows the project, the current branch, and the latest commit (hash, message, date, author) from the backend | ✅ Working |
| ↻ | **Refresh** the current commit | ✅ Working |
| 🏷️ | **Score metadata** view: project, branch, commit, and message | ✅ Working |
| 💾 | **Commit changes**: screen and message box are built; sending the score isn't wired up yet | 🚧 UI only |
| 🕓 | **Switch to an older commit**: history screen with sample data | 🚧 UI only |
| ⑂ | **Switch branch**: branch list with sample data | 🚧 UI only |
| 🔒 | **Limited-access branches**: "request commit hashes" flow with sample data | 🚧 UI only |

### Screen flow

```mermaid
flowchart LR
    Login([Log in]) --> Create[Create project]
    Login <--> Signup([Sign up])
    Create --> Home{{Home}}
    Home --> Commit[Commit changes]
    Home --> History[Older commits]
    Home --> Branches[Switch branch]
    Home --> Meta[Score metadata]
    Branches --> Limited[Limited access]
    Limited --> Hashes[Commit hashes]
    Home -- Log out --> Login
```

### Things to know

- **Sessions live in memory.** Closing the plugin logs you out.
- **Password accounts only.** Accounts created with Google sign-in have no password, so they can't log in to the plugin yet.
- **Error messages are friendly.** Backend errors such as an expired session, an unreachable server, or a validation failure are turned into readable messages in the panel.

---

## 🗺️ Roadmap

Planned work, following the team's plugin API contract:

- [ ] **Commit**: export the score to MusicXML and upload it with `POST /api/projects/:id/commits`
- [ ] **Pre-commit guard**: call `GET /api/projects/:id/sync` and warn when someone else committed first
- [ ] **Auto-branching**: when a commit is out of date or made on an older version, ask for a branch name and commit there
- [ ] **Pull**: load an older commit or a branch head into the open score
- [ ] **Real history and branch lists** in place of the sample data
- [ ] **Score metadata embedded in the score file** (project, branch, commit hash, message)
- [ ] **AI commit message suggestions** from `POST /api/projects/:id/commit-message-suggestions`
- [ ] **Token-based plugin login** (`"client": "plugin"`) with refresh tokens, replacing the temporary cookie and origin workaround

---

## 🛠️ Development setup

The whole plugin is one file, **`ScoreControlPlugin.qml`**. Its settings sit at the top:

| Property | What it is |
| --- | --- |
| `supabaseUrl` | The Supabase project URL |
| `supabaseKey` | The Supabase **publishable** key |
| `apiBase` | Base URL of the ScoreControl backend (default `http://localhost:3000/api`) |
| `testOrigin` | **Temporary**: an `Origin` header so the backend accepts plugin requests during local testing. Remove it once plugin token logins land. |

> [!CAUTION]
> Anyone who installs the plugin can read this file. Only the project URL and the **publishable** key belong here. Never add the Supabase secret key or a database connection string.

**To test locally:**

1. Start the ScoreControl backend so it's listening on `localhost:3000`.
2. Install the plugin as described [above](#-installing-the-plugin) (a symlink makes this painless).
3. Restart MuseScore, open a score, and run the plugin.

**Project layout:**

```
musescore-plugin/
├── ScoreControlPlugin.qml   # the plugin: config, API calls, and every screen
└── README.md
```

---

## 🩺 Troubleshooting

<details>
<summary><b>The plugin doesn't appear in Home → Plugins</b></summary>

<br>

Check that the `.qml` file is inside the plugins folder set in **Preferences → General → Folders**, then restart MuseScore. Make sure you're using MuseScore Studio 4.x.

</details>

<details>
<summary><b>"Could not reach the ScoreControl server. Is the backend running?"</b></summary>

<br>

The plugin can't reach `apiBase`. Start the backend on `localhost:3000`, or point `apiBase` at the right host, then log out and log in again.

</details>

<details>
<summary><b>"Signed in, but couldn't connect to the ScoreControl server"</b></summary>

<br>

Supabase login worked but the backend login didn't. Usually the backend isn't running, or it's rejecting the request's origin. Check the backend terminal for the error.

</details>

<details>
<summary><b>"Could not create the account. That username may already be taken."</b></summary>

<br>

Supabase reports sign-up problems as a generic error. Since the username format was already checked, the name is most likely taken. Try another.

</details>

<details>
<summary><b>An old version still shows up after updating</b></summary>

<br>

Delete the previous `.qml` file from the plugins folder before adding the new one, so you don't end up with duplicates.

</details>

---

<div align="center">

Made with ♪ by the **ScoreControl** team

</div>
