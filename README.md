<div align="center">

# ScoreControl MuseScore Plugin

**Collaborative score history, right inside MuseScore.**

Save versions of your score, explore alternate arrangements in separate drafts, compare bars and combine edits through merge proposals, and open your collaborators' updates without leaving MuseScore.

[![Release](https://img.shields.io/github/v/release/ScoreControl/musescore-plugin?style=flat-square&color=0969da)](https://github.com/ScoreControl/musescore-plugin/releases/latest)
![MuseScore](https://img.shields.io/badge/MuseScore_Studio-4.x-1a7f37?style=flat-square)
![QML](https://img.shields.io/badge/built_with-QML-41cd52?style=flat-square&logo=qt&logoColor=white)
![Status](https://img.shields.io/badge/status-in_development-d4a72c?style=flat-square)

[Installation](#installing-the-plugin) •
[Workflow](#everyday-workflow) •
[Capabilities](#current-capabilities) •
[Roadmap](#roadmap) •
[Development](#development-setup) •
[Troubleshooting](#troubleshooting)

</div>

---

## About

ScoreControl brings collaborative version history to music notation. This repository holds the **MuseScore plugin**: the panel inside MuseScore where you sign in, open a score project, save versions, switch between drafts, review and combine merge proposals, and open the latest version from collaborators.

The plugin is the client half of ScoreControl. It talks to the ScoreControl website's `/api` routes (live at **https://scorecontrol.vercel.app**) and never writes to the database directly. Logging in posts `identifier`, `password`, `rememberMe: false`, and `client: "plugin"` to `/api/auth/login`; the server answers with bearer tokens, which the plugin sends with every request.

```
┌──────────────────────┐        HTTPS / JSON        ┌──────────────────────┐
│   MuseScore Studio   │  ◀───────────────────────▶ │  ScoreControl API    │
│  ┌────────────────┐  │                            │  (Next.js on Vercel) │
│  │ ScoreControl   │  │                            └──────────┬───────────┘
│  │ plugin (QML)   │  │                                       │
│  └────────────────┘  │                          ┌────────────┴───────────┐
└──────────────────────┘                          ▼                        ▼
                                     ┌──────────────────────┐  ┌──────────────────────┐
                                     │  Supabase (Auth, DB, │  │  Score engine        │
                                     │  Storage)            │  │  (diff, merge)       │
                                     └──────────────────────┘  └──────────────────────┘
```

---

## Installing the plugin

> [!NOTE]
> The plugin is developed for **MuseScore Studio 4.x**. It won't load in MuseScore 3, which doesn't ship the Qt Quick version the plugin uses.

### 1. Download the plugin

Download **`ScoreControlPlugin.qml`** using any of the options below:

- **Latest GitHub Release (recommended):** grab `ScoreControlPlugin.qml` from the [Releases page](https://github.com/ScoreControl/musescore-plugin/releases/latest) or use the [direct latest-release download link](https://github.com/ScoreControl/musescore-plugin/releases/latest/download/ScoreControlPlugin.qml).
- **ScoreControl website:** click **Download Plugin** on [scorecontrol.vercel.app](https://scorecontrol.vercel.app) (serves the latest release directly).
- **Clone the repository:**

```bash
git clone https://github.com/ScoreControl/musescore-plugin.git
```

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
2. Open the **Plugins** menu and choose **ScoreControl**.

To give it a keyboard shortcut, select it in **Home → Plugins** and choose **Edit shortcut**.

> [!NOTE]
> The plugin connects to the live site at `https://scorecontrol.vercel.app`. Use the same account as on the website. To use a backend running on your own computer instead, see [Development setup](#development-setup).

---

## Everyday workflow

### Save your score as `.mscx` first

Automatic merging and playback/mixer diffs need MuseScore's own files in every version, and MuseScore 4 plugins can only read plain-text files, so the plugin uploads the uncompressed **`.mscx`** (plus the sibling **`audiosettings.json`** when present) alongside the MusicXML. Save each score this way once:

1. **File → Save As…** and choose **Save to computer**.
2. In the save window, open the **Save as type** dropdown and choose **Uncompressed MuseScore folder (experimental)**.
3. Remove `.mscz` from the end of the file name, so it's just the score's name.
4. Save it in your MuseScore **Scores** folder (`Documents\MuseScore4\Scores`). MuseScore creates a folder there with the `.mscx` and `audiosettings.json` inside. The website's **Upload Version** dialog uses the exact same `.mscx` + `audiosettings.json` format so commits stay compatible between the browser and the plugin.

> [!WARNING]
> Don't save scores into the plugin's folder. If that folder is your Git clone, the score's files (`META-INF/`, `audiosettings.json`, `Thumbnails/`, …) show up as new files in Git.

MuseScore 4 doesn't tell plugins where a score is saved, so the plugin looks for the `.mscx` itself, in this order:

1. A path you pasted on the Commit screen, or a `.mscx` the plugin downloaded when you switched commits or branches
2. `Scores/<score name>/<score name>.mscx`, then `Scores/<score name>.mscx`, in the Scores folder next to the Plugins folder

The **Commit** screen shows the result. A green box ("Includes the MuseScore file: …") means the `.mscx` goes up with the commit. An orange box ("No .mscx file found") means the commit will be MusicXML only: paste the path of the `.mscx` file or its folder and press **Use**. The plugin remembers it.

### Save versions, switch drafts, and combine arrangements

1. **Sign in** and open a score project (or create one).
2. Open **Switch Draft** or **Version History** to open any saved version directly in MuseScore.
3. **Work on your score.**
4. Click **Save New Version**: write a short version note (or click **Suggest** to have ScoreControl write one from your changes), then click **Save Version**. The plugin saves your score and uploads the sheet music preview, your `.mscx` MuseScore file, and `audiosettings.json` (if present in the score folder).
5. Open **Merge Proposals → ＋ New proposal** to combine changes from one draft into another (for example, *brass-arrangement → Main Score*). Click **Open on website** to view and listen to the highlighted sheet music comparison in your browser.
6. Click **Combine drafts**:
   - If the two drafts edited different bars, ScoreControl combines them automatically.
   - If both drafts edited the same bar, each overlapping edit gets **Keep Main Score** / **Keep `<draft>`** buttons (or quick-pick buttons for all). Choose which version to keep for each overlap, then click **Combine with these choices**.

> [!IMPORTANT]
> Automatic merging and conflict choices need a `.mscx` in **three** versions: both branches' latest commits **and the commit where the branch started**. A branch created from a MusicXML-only commit can't be merged automatically, even if later commits include the `.mscx`. Create new branches right after a commit that includes it.

### Stay up to date with collaborators

The **Home** screen checks whether your open score is the draft's latest saved version:

- **You have the latest version**: nothing to do.
- **N newer versions**: click **Open latest version** to load your collaborators' changes.
- **Not from this draft / another project**: click **Open latest version** (or **Open `<project>`**).

Before replacing the open score, the plugin checks for unsaved edits. If there are any, it offers to save them as **unfinished work** (kept privately on this computer) that you can restore whenever you switch back to that draft.

---

## Current capabilities

| Feature | Status |
| --- | --- |
| **Sign up**, **log in** (username or email), **forgot password**, **log out** | Working |
| **Projects dashboard**: all your projects, newest first; **create a project** (the backend creates an empty `main` branch) | Working |
| **Home screen**: project, branch, latest commit (hash, message, date, author), and a **sync banner** from `GET /sync` with **Pull latest** | Working |
| **Commit**: summary + description, MusicXML plus `.mscx` when found, pre-commit sync check, fork to a new branch when the score is behind or out of date | Working |
| **AI commit message**: **Suggest** fills the summary and description from `POST /commit-message-suggestions`; never blocks committing | Working |
| **Switch to a commit** (paginated history) and **switch branch**; downloads `.mscx` when available, otherwise MusicXML | Working |
| **Create a branch** from the open score's commit or any branch's latest; **remove/restore** branches (archive; admins and owner) | Working |
| **Unsaved-changes check + local stash** when switching branches or pulling | Working |
| **Pull requests**: list (open / merged / closed / all), open, close/reopen, bar-by-bar changes, **Open on website** | Working |
| **Merge**: fast-forward, automatic 3-way merge with `.mscx`, per-conflict **Keep** choices, Claude's notes on each conflict | Working |
| **Project members**: owner card, add by username, change roles, remove members, or leave | Working |
| **Score metadata** view; project, branch, and commit stored in the score as meta tags | Working |
| **Limited-access branches**: "request commit hashes" flow with sample data | UI only |

### Screen flow

```mermaid
flowchart LR
    Login([Log in]) <--> Signup([Sign up])
    Login --> Dashboard[Projects]
    Dashboard --> Create[Create project]
    Dashboard --> Home{{Home}}
    Create --> Home
    Home --> Commit[Commit changes]
    Home --> Pulls[Pull requests]
    Pulls --> PR[Pull request: changes, merge, conflicts]
    Home --> History[Switch to a commit]
    Home --> Branches[Switch branch]
    Home --> Members[Project members]
    Home --> Meta[Score metadata]
    Home -- Log out --> Login
```

### Things to know

- **Sessions aren't saved.** The access token is kept in memory, so you log in again each time MuseScore starts. The refresh token isn't used yet, so an expired session sends you back to the login screen.
- **Password accounts only.** Accounts created with Google sign-in have no password, so they can't log in to the plugin yet.
- **The plugin's meta tags stay local.** The plugin stores the project, branch, and commit in the score (`scorecontrol-*` meta tags) so the sync banner works after a restart. They're removed from the `.mscx` before upload, so they never cause merge conflicts.
- **MuseScore may ask "Save changes?"** when the plugin replaces the open score. Your committed or stashed work is already safe, so saving is optional.
- **Stashes and downloaded scores live in the plugin folder** (`scorecontrol-stash-*`, `<project>.mscx`, `<project>.musicxml`). `.gitignore` keeps them out of Git.

---

## Roadmap

- [x] **Commit** MusicXML plus `.mscx` with `POST /api/projects/:id/commits`
- [x] **Pre-commit sync check** and **auto-branching** when the score is behind
- [x] **Pull requests**: create, review changes, close/reopen, merge
- [x] **Automatic 3-way merges** with `.mscx` snapshots, and **per-conflict choices**
- [x] **Pull latest** and sync status on Home
- [x] **Local stash** for unfinished work
- [x] **Score metadata embedded in the score file** (meta tags)
- [x] **AI commit message suggestions**
- [ ] **Refresh tokens**: renew an expired session instead of logging out
- [ ] **Delete a project** from the plugin (owner only)
- [ ] **Show in score**: jump to a changed bar in the open score from the pull request screen
- [ ] **Link straight to one pull request** on the website (needs a website change)
- [ ] Replace the sample data on the **Limited access** and **Commit hashes** screens

---

## Development setup

The whole plugin is one file, **`ScoreControlPlugin.qml`**. Its settings sit at the top:

| Property | What it is |
| --- | --- |
| `serverOrigin` | The ScoreControl server (default `https://scorecontrol.vercel.app`; use `http://127.0.0.1:3000` for a local backend). `apiBase` and `apiOrigin` are built from it. |
| `apiOrigin` | The `Origin` header sent with requests; it must be an origin the backend allows. |

**To test against a local backend:**

1. Start the ScoreControl website backend on `localhost:3000`.
2. Set `serverOrigin` to `http://127.0.0.1:3000`.
3. Install the plugin as described [above](#installing-the-plugin) (a symlink makes this painless), restart MuseScore, open a score, and run the plugin.

Diffs and merges need the backend's score engine (`ENGINE_URL` and `ENGINE_SECRET` in its environment). Without it, commits work but pull requests show no bar-by-bar changes and can't merge when both branches changed the score.

**Project layout:**

```
musescore-plugin/
├── .github/workflows/release.yml  # builds GitHub Releases on vMAJOR.MINOR.PATCH tags
├── ScoreControlPlugin.qml         # the plugin: config, API calls, and every screen
├── images/
│   └── scorecontrol-white.svg     # source SVG for the embedded header logo
├── .gitignore                     # stashes, temporary exports, downloaded scores
└── README.md
```

**Publishing a release (`major.minor.patch`):**

1. Update `version: "MAJOR.MINOR.PATCH"` near the top of `ScoreControlPlugin.qml` and commit the change to `main`.
2. Tag the commit with `vMAJOR.MINOR.PATCH` and push the tag:

```bash
git tag v0.1.0
git push origin v0.1.0
```

GitHub Actions (`.github/workflows/release.yml`) validates that the tag matches `ScoreControlPlugin.qml`, attaches `ScoreControlPlugin.qml` and `SHA256SUMS.txt`, and publishes the GitHub Release. The ScoreControl website's `/api/plugin/download` route automatically serves the latest published release.

---

## Troubleshooting

<details>
<summary><b>The plugin doesn't appear in Home → Plugins</b></summary>

<br>

Check that the `.qml` file is inside the plugins folder set in **Preferences → General → Folders**, then restart MuseScore. Make sure you're using MuseScore Studio 4.x.

</details>

<details>
<summary><b>"Could not reach the ScoreControl server"</b></summary>

<br>

Check your internet connection and that https://scorecontrol.vercel.app loads. If you're using a local backend, start it on `localhost:3000` and point `serverOrigin` at it, then log out and log in again.

</details>

<details>
<summary><b>The Commit screen says "No .mscx file found"</b></summary>

<br>

Save the score as an **Uncompressed MuseScore folder** (see [Save your score as `.mscx` first](#save-your-score-as-mscx-first)). If it's saved somewhere other than your Scores folder, paste the path of the `.mscx` (or its folder) into the box and press **Use**. On Windows, Shift + right-click the folder and choose **Copy as path**.

If the **Save as type** dropdown has no uncompressed option, check your MuseScore version in **Help → About** and tell the team.

</details>

<details>
<summary><b>Merging says it "needs the MuseScore file (.mscz or .mscx) in every version"</b></summary>

<br>

One of the three versions the merge compares has no `.mscx`: the source branch's latest commit, the target's latest commit, or the commit where the source branch started. Usually it's the starting commit. Commit with the `.mscx` (green box on the Commit screen), create a **new** branch from that commit, and open the pull request from it.

</details>

<details>
<summary><b>"Your choices couldn't be applied" after Merge with these choices</b></summary>

<br>

Per-conflict choices only work when all three versions have a `.mscx`. The conflicts shown came from comparing MusicXML instead. Merge by hand: open the source branch, make it match what you want, commit, and merge again.

</details>

<details>
<summary><b>Signup reports a username or account error</b></summary>

<br>

Signup errors come from the ScoreControl API. Check the message; if the username is already taken, choose another.

</details>

<details>
<summary><b>An old version still shows up after updating</b></summary>

<br>

Replace the old `.qml` (don't keep two copies in the plugins folder), then restart MuseScore. MuseScore keeps the old version loaded until it restarts.

</details>

---

<div align="center">

Made by the **ScoreControl** team

</div>
