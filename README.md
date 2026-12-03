<div align="center">

# ScoreControl MuseScore Plugin

**Git for sheet music, right inside MuseScore.**

Commit versions of your score, browse its history, and work on branches without leaving the editor.

![Version](https://img.shields.io/badge/version-0.1-0969da?style=flat-square)
![MuseScore](https://img.shields.io/badge/MuseScore_Studio-4.x-1a7f37?style=flat-square)
![QML](https://img.shields.io/badge/built_with-QML-41cd52?style=flat-square&logo=qt&logoColor=white)
![Status](https://img.shields.io/badge/status-in_development-d4a72c?style=flat-square)

[Installation](#installing-the-plugin) •
[Capabilities](#current-capabilities) •
[Roadmap](#roadmap) •
[Development](#development-setup) •
[Troubleshooting](#troubleshooting)

</div>

---

## About

ScoreControl brings Git-style version control to music notation. This repository holds the **MuseScore plugin**: the panel inside MuseScore where you sign in, create a project for your score, and (soon) commit, pull, and switch branches.

The plugin is the client half of ScoreControl. Password login posts `identifier`, `password`, `rememberMe: false`, and `client: "plugin"` to `/api/auth/login`, so the server can issue bearer tokens and exempt the plugin from the website Origin/CSRF check. Signup, password recovery, and project operations use the backend's `/api` routes. The plugin never writes to the database directly.

```
┌──────────────────────┐        HTTPS / JSON        ┌──────────────────────┐
│   MuseScore Studio   │  ◀───────────────────────▶ │  ScoreControl API    │
│  ┌────────────────┐  │                            │  (/api/auth,         │
│  │ ScoreControl   │  │                            │   /api/projects ...) │
│  │ plugin (QML)   │  │                            └──────────┬───────────┘
│  └────────────────┘  │                                       │
└──────────────────────┘                                       ▼
                                                   ┌──────────────────────┐
                                                   │  Supabase (Auth, DB, │
                                                   │  Storage)            │
                                                   └──────────────────────┘
```

---

## Installing the plugin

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
| Windows | `C:\Users\<you>\Documents\MuseScore4\Plugins\` |
| macOS | `~/Documents/MuseScore4/Plugins/` |
| Linux | `~/Documents/MuseScore4/Plugins/` |

You can check or change this location in **Preferences → General → Folders → Plugins**.

### 3. Enable it

1. Open (or restart) MuseScore Studio.
2. Go to **Home → Plugins** (or **Plugins → Manage plugins…**).
3. Select the ScoreControl plugin and click **Enable**.

### 4. Run it

1. Open a score, so you're on the **Score** tab.
2. Open the **Plugins** menu and choose the ScoreControl plugin. Its menu entry comes from the plugin's menu path, so it may be listed as **GitHub**.

### 5. Common workflow
1. Open your score in MuseScore Studio. If you are starting a new project (or editing a `.mscz` / unsaved score), save it once as an uncompressed `.mscx`: **File → Save As → Save to computer → Uncompressed MuseScore folder** (`.mscx`).
2. Log in to the plugin and open a project.
3. For an existing project, hit **"Switch to a commit"** or **"Switch to a branch"** to open an editable `.mscx` copy of that version (no need to Save As again).
4. Work on the score.
5. Hit **Commit** — the plugin automatically saves your `.mscx`, exports MusicXML, and uploads both to the project.

> [!IMPORTANT]
> **Save as `.mscx` for full diff & 3-way merge support:** MuseScore 4 plugins can only read plain-text files and cannot export `.mscz` directly. Keeping your score saved as an **Uncompressed MuseScore folder (`.mscx`)** lets the plugin upload native MuseScore metadata alongside MusicXML and enables automatic 3-way merging on pull requests. If your score is not saved as `.mscx`, commits still work but upload MusicXML only.

To give it a keyboard shortcut, select it in **Home → Plugins** and choose **Edit shortcut**.

> [!IMPORTANT]
> The plugin connects to the live ScoreControl site at `https://scorecontrol.vercel.app`. To use a backend running on your own computer instead, see [Development setup](#development-setup).

---

## Current capabilities

| Feature | Status |
| --- | --- |
| **Sign up**: username, email, and password, with the same username rules as the website | Working |
| **Log in** with username or email and password through plugin-mode `/api/auth/login` | Working |
| **Forgot password**: sends a reset link by email | Working |
| **Log out**: ends the ScoreControl API session and clears local auth state | Working |
| **Create a project** with a name, optional slug, and description; the backend creates an empty `main` branch | Working |
| **Home screen**: shows the project, the current branch, and the latest commit (hash, message, date, author) from the backend | Working |
| **Refresh** the current commit | Working |
| **Score metadata** view: project, branch, commit, and message | Working |
| **Project members**: list members, add users by username, change roles, remove members, or leave a project | Working |
| **Commit changes**: exports MusicXML (plus native `.mscx` when the score is saved as an uncompressed `.mscx`), runs the sync guard, uploads atomically, and handles stale parents/forks | Working |
| **Merge open pull requests**: fast-forward or 3-way merge commit, with conflict guidance and contract error handling | Working |
| **Pull an older commit**: loads real branch history and downloads `.mscx` (falling back to primary MusicXML) | Working |
| **Switch branch**: lists real branches and pulls the selected branch head | Working |
| **Limited-access branches**: "request commit hashes" flow with sample data | UI only |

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

- **Sessions are not persisted by the plugin.** Supabase tokens remain in memory for password login, and project requests use the backend's HttpOnly session cookie.
- **Password accounts only.** Accounts created with Google sign-in have no password, so they can't log in to the plugin yet.
- **Project creation starts with an empty branch.** The first-commit message is kept in the plugin until score commits are implemented.
- **Error messages are friendly.** Backend errors such as an expired session, an unreachable server, or a validation failure are turned into readable messages in the panel.

---

## Roadmap

Planned work, following the team's plugin API contract:

- [x] **Commit**: export the score to MusicXML (plus `.mscx` when saved uncompressed) and upload it with `POST /api/projects/:id/commits`
- [x] **Pre-commit guard**: call `GET /api/projects/:id/sync` and warn when someone else committed first
- [x] **Auto-branching**: when a commit is out of date or made on an older version, ask for a branch name and commit there
- [x] **Merge**: merge open pull requests and display contract-defined conflict outcomes
- [x] **Pull**: load an older commit or a branch head into the open score
- [x] **Native `.mscx` snapshots** (when saved as an Uncompressed MuseScore folder) for MuseScore metadata diffs and automatic 3-way pull-request merges
- [x] **Real history and branch lists** with backend pagination
- [ ] **Score metadata embedded in the score file** (project, branch, commit hash, message)
- [ ] **AI commit message suggestions** from `POST /api/projects/:id/commit-message-suggestions`
- [ ] **Token-based plugin login** (`"client": "plugin"`) with refresh tokens

---

## Development setup

The whole plugin is one file, **`ScoreControlPlugin.qml`**. Its settings sit at the top:

| Property | What it is |
| --- | --- |
| `serverOrigin` | The ScoreControl server (default `https://scorecontrol.vercel.app`; use `http://127.0.0.1:3000` for a local backend). `apiBase` and `apiOrigin` are built from it. |
| `apiOrigin` | The `Origin` header sent with cookie requests; configure it to an origin allowed by the backend. |

**To test locally:**

1. To test against a local backend, start it on `localhost:3000` and set `serverOrigin` to `http://127.0.0.1:3000`.
2. Install the plugin as described [above](#installing-the-plugin) (a symlink makes this painless).
3. Restart MuseScore, open a score, and run the plugin.

**Project layout:**

```
musescore-plugin/
├── ScoreControlPlugin.qml   # the plugin: config, API calls, and every screen
└── README.md
```

---

## Troubleshooting

<details>
<summary><b>The plugin doesn't appear in Home → Plugins</b></summary>

<br>

Check that the `.qml` file is inside the plugins folder set in **Preferences → General → Folders**, then restart MuseScore. Make sure you're using MuseScore Studio 4.x.

</details>

<details>
<summary><b>"Could not reach the ScoreControl server. Is the backend running?"</b></summary>

<br>

The plugin can't reach `apiBase`. Check your internet connection and that https://scorecontrol.vercel.app loads. If you're using a local backend, start it on `localhost:3000` and point `serverOrigin` at it, then log out and log in again.

</details>

<details>
<summary><b>The backend rejects login, signup, or project requests</b></summary>

<br>

Check that the backend is running and that `apiBase` points to it. Plugin login sends `identifier`, `password`, `rememberMe: false`, and `client: "plugin"` directly to `/api/auth/login`, so the server can exempt it from the browser Origin/CSRF check.

</details>

<details>
<summary><b>Signup reports a username or account error</b></summary>

<br>

Signup errors are returned by the ScoreControl API. Check the displayed validation message; if the username is already taken, choose another.

</details>

<details>
<summary><b>An old version still shows up after updating</b></summary>

<br>

Delete the previous `.qml` file from the plugins folder before adding the new one, so you don't end up with duplicates.

</details>

---

<div align="center">

Made by the **ScoreControl** team

</div>
