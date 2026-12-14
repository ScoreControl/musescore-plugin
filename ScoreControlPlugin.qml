import QtQuick 2.15
import QtQuick.Controls 2.15
import QtQuick.Layouts 1.15
import MuseScore 3.0
import FileIO 3.0

MuseScore {
    id: scoreControlPlugin
    menuPath: "Plugins.ScoreControl"
    description: "Save score versions, compare bars, and combine arrangements right inside MuseScore"
    version: "0.1.0"
    pluginType: "dock"

    width: 430
    height: 650

    property string currentScreen: "login"

    // ------------------------------------------------------------------
    // THEME: the website's colors (scorecontrol-website src/app/globals.css)
    // ------------------------------------------------------------------
    readonly property color themePrimary: "#6B89C0"      // accents, borders, hover
    readonly property color themeSecondary: "#3E537E"    // buttons, links
    readonly property color themeNavbar: "#5C75A9"       // header bar
    readonly property color themeNavbarText: "#D4E2F7"   // header text
    readonly property color themePrimaryTint: "#e3ecf5"  // light info boxes (--accent-soft)
    readonly property color themeBrass: "#9a7326"        // eyebrows, AI accents (--brass)
    readonly property color themeBrassSoft: "#f4ead2"    // AI callout background (--brass-soft)
    // Full palette from the website redesign (globals.css :root)
    readonly property color themeBg: "#eef1f6"           // page background (--bg)
    readonly property color themeSurface: "#ffffff"      // cards (--surface)
    readonly property color themeSurface2: "#f5f7fb"     // form boxes, hover (--surface-2)
    readonly property color themeInk: "#141b34"          // main text (--ink)
    readonly property color themeInk2: "#4a5573"         // secondary text (--ink-2)
    readonly property color themeInk3: "#7a85a3"         // faint text (--ink-3)
    readonly property color themeLine: "#d5dbe8"         // borders (--line)
    readonly property color themeAdd: "#1b7a43"          // success (--add)
    readonly property color themeAddBg: "#def3e6"        // success background (--add-bg)
    readonly property color themeDel: "#b3262e"          // errors, delete (--del)
    readonly property color themeDelBg: "#fde7e8"        // error background (--del-bg)
    readonly property color themeConf: "#a86408"         // merge conflicts (--conf)
    readonly property color themeConfBg: "#fdeed0"       // conflict background (--conf-bg)
    // Embedded white SCORECONTROL SVG wordmark (public/images/scorecontrol-white.svg)
    readonly property string logoSvgDataUri: "data:image/svg+xml;base64,PHN2ZyB2aWV3Qm94PSIwIDAgNzkxLjEgMTAyLjMiIHdpZHRoPSI3OTEuMSIgaGVpZ2h0PSIxMDIuMyIgcm9sZT0iaW1nIiBhcmlhLWxhYmVsPSJTQ09SRUNPTlRST0wiIGlkPSJzdmcyIiB4bWxucz0iaHR0cDovL3d3dy53My5vcmcvMjAwMC9zdmciPgogIDxkZWZzIGlkPSJkZWZzMiIgLz4KICAKICA8ZyBpZD0iZzUiPgogICAgPHBhdGggZmlsbD0iI0ZGRkZGRiIgZD0iTTAuNCA3Ni4xVjc1LjRRMC40IDY2LjkgMy45IDYxUTcuMyA1NS4xIDEyLjYgNTIuMlExMS40IDUwLjggMTAuNyA1MC4xUTYuMyA0Ni4xIDMuMSA0MC4zUTAgMzQuNCAwIDI2LjdRMCAxNC42IDcuNiA3LjNRMTUuMSAwIDI3LjYgMFE0MC4xIDAgNDcuOCA3LjZRNTUuNCAxNS4xIDU1LjQgMjcuNFYzMC45UTU1LjQgMzEuNiA1NC45IDMyLjFRNTQuNCAzMi42IDUzLjcgMzIuNkgzNy4zUTM2LjYgMzIuNiAzNi4xIDMyLjFRMzUuNiAzMS42IDM1LjYgMzAuOVYyN1EzNS42IDIyLjYgMzMuNCAxOS45UTMxLjEgMTcuMyAyNy42IDE3LjNRMjQuMSAxNy4zIDIyIDE5LjhRMTkuOSAyMi4zIDE5LjkgMjYuN1ExOS45IDMxIDIyLjYgMzQuM1EyNS4zIDM3LjYgMzMuMyA0My40UTQyLjEgNTAgNDYuNiA1NC4xUTUxLjEgNTguMSA1My42IDYzLjFRNTYuMSA2OCA1Ni4xIDc0LjlRNTYuMSA4Ny40IDQ4LjQgOTQuOVE0MC43IDEwMi4zIDI4LjEgMTAyLjNRMTkuOSAxMDIuMyAxMy42IDk5UTcuMyA5NS43IDMuOSA4OS44UTAuNCA4My45IDAuNCA3Ni4xWk0zNi4zIDc1LjRRMzYuMyA3MS4wNSAzNCA2OC40MjVRMzEuNyA2NS44IDI4LjMgNjUuOFEyNC45IDY1LjggMjIuNiA2OC40MjVRMjAuMyA3MS4wNSAyMC4zIDc1LjRRMjAuMyA3OS43NSAyMi42IDgyLjM3NVEyNC45IDg1IDI4LjMgODVRMzEuNyA4NSAzNCA4Mi4zNzVRMzYuMyA3OS43NSAzNi4zIDc1LjRaIE02NC40IDc0LjFWMjcuOVE2NC40IDE1LjEgNzIuMiA3LjZRODAgMCA5Mi45IDBRMTA1LjkgMCAxMTMuNiA3LjZRMTIxLjQgMTUuMSAxMjEuNCAyNy45VjI5LjRRMTIxLjQgMzAuMSAxMjAuOSAzMC42UTEyMC40IDMxLjEgMTE5LjcgMzEuMUwxMDMgMzEuOVExMDEuMyAzMS45IDEwMS4zIDMwLjNWMjYuNlExMDEuMyAyMi40IDk5IDE5LjlROTYuNyAxNy4zIDkyLjkgMTcuM1E4OS4xIDE3LjMgODYuOSAxOS45UTg0LjYgMjIuNCA4NC42IDI2LjZWNzUuOVE4NC42IDgwIDg2LjkgODIuNVE4OS4xIDg1IDkyLjkgODVROTYuNyA4NSA5OSA4Mi41UTEwMS4zIDgwIDEwMS4zIDc1LjlWNzJRMTAxLjMgNzEuMyAxMDEuOCA3MC44UTEwMi4zIDcwLjMgMTAzIDcwLjNMMTE5LjcgNzFRMTIwLjQgNzEgMTIwLjkgNzEuNVExMjEuNCA3MiAxMjEuNCA3Mi43Vjc0LjFRMTIxLjQgODcgMTEzLjYgOTQuNlExMDUuNyAxMDIuMyA5Mi45IDEwMi4zUTgwIDEwMi4zIDcyLjIgOTQuNlE2NC40IDg3IDY0LjQgNzQuMVogTTEzMC43IDc0VjI4LjNRMTMwLjcgMTUuNCAxMzguNiA3LjdRMTQ2LjQgMCAxNTkuNiAwUTE3Mi43IDAgMTgwLjYgNy43UTE4OC42IDE1LjQgMTg4LjYgMjguM1Y3NFExODguNiA4Ni45IDE4MC42IDk0LjZRMTcyLjcgMTAyLjMgMTU5LjYgMTAyLjNRMTQ2LjQgMTAyLjMgMTM4LjYgOTQuNlExMzAuNyA4Ni45IDEzMC43IDc0Wk0xNjguNCA3NC45VjI3LjRRMTY4LjQgMjIuOSAxNjYgMjAuMVExNjMuNiAxNy4zIDE1OS42IDE3LjNRMTU1LjYgMTcuMyAxNTMuMiAyMC4xUTE1MC45IDIyLjkgMTUwLjkgMjcuNFY3NC45UTE1MC45IDc5LjQgMTUzLjIgODIuMlExNTUuNiA4NSAxNTkuNiA4NVExNjMuNiA4NSAxNjYgODIuMlExNjguNCA3OS40IDE2OC40IDc0LjlaIE0yMzcuMSA5OS43IDIyNi4xIDYwLjNRMjI1LjkgNTkuNyAyMjUuNCA1OS43SDIyMC42UTIxOS45IDU5LjcgMjE5LjkgNjAuNFY5OS40UTIxOS45IDEwMC4xIDIxOS40IDEwMC42UTIxOC45IDEwMS4xIDIxOC4xIDEwMS4xSDIwMS40UTIwMC43IDEwMS4xIDIwMC4yIDEwMC42UTE5OS43IDEwMC4xIDE5OS43IDk5LjRWMi45UTE5OS43IDIuMSAyMDAuMiAxLjZRMjAwLjcgMS4xIDIwMS40IDEuMUgyMzAuM1EyMzguMSAxLjEgMjQ0LjMgNC45UTI1MC40IDguNyAyNTMuOCAxNS42UTI1Ny4xIDIyLjQgMjU3LjEgMzEuM1EyNTcuMSAzOS43IDI1My45IDQ2LjFRMjUwLjcgNTIuNiAyNDUgNTYuMVEyNDQuNyA1Ni4zIDI0NC42IDU2LjVRMjQ0LjQgNTYuNyAyNDQuNiA1N0wyNTcuNyA5OS4xTDI1Ny45IDk5LjdRMjU3LjkgMTAxLjEgMjU2LjMgMTAxLjFIMjM5LjFRMjM3LjYgMTAxLjEgMjM3LjEgOTkuN1pNMjE5LjkgMTkuMVY0My42UTIxOS45IDQ0LjMgMjIwLjYgNDQuM0gyMjdRMjMxLjQgNDQuMyAyMzQuMiA0MC44UTIzNyAzNy4zIDIzNyAzMS40UTIzNyAyNS40IDIzNC4yIDIxLjlRMjMxLjQgMTguNCAyMjcgMTguNEgyMjAuNlEyMTkuOSAxOC40IDIxOS45IDE5LjFaIE0zMTcuNyAxOC40SDI4Ny45UTI4Ny4xIDE4LjQgMjg3LjEgMTkuMVY0MS43UTI4Ny4xIDQyLjQgMjg3LjkgNDIuNEgzMDVRMzA1LjcgNDIuNCAzMDYuMiA0Mi45UTMwNi43IDQzLjQgMzA2LjcgNDQuMVY1OFEzMDYuNyA1OC43IDMwNi4yIDU5LjJRMzA1LjcgNTkuNyAzMDUgNTkuN0gyODcuOVEyODcuMSA1OS43IDI4Ny4xIDYwLjRWODMuMVEyODcuMSA4My45IDI4Ny45IDgzLjlIMzE3LjdRMzE4LjQgODMuOSAzMTguOSA4NC40UTMxOS40IDg0LjkgMzE5LjQgODUuNlY5OS40UTMxOS40IDEwMC4xIDMxOC45IDEwMC42UTMxOC40IDEwMS4xIDMxNy43IDEwMS4xSDI2OC43UTI2OCAxMDEuMSAyNjcuNSAxMDAuNlEyNjcgMTAwLjEgMjY3IDk5LjRWMi45UTI2NyAyLjEgMjY3LjUgMS42UTI2OCAxLjEgMjY4LjcgMS4xSDMxNy43UTMxOC40IDEuMSAzMTguOSAxLjZRMzE5LjQgMi4xIDMxOS40IDIuOVYxNi43UTMxOS40IDE3LjQgMzE4LjkgMTcuOVEzMTguNCAxOC40IDMxNy43IDE4LjRaIiBpZD0icGF0aDEiIC8+CiAgICA8cGF0aCBmaWxsPSIjRkZGRkZGIiBkPSJNMzI4LjEgNzQuMVYyNy45UTMyOC4xIDE1LjEgMzM1LjkgNy42UTM0My43IDAgMzU2LjYgMFEzNjkuNiAwIDM3Ny40IDcuNlEzODUuMSAxNS4xIDM4NS4xIDI3LjlWMjkuNFEzODUuMSAzMC4xIDM4NC42IDMwLjZRMzg0LjEgMzEuMSAzODMuNCAzMS4xTDM2Ni43IDMxLjlRMzY1IDMxLjkgMzY1IDMwLjNWMjYuNlEzNjUgMjIuNCAzNjIuNyAxOS45UTM2MC40IDE3LjMgMzU2LjYgMTcuM1EzNTIuOSAxNy4zIDM1MC42IDE5LjlRMzQ4LjMgMjIuNCAzNDguMyAyNi42Vjc1LjlRMzQ4LjMgODAgMzUwLjYgODIuNVEzNTIuOSA4NSAzNTYuNiA4NVEzNjAuNCA4NSAzNjIuNyA4Mi41UTM2NSA4MCAzNjUgNzUuOVY3MlEzNjUgNzEuMyAzNjUuNSA3MC44UTM2NiA3MC4zIDM2Ni43IDcwLjNMMzgzLjQgNzFRMzg0LjEgNzEgMzg0LjYgNzEuNVEzODUuMSA3MiAzODUuMSA3Mi43Vjc0LjFRMzg1LjEgODcgMzc3LjMgOTQuNlEzNjkuNCAxMDIuMyAzNTYuNiAxMDIuM1EzNDMuNyAxMDIuMyAzMzUuOSA5NC42UTMyOC4xIDg3IDMyOC4xIDc0LjFaIE0zOTQuNCA3NFYyOC4zUTM5NC40IDE1LjQgNDAyLjMgNy43UTQxMC4xIDAgNDIzLjMgMFE0MzYuNCAwIDQ0NC40IDcuN1E0NTIuMyAxNS40IDQ1Mi4zIDI4LjNWNzRRNDUyLjMgODYuOSA0NDQuNCA5NC42UTQzNi40IDEwMi4zIDQyMy4zIDEwMi4zUTQxMC4xIDEwMi4zIDQwMi4zIDk0LjZRMzk0LjQgODYuOSAzOTQuNCA3NFpNNDMyLjEgNzQuOVYyNy40UTQzMi4xIDIyLjkgNDI5LjcgMjAuMVE0MjcuMyAxNy4zIDQyMy4zIDE3LjNRNDE5LjMgMTcuMyA0MTYuOSAyMC4xUTQxNC42IDIyLjkgNDE0LjYgMjcuNFY3NC45UTQxNC42IDc5LjQgNDE2LjkgODIuMlE0MTkuMyA4NSA0MjMuMyA4NVE0MjcuMyA4NSA0MjkuNyA4Mi4yUTQzMi4xIDc5LjQgNDMyLjEgNzQuOVogTTUwNiAxLjFINTIyLjZRNTIzLjMgMS4xIDUyMy44IDEuNlE1MjQuMyAyLjEgNTI0LjMgMi45Vjk5LjRRNTI0LjMgMTAwLjEgNTIzLjggMTAwLjZRNTIzLjMgMTAxLjEgNTIyLjYgMTAxLjFINTAzLjdRNTAyLjMgMTAxLjEgNTAxLjkgOTkuN0w0ODQuMSA0NC40UTQ4NCA0NCA0ODMuNiA0NC4xUTQ4My4zIDQ0LjEgNDgzLjMgNDQuNkw0ODMuNCA5OS40UTQ4My40IDEwMC4xIDQ4Mi45IDEwMC42UTQ4Mi40IDEwMS4xIDQ4MS43IDEwMS4xSDQ2NS4xUTQ2NC40IDEwMS4xIDQ2My45IDEwMC42UTQ2My40IDEwMC4xIDQ2My40IDk5LjRWMi45UTQ2My40IDIuMSA0NjMuOSAxLjZRNDY0LjQgMS4xIDQ2NS4xIDEuMUg0ODMuOVE0ODUuMyAxLjEgNDg1LjcgMi42TDUwMy42IDU3LjlRNTAzLjcgNTguMyA1MDQuMSA1OC4yUTUwNC40IDU4LjEgNTA0LjQgNTcuN0w1MDQuMyAyLjlRNTA0LjMgMi4xIDUwNC44IDEuNlE1MDUuMyAxLjEgNTA2IDEuMVogTTU5NCAyLjlWMTYuN1E1OTQgMTcuNCA1OTMuNSAxNy45UTU5MyAxOC40IDU5Mi4zIDE4LjRINTc0LjRRNTczLjcgMTguNCA1NzMuNyAxOS4xVjk5LjRRNTczLjcgMTAwLjEgNTczLjIgMTAwLjZRNTcyLjcgMTAxLjEgNTcyIDEwMS4xSDU1NS4zUTU1NC42IDEwMS4xIDU1NC4xIDEwMC42UTU1My42IDEwMC4xIDU1My42IDk5LjRWMTkuMVE1NTMuNiAxOC40IDU1Mi45IDE4LjRINTM1LjdRNTM1IDE4LjQgNTM0LjUgMTcuOVE1MzQgMTcuNCA1MzQgMTYuN1YyLjlRNTM0IDIuMSA1MzQuNSAxLjZRNTM1IDEuMSA1MzUuNyAxLjFINTkyLjNRNTkzIDEuMSA1OTMuNSAxLjZRNTk0IDIuMSA1OTQgMi45WiBNNjQxLjEgOTkuNyA2MzAuMSA2MC4zUTYyOS45IDU5LjcgNjI5LjQgNTkuN0g2MjQuNlE2MjMuOSA1OS43IDYyMy45IDYwLjRWOTkuNFE2MjMuOSAxMDAuMSA2MjMuNCAxMDAuNlE2MjIuOSAxMDEuMSA2MjIuMSAxMDEuMUg2MDUuNFE2MDQuNyAxMDEuMSA2MDQuMiAxMDAuNlE2MDMuNyAxMDAuMSA2MDMuNyA5OS40VjIuOVE2MDMuNyAyLjEgNjA0LjIgMS42UTYwNC43IDEuMSA2MDUuNCAxLjFINjM0LjNRNjQyLjEgMS4xIDY0OC4zIDQuOVE2NTQuNCA4LjcgNjU3LjggMTUuNlE2NjEuMSAyMi40IDY2MS4xIDMxLjNRNjYxLjEgMzkuNyA2NTcuOSA0Ni4xUTY1NC43IDUyLjYgNjQ5IDU2LjFRNjQ4LjcgNTYuMyA2NDguNiA1Ni41UTY0OC40IDU2LjcgNjQ4LjYgNTdMNjYxLjcgOTkuMUw2NjEuOSA5OS43UTY2MS45IDEwMS4xIDY2MC4zIDEwMS4xSDY0My4xUTY0MS42IDEwMS4xIDY0MS4xIDk5LjdaTTYyMy45IDE5LjFWNDMuNlE2MjMuOSA0NC4zIDYyNC42IDQ0LjNINjMxUTYzNS40IDQ0LjMgNjM4LjIgNDAuOFE2NDEgMzcuMyA2NDEgMzEuNFE2NDEgMjUuNCA2MzguMiAyMS45UTYzNS40IDE4LjQgNjMxIDE4LjRINjI0LjZRNjIzLjkgMTguNCA2MjMuOSAxOS4xWiBNNjY5LjYgNzRWMjguM1E2NjkuNiAxNS40IDY3Ny40IDcuN1E2ODUuMyAwIDY5OC40IDBRNzExLjYgMCA3MTkuNSA3LjdRNzI3LjQgMTUuNCA3MjcuNCAyOC4zVjc0UTcyNy40IDg2LjkgNzE5LjUgOTQuNlE3MTEuNiAxMDIuMyA2OTguNCAxMDIuM1E2ODUuMyAxMDIuMyA2NzcuNCA5NC42UTY2OS42IDg2LjkgNjY5LjYgNzRaTTcwNy4zIDc0LjlWMjcuNFE3MDcuMyAyMi45IDcwNC45IDIwLjFRNzAyLjQgMTcuMyA2OTguNCAxNy4zUTY5NC40IDE3LjMgNjkyLjEgMjAuMVE2ODkuNyAyMi45IDY4OS43IDI3LjRWNzQuOVE2ODkuNyA3OS40IDY5Mi4xIDgyLjJRNjk0LjQgODUgNjk4LjQgODVRNzAyLjQgODUgNzA0LjkgODIuMlE3MDcuMyA3OS40IDcwNy4zIDc0LjlaIE03MzguNiA5OS40VjIuOVE3MzguNiAyLjEgNzM5LjEgMS42UTczOS42IDEuMSA3NDAuMyAxLjFINzU3UTc1Ny43IDEuMSA3NTguMiAxLjZRNzU4LjcgMi4xIDc1OC43IDIuOVY4My4xUTc1OC43IDgzLjkgNzU5LjQgODMuOUg3ODkuNFE3OTAuMSA4My45IDc5MC42IDg0LjRRNzkxLjEgODQuOSA3OTEuMSA4NS42Vjk5LjRRNzkxLjEgMTAwLjEgNzkwLjYgMTAwLjZRNzkwLjEgMTAxLjEgNzg5LjQgMTAxLjFINzQwLjNRNzM5LjYgMTAxLjEgNzM5LjEgMTAwLjZRNzM4LjYgMTAwLjEgNzM4LjYgOTkuNFoiIGlkPSJwYXRoMiIgLz4KICA8L2c+Cjwvc3ZnPg=="

    // Supabase configuration is retained for legacy password-reset/logout helpers.
    // Never put a secret/service-role key or database URL in this plugin.
    property string supabaseUrl: "https://hlvcdocdmfpdpoigjetx.supabase.co"
    property string supabaseKey: "sb_publishable_xBs_9larGHI3HrkvuRS_Jg_25kMH8M2"

    // ------------------------------------------------------------------
    // SCORECONTROL BACKEND
    // Project operations go through the backend. Login uses the website's
    // `/api/auth/login` payload; the plugin never writes to the database.
    // ------------------------------------------------------------------
    // Live site on Vercel. To test against a backend running on your own
    // computer instead, use "http://127.0.0.1:3000" for serverOrigin.
    property string serverOrigin: "https://scorecontrol.vercel.app"
    property string apiBase: serverOrigin + "/api"
    // The backend checks the Origin on state-changing cookie requests.
    property string apiOrigin: serverOrigin

    // ------------------------------------------------------------------
    // PROJECT STATE
    // ------------------------------------------------------------------
    property bool backendLoggedIn: false
    property bool projectBusy: false
    property string projectError: ""
    property string currentProjectId: ""
    property string currentProjectName: ""
    property string currentProjectSlug: ""
    property string currentProjectRole: ""
    property string currentBranch: "main"
    // Message typed on Create Project. Kept until the first commit is made,
    // then sent as that commit's "message" (see buildCommitMetadata).
    property string firstCommitMessage: ""

    // ------------------------------------------------------------------
    // DASHBOARD (all of the user's projects, newest first)
    // ------------------------------------------------------------------
    property var userProjects: []
    property bool projectsLoading: false
    property string projectsError: ""

    // ------------------------------------------------------------------
    // CURRENT COMMIT (head of currentBranch, loaded from the backend)
    // ------------------------------------------------------------------
    property bool commitLoading: false
    property string commitError: ""
    property bool hasCommit: false
    property string commitHash: ""
    property string commitShortHash: ""
    property string commitMessage: ""
    property string commitDate: ""
    property string commitAuthor: ""

    // COMMIT / PULL-REQUEST STATE
    property bool commitBusy: false
    property string commitStatus: ""
    property string pendingCommitMessage: ""
    property string forkBranchName: ""
    property var pendingCommitMetadata: null
    property string pendingCommitXml: ""
    property string pendingCommitMscx: ""
    property string pendingCommitAudioSettings: ""
    // AI COMMIT MESSAGE (POST /commit-message-suggestions). Advisory only:
    // it fills the Summary/Description boxes and never blocks committing.
    property bool suggestBusy: false
    property string suggestError: ""
    property string suggestInfo: ""          // e.g. "Suggested by Claude"
    property string pendingAiSummary: ""     // sent as aiSummary with the commit
    property string aiSummaryScoreXml: ""    // the score the summary describes
    property string pendingCommitKey: ""
    property var openPullRequests: []
    property bool pullRequestsLoading: false
    property bool mergeBusy: false
    property string mergeStatus: ""
    property var mergeConflicts: []
    // The user's pick for each conflict: { "<conflict key>": "ours" | "theirs" }.
    // "ours" keeps the target branch's version, "theirs" the source branch's.
    property var conflictChoices: ({})
    // true when the last merge attempt sent choices (to explain conflicts that remain)
    property bool mergeSentChoices: false
    // One-time message shown on Home (e.g. after a commit); cleared when Home is left.
    property string homeNotice: ""
    property int mergePollNumber: 0

    // PULL / HISTORY / BRANCH STATE
    property var projectBranches: []
    property bool branchesLoading: false
    property string branchesError: ""
    property bool createBranchFormOpen: false
    property bool createBranchBusy: false
    property string createBranchError: ""
    property string createBranchInfo: ""
    property string currentProjectDefaultBranch: "main"
    property bool showArchivedBranches: false
    property string confirmArchiveBranch: ""
    property string branchActionBusy: ""
    // PULL REQUEST SCREENS
    property var pullsList: []
    property bool pullsLoading: false
    property string pullsError: ""
    property string pullsFilter: "open"
    property bool createPullFormOpen: false
    property bool createPullBusy: false
    property string createPullError: ""
    property int currentPullNumber: 0
    property var currentPull: null
    property bool pullDetailLoading: false
    property string pullDetailError: ""
    property var pullChanges: null
    property bool pullChangesLoading: false
    property string pullChangesError: ""
    property bool pullUpdateBusy: false
    property int mergePollAttempts: 0
    property var historyCommits: []
    property bool historyLoading: false
    property string historyError: ""
    property string historyCursor: ""
    property var selectedHistoryCommit: null
    property bool pullBusy: false
    property string pullStatus: ""
    property bool skipNextHomeCommitRefresh: false
    property int currentCommitLoadGeneration: 0
    property string pendingPullPath: ""
    property string pendingPullBranch: ""
    property string pendingPullHash: ""
    property var pendingPullCommit: null
    property var pendingPullOriginalScore: null
    property var pendingPullBaselineScore: null
    property string pendingPullPhase: ""
    property int pendingPullAttempts: 0

    FileIO {
        id: scoreFileIO
    }

    // Dedicated FileIO + QProcess for ensuring the local artifacts subfolder exists.
    FileIO {
        id: dirCheckFileIO
    }
    QProcess {
        id: dirProcess
    }
    property bool artifactsDirReady: false
    property bool artifactsMigrated: false

    // LOCAL STASH STATE
    FileIO {
        id: stashFileIO
    }

    FileIO {
        id: sessionFileIO
    }
    property string stashPrompt: ""          // "", "leave" or "restore"
    property string stashFromBranch: ""
    property string stashTargetBranch: ""
    property var stashContinue: null
    property var stashTargetInfo: null
    property bool stashBusy: false
    property string stashError: ""
    property bool pendingPullKeepFile: false
    property bool pendingPullFromStash: false
    // MusicXML of the open score as of the last commit, pull, or restore
    // (encoding date removed). "" when unknown. Used to tell whether the
    // score has changes worth saving before a branch switch.
    property string syncedScoreXml: ""
    property int baselineExportAttempts: 0
    property bool switchCheckBusy: false
    // The branch whose stash is open right now (restored and not replaced since).
    // Only committing that work deletes the stash.
    property string restoredStashBranch: ""
    property string pendingPullDoneText: ""
    // Which project and commit the open score came from (see rememberOpenScore).
    // The open score is recognized by its name: MuseScore can hand plugins a new
    // score object on every read of curScore, so comparing objects doesn't work.
    property bool hasTrackedScore: false
    property string trackedScoreName: ""
    property string scoreProjectId: ""
    property string scoreProjectName: ""
    property string scoreBranch: ""
    property string scoreCommitHash: ""
    property string syncState: ""
    property string syncError: ""
    property string syncHeadHash: ""
    property int syncCommitsAhead: 0
    property int syncGeneration: 0
    // false: the leave prompt can't offer "Save" (the open score is another project's)
    property bool stashPromptAllowSave: true

    // Like the commit export, the stash export starts on a timer rather than
    // straight from the button click.
    Timer {
        id: baselineExportTimer
        interval: 500
        repeat: false
        onTriggered: runBaselineExport()
    }

    Timer {
        id: switchCheckTimer
        interval: 100
        repeat: false
        onTriggered: runSwitchCheck()
    }

    Timer {
        id: stashExportTimer
        interval: 100
        repeat: false
        onTriggered: saveStash(stashFromBranch, function(ok, error) {
            stashBusy = false
            if (!ok) {
                stashError = error + " Your work was not saved."
                return
            }
            continueBranchSwitch()
        })
    }

    property string pendingExportPath: ""
    property var pendingExportCallback: null
    property int exportPollAttempts: 0

    Timer {
        id: mergeConflictTimer
        interval: 2500
        repeat: false
        onTriggered: pollMergePullRequest(mergePollNumber)
    }

    Timer {
        id: suggestExportTimer
        interval: 100
        repeat: false
        onTriggered: exportForSuggestion()
    }

    Timer {
        id: commitExportTimer
        interval: 100
        repeat: false
        onTriggered: exportPendingCommit()
    }

    Timer {
        id: exportOutputTimer
        interval: 200
        repeat: false
        onTriggered: pollScoreExportOutput()
    }

    Timer {
        id: pullReplacementTimer
        interval: 100
        repeat: false
        onTriggered: pollPullReplacement()
    }

    // PROJECT MEMBERS
    property var projectMembers: []
    // The owner comes back separately from the member list ({ owner, members }).
    property var projectOwner: null
    property bool membersLoading: false
    property bool membersBusy: false
    property string membersError: ""
    property string membersInfo: ""

    // ------------------------------------------------------------------
    // Identity and legacy Supabase tokens are kept in memory.
    // ------------------------------------------------------------------
    property bool authBusy: false
    property string authError: ""
    property string authInfo: ""
    // Shown on the login button while checking the session and loading projects.
    property string authStage: ""
    property string accessToken: ""
    property string refreshToken: ""
    property bool keepSignedIn: true
    property bool canPersistSession: false
    property bool sessionDirChecked: false
    property string cachedPrivateSessionDir: ""
    property bool sessionRestoreAttempted: false

    Timer {
        id: sessionRestoreTimer
        interval: 80
        repeat: false
        onTriggered: restorePersistedSession()
    }

    Component.onCompleted: {
        sessionRestoreTimer.start()
    }

    // Resolve a private, non-synced user-local app-data folder OUTSIDE Documents/.
    // Verifies writability with a probe file (avoiding FileIO.exists() on directories/hidden folders).
    // Fails closed (returns "") if a private location cannot be verified or created,
    // so tokens are never written inside Documents/ or OneDrive/iCloud folders.
    function privateSessionDir() {
        if (sessionDirChecked)
            return cachedPrivateSessionDir
        sessionDirChecked = true
        cachedPrivateSessionDir = ""
        canPersistSession = false

        var pf = pluginFolder()
        if (pf === "")
            return ""

        var parentDir = ""
        var targetDir = ""
        if (Qt.platform.os === "windows") {
            var winMatch = pf.match(/^([A-Za-z]:\/Users\/[^\/]+)/i)
            if (!winMatch)
                return ""
            parentDir = winMatch[1] + "/AppData/Local"
            targetDir = parentDir + "/ScoreControl"
        } else if (Qt.platform.os === "osx") {
            var macMatch = pf.match(/^\/?(Users\/[^\/]+)/)
            if (!macMatch)
                return ""
            parentDir = "/" + macMatch[1] + "/Library/Application Support"
            targetDir = parentDir + "/ScoreControl"
        } else if (Qt.platform.os === "linux") {
            var linMatch = pf.match(/^\/?(home\/[^\/]+)/)
            if (!linMatch)
                return ""
            parentDir = "/" + linMatch[1]
            targetDir = parentDir + "/.config/scorecontrol"
        } else {
            return ""
        }

        try {
            if (Qt.platform.os === "windows") {
                var winParent = parentDir.replace(/\//g, "\\").replace(/"/g, "")
                var winTarget = targetDir.replace(/\//g, "\\").replace(/"/g, "")
                dirProcess.start('cmd /c if exist "' + winParent + '" if not exist "' + winTarget + '" mkdir "' + winTarget + '"')
            } else {
                var escParent = parentDir.replace(/'/g, "'\\''")
                var escDir = targetDir.replace(/'/g, "'\\''")
                dirProcess.start("/bin/sh -c \"if [ -d '" + escParent + "' ]; then mkdir -p '" + escDir + "' && chmod 700 '" + escDir + "'; fi\"")
            }
            dirProcess.waitForFinished(2000)
        } catch (e) {
            console.warn("Could not create private session folder: " + e)
            return ""
        }

        // Verify writability with a regular probe file (FileIO.exists() on hidden/system dirs is unreliable).
        var probePath = targetDir + "/.sc-probe"
        try {
            dirCheckFileIO.source = probePath
            dirCheckFileIO.write("ok")
            if (!dirCheckFileIO.exists())
                return ""
            dirCheckFileIO.remove()
        } catch (e) {
            console.warn("Private session folder is not writable: " + e)
            return ""
        }

        cachedPrivateSessionDir = targetDir
        canPersistSession = true
        return cachedPrivateSessionDir
    }

    function sessionFilePath() {
        var dir = privateSessionDir()
        return dir !== "" ? (dir + "/session.json") : ""
    }

    function lockSessionFilePermissions(path) {
        if (path === "" || Qt.platform.os === "windows")
            return
        try {
            var esc = path.replace(/'/g, "'\\''")
            dirProcess.start("/bin/sh -c \"chmod 600 '" + esc + "'\"")
            dirProcess.waitForFinished(1500)
        } catch (e) {
            console.warn("Could not set session file permissions: " + e)
        }
    }

    function clearLegacyDocumentsSession() {
        try {
            var legacy = artifactsFolder()
            if (legacy !== "") {
                sessionFileIO.source = legacy + "/scorecontrol-session.json"
                if (sessionFileIO.exists())
                    sessionFileIO.remove()
            }
        } catch (e) {
            // ignore cleanup errors
        }
    }

    function savePersistedSession() {
        clearLegacyDocumentsSession()
        if (!keepSignedIn || refreshToken === "")
            return
        var path = sessionFilePath()
        if (path === "")
            return
        try {
            sessionFileIO.source = path
            sessionFileIO.write(JSON.stringify({
                serverOrigin: serverOrigin,
                refreshToken: refreshToken,
                userEmail: userEmail,
                currentUserId: currentUserId,
                savedAt: new Date().toISOString()
            }))
            lockSessionFilePermissions(path)
        } catch (e) {
            console.warn("Could not save session: " + e)
        }
    }

    function clearPersistedSession() {
        clearLegacyDocumentsSession()
        var path = sessionFilePath()
        if (path === "")
            return
        try {
            sessionFileIO.source = path
            if (sessionFileIO.exists())
                sessionFileIO.remove()
        } catch (e) {
            console.warn("Could not clear saved session: " + e)
        }
    }

    function restorePersistedSession() {
        if (sessionRestoreAttempted || backendLoggedIn || authBusy)
            return
        sessionRestoreAttempted = true
        clearLegacyDocumentsSession()
        var path = sessionFilePath()
        if (path === "")
            return
        var saved = null
        try {
            sessionFileIO.source = path
            if (!sessionFileIO.exists())
                return
            saved = JSON.parse(sessionFileIO.read())
        } catch (e) {
            clearPersistedSession()
            return
        }
        if (!saved || !saved.refreshToken || saved.serverOrigin !== serverOrigin)
            return

        keepSignedIn = true
        authBusy = true
        authStage = "Restoring your session..."
        authError = ""
        authInfo = ""
        apiRequest("POST", "/auth/refresh", { refreshToken: saved.refreshToken }, function(status, body) {
            if (status === 200) {
                var data = body.data || {}
                if (data.accessToken) {
                    accessToken = data.accessToken
                    refreshToken = data.refreshToken || saved.refreshToken
                    var user = data.user || {}
                    currentUserId = user.id || saved.currentUserId || ""
                    userEmail = user.email || user.username || saved.userEmail || ""
                    backendLoggedIn = true
                    savePersistedSession()
                    authStage = "Loading your projects..."
                    loadProjects(function(loaded) {
                        authBusy = false
                        authStage = ""
                        if (loaded && userProjects.length === 0)
                            currentScreen = "createProject"
                        else
                            currentScreen = "dashboard"
                    })
                    return
                }
            }
            authBusy = false
            authStage = ""
            if (status === 401 || status === 400) {
                // Token expired or revoked — remove stale session quietly.
                clearPersistedSession()
            } else {
                authInfo = "Could not reach ScoreControl to restore your session. Sign in below or try again when online."
            }
        })
    }
    property string userEmail: ""
    property string currentUserId: ""

    function authRequest(path, payload, token, callback) {
        var xhr = new XMLHttpRequest()
        xhr.onreadystatechange = function() {
            if (xhr.readyState !== XMLHttpRequest.DONE)
                return
            var body = {}
            try {
                body = JSON.parse(xhr.responseText)
            } catch (e) {
                // empty or non-JSON body
            }
            callback(xhr.status, body)
        }
        xhr.open("POST", supabaseUrl + path)
        xhr.setRequestHeader("Content-Type", "application/json")
        xhr.setRequestHeader("apikey", supabaseKey)
        if (token !== "")
            xhr.setRequestHeader("Authorization", "Bearer " + token)
        xhr.send(JSON.stringify(payload))
    }

    function errorText(status, body) {
        if (status === 0)
            return "Could not reach the server. Check your connection and the Supabase URL."
        if (body.msg) return body.msg
        if (body.error_description) return body.error_description
        if (body.message) return body.message
        if (body.error) return body.error
        return "Something went wrong (HTTP " + status + ")."
    }

    // The plugin adds client="plugin" to the website login shape. This tells the
    // API to return tokens and bypass the browser-cookie origin/CSRF check.
    // rememberMe=false is kept for parity with the website.
    function websiteLoginRequest(identifier, password, callback) {
        var xhr = new XMLHttpRequest()
        xhr.onreadystatechange = function() {
            if (xhr.readyState !== XMLHttpRequest.DONE)
                return
            var body = {}
            try {
                body = JSON.parse(xhr.responseText)
            } catch (e) {
                // empty or non-JSON body
            }
            callback(xhr.status, body)
        }
        xhr.open("POST", apiBase + "/auth/login")
        xhr.setRequestHeader("Content-Type", "application/json")
        xhr.setRequestHeader("X-Client", "scorecontrol-plugin/0.1.0")
        xhr.send(JSON.stringify({
            identifier: identifier,
            password: password,
            rememberMe: false,
            client: "plugin"
        }))
    }

    // Request to the backend using the existing API cookie session.
    function apiRequest(method, path, payload, callback) {
        var xhr = new XMLHttpRequest()
        var handled = false
        function finish(status, body) {
            if (handled) return
            handled = true
            callback(status, body)
        }
        xhr.onreadystatechange = function() {
            if (xhr.readyState !== XMLHttpRequest.DONE)
                return
            var body = {}
            try {
                body = JSON.parse(xhr.responseText)
            } catch (e) {
                // empty or non-JSON body
            }
            finish(xhr.status, body)
        }
        xhr.timeout = 30000
        xhr.ontimeout = function() {
            finish(0, { error: { code: "SERVICE_UNAVAILABLE",
                                 message: "The request timed out. Check your connection and try again." } })
        }
        xhr.onerror = function() {
            finish(0, { error: { code: "SERVICE_UNAVAILABLE",
                                 message: "Could not reach the ScoreControl server." } })
        }
        xhr.open(method, apiBase + path)
        xhr.setRequestHeader("Content-Type", "application/json")
        xhr.setRequestHeader("X-Client", "scorecontrol-plugin/0.1.0")
        if (accessToken !== "")
            xhr.setRequestHeader("Authorization", "Bearer " + accessToken)
        xhr.send(payload ? JSON.stringify(payload) : null)
    }

    // Display-only helpers: keep API values ("main", "EDITOR", "merged") untouched while
    // showing composer-friendly labels in the UI.
    function displayBranch(name) {
        if (!name || name === "")
            return "(removed draft)"
        return name === "main" ? "Main Score" : name
    }

    function displayPullStatus(status) {
        if (status === "merged") return "Combined"
        if (status === "open") return "Open"
        if (status === "closed") return "Closed"
        if (status === "all") return "All"
        return status || ""
    }

    function displayLayer(layer) {
        var l = String(layer || "").toLowerCase()
        if (l === "notation") return "Music notation"
        if (l === "audio") return "Playback & mixer"
        if (l === "metadata") return "Score info"
        if (l === "part") return "Parts & instruments"
        if (l === "style") return "Page layout & engraving"
        if (l === "automation") return "Playback automation"
        if (l === "spanner") return "Markings & expression"
        if (l === "file") return "Attached file"
        return layer || ""
    }

    // Backend errors look like { error: { code, message, fields? } }.
    function apiErrorText(status, body) {
        if (status === 0)
            return "Could not reach ScoreControl. Check your internet connection."
        var e = body.error
        if (e) {
            if (e.code === "UNAUTHENTICATED" || e.code === "TOKEN_EXPIRED")
                return "Your sign-in session ended. Sign out and sign back in."
            if (e.code === "FORBIDDEN")
                return "Your permission level on this project doesn't allow that action."
            if (e.code === "RATE_LIMITED")
                return "Too many requests in a short time. Wait a moment and try again."
            if (e.code === "INTERNAL_ERROR")
                return "Something went wrong on our side. Please try again in a moment."
            var text = e.message || e.code
            if (e.fields)
                text += " " + JSON.stringify(e.fields)
            return text
        }
        return "Something went wrong. Please try again."
    }

    // Called after a successful ScoreControl API signup. Confirm the cookie
    // session with /auth/me before loading projects and routing:
    //   has projects -> dashboard (all projects, newest first)
    //   no projects  -> create project
    //   server error -> dashboard, which shows the error and a Retry button
    // authBusy stays on until routing is done, so the login button shows progress.
    function routeAfterApiSignUp(fallbackIdentity) {
        backendLoggedIn = true
        userEmail = fallbackIdentity
        currentUserId = ""
        projectError = ""
        projectsError = ""
        authBusy = true
        authStage = "Checking your account..."
        apiRequest("GET", "/auth/me", null, function(status, body) {
            if (status !== 200) {
                backendLoggedIn = false
                authBusy = false
                authStage = ""
                authError = "Signed in, but couldn't verify your ScoreControl session: "
                            + apiErrorText(status, body)
                currentScreen = "login"
                return
            }
            var data = body.data || {}
            var user = data.user || data
            userEmail = user.email || user.username || fallbackIdentity
            currentUserId = user.id || user.userId || data.userId || ""
            authStage = "Loading your projects..."
            loadProjects(function(loaded) {
                authBusy = false
                authStage = ""
                if (loaded && userProjects.length === 0)
                    currentScreen = "createProject"
                else
                    currentScreen = "dashboard"
            })
        })
    }

    function backendLogIn(email, password, callback) {
        websiteLoginRequest(email, password, function(status, body) {
            var data = body.data || {}
            if (status === 200 && data.accessToken) {
                accessToken = data.accessToken
                refreshToken = data.refreshToken || ""
                var user = data.user || {}
                currentUserId = user.id || ""
                userEmail = user.email || user.username || email
                if (keepSignedIn)
                    savePersistedSession()
                else
                    clearPersistedSession()
            }
            backendLoggedIn = (status === 200 && accessToken !== "")
            callback(backendLoggedIn,
                     backendLoggedIn ? "" : apiErrorText(status, body))
        })
    }

    // ScoreControl login followed by project loading.
    function routeAfterSignIn(email, password) {
        projectError = ""
        projectsError = ""
        authBusy = true
        authStage = "Connecting..."
        backendLogIn(email, password, function(ok, message) {
            if (!ok) {
                authBusy = false
                authStage = ""
                userProjects = []
                projectsError = "Signed in, but couldn't connect to the ScoreControl server: "
                                 + message
                currentScreen = "dashboard"
                return
            }
            authStage = "Loading your projects..."
            loadProjects(function(loaded) {
                authBusy = false
                authStage = ""
                if (loaded && userProjects.length === 0)
                    currentScreen = "createProject"
                else
                    currentScreen = "dashboard"
            })
        })
    }

    // createdAt per the API contract; created_at in case the route returns raw rows.
    function projectCreatedAt(p) {
        var iso = p.createdAt || p.created_at || ""
        var t = iso ? new Date(iso).getTime() : NaN
        return isNaN(t) ? 0 : t
    }

    // Newest first. Projects without a usable date go last.
    function sortProjectsNewestFirst(list) {
        var copy = list.slice()
        copy.sort(function(a, b) { return projectCreatedAt(b) - projectCreatedAt(a) })
        return copy
    }

    // GET /api/projects -> { data: { projects: [...] } }
    // callback(loaded): loaded is false when the request failed.
    function loadProjects(callback) {
        if (!backendLoggedIn) {
            projectsError = "Not connected to the ScoreControl server. Log out and log in again."
            if (callback) callback(false)
            return
        }
        projectsLoading = true
        projectsError = ""
        apiRequest("GET", "/projects", null, function(status, body) {
            projectsLoading = false
            if (status !== 200) {
                if (status === 401)
                    backendLoggedIn = false
                projectsError = apiErrorText(status, body)
                if (callback) callback(false)
                return
            }
            var data = body.data || {}
            var list = data.projects || data
            userProjects = sortProjectsNewestFirst(Array.isArray(list) ? list : [])
            if (callback) callback(true)
        })
    }

    // Dashboard -> Home for the chosen project.
    function openProject(p) {
        currentProjectId = p.id || ""
        currentProjectName = p.name || ""
        currentProjectSlug = p.slug || ""
        currentProjectRole = String(p.role || p.memberRole || "").toUpperCase()
        currentBranch = p.defaultBranch || (p.head && p.head.name) || "main"
        currentProjectDefaultBranch = p.defaultBranch || "main"
        restoredStashBranch = ""
        syncedScoreXml = ""
        syncState = ""
        syncHeadHash = ""
        firstCommitMessage = ""
        clearCommit()
        currentScreen = "home"   // the Home screen loads the commit when it opens
    }

    // POST /api/projects creates the project and its empty main branch.
    function createProject(name, description, slug) {
        projectError = ""
        name = name.trim()
        description = (description || "").trim()
        slug = (slug || "").trim()
        if (name === "") {
            projectError = "Enter a project name."
            return
        }
        if (!backendLoggedIn) {
            projectError = "Not connected to the ScoreControl server. Log out and log in again."
            return
        }
        projectBusy = true
        var payload = { name: name }
        if (description !== "")
            payload.description = description   // optional; saved to projects.description
        apiRequest("POST", "/projects", payload, function(status, body) {
            projectBusy = false
            if (status !== 201 && status !== 200) {
                if (status === 401)
                    backendLoggedIn = false
                projectError = apiErrorText(status, body)
                return
            }
            var data = body.data || {}
            var p = data.project || data
            currentProjectId = p.id || ""
            currentProjectName = p.name || name
            currentProjectSlug = p.slug || ""
            currentProjectRole = "OWNER"
            currentBranch = (data.branch && data.branch.name) ? data.branch.name
                          : (p.defaultBranch || "main")
            currentProjectDefaultBranch = p.defaultBranch || currentBranch
            restoredStashBranch = ""
            syncedScoreXml = ""
            // The open score becomes this new project's (empty) main.
            rememberOpenScore("")
            // Save the commit message for the project's first commit.
            firstCommitMessage = commitMessageField.text.trim()
            resetCreateProjectForm()
            clearCommit()
            currentScreen = "home"   // the Home screen loads the commit when it opens
        })
    }

    function projectMemberRole(member) {
        return String(member.role || "").toUpperCase()
    }

    function projectMemberUserId(member) {
        var user = member.user || {}
        return String(member.userId || member.user_id || user.id || member.id || "")
    }

    function projectMemberName(member) {
        var user = member.user || {}
        return member.username || user.username || member.email || user.email
                || ("User " + projectMemberUserId(member).substring(0, 8))
    }

    function canManageProjectMembers() {
        return currentProjectRole === "OWNER" || currentProjectRole === "ADMIN"
    }

    function canEditProjectMember(member) {
        var role = projectMemberRole(member)
        if (!canManageProjectMembers() || role === "OWNER")
            return false
        return currentProjectRole === "OWNER" || role !== "ADMIN"
    }

    function canRemoveProjectMember(member) {
        var role = projectMemberRole(member)
        if (role === "OWNER")
            return false
        var isSelf = currentUserId !== "" && projectMemberUserId(member) === currentUserId
        if (isSelf)
            return true
        if (!canManageProjectMembers())
            return false
        return currentProjectRole === "OWNER" || role !== "ADMIN"
    }

    function displayRole(role) {
        var r = String(role || "").toUpperCase()
        if (r === "OWNER") return "Owner"
        if (r === "ADMIN") return "Manager"
        if (r === "EDITOR") return "Collaborator"
        if (r === "VIEWER") return "Viewer"
        return r ? (r.charAt(0) + r.substring(1).toLowerCase()) : ""
    }

    function roleFromDisplay(label) {
        var l = String(label || "").toLowerCase()
        if (l === "manager" || l === "admin") return "ADMIN"
        if (l === "collaborator" || l === "editor") return "EDITOR"
        return "VIEWER"
    }

    // One line under a member's name on the Members screen (API contract roles).
    function roleDescription(role) {
        role = String(role || "").toUpperCase()
        if (role === "ADMIN") return "Manages members and drafts"
        if (role === "EDITOR") return "Can save versions, create drafts, and combine changes"
        if (role === "VIEWER") return "Read-only — can view and open latest versions"
        return ""
    }

    // The owner (wantOwner = true) or everyone else, for the Members screen.
    // GET /members returns the owner separately ({ owner: { id, username } });
    // it's shaped like a member row here so both lists use the same helpers.
    function membersByRole(wantOwner) {
        var ownerId = projectOwner ? String(projectOwner.id || "") : ""
        var out = []
        if (wantOwner && projectOwner)
            out.push({ user: projectOwner, userId: ownerId, role: "OWNER" })
        for (var i = 0; i < projectMembers.length; ++i) {
            var m = projectMembers[i]
            var isOwner = projectMemberRole(m) === "OWNER"
                          || (ownerId !== "" && projectMemberUserId(m) === ownerId)
            if (isOwner === wantOwner && !(wantOwner && projectOwner))
                out.push(m)
        }
        return out
    }

    // GET /api/projects/:id/members. The API remains authoritative for access.
    function loadProjectMembers() {
        if (currentProjectId === "" || !backendLoggedIn) {
            membersError = "Not connected to the ScoreControl server. Log out and log in again."
            return
        }
        membersLoading = true
        membersError = ""
        projectMembers = []
        projectOwner = null
        apiRequest("GET", "/projects/" + encodeURIComponent(currentProjectId) + "/members",
                   null, function(status, body) {
            membersLoading = false
            if (status !== 200) {
                if (status === 401)
                    backendLoggedIn = false
                membersError = apiErrorText(status, body)
                return
            }
            var data = body.data || {}
            projectOwner = data.owner || null
            var list = Array.isArray(data) ? data : data.members
            if (!Array.isArray(list)) {
                membersError = "The server returned an unexpected member list."
                return
            }
            projectMembers = list
        })
    }

    // The API expects lowercase role values; the UI keeps uppercase labels.
    function addProjectMember(username, role) {
        username = (username || "").trim()
        membersInfo = ""
        if (username === "") {
            membersError = "Enter the member's username."
            return
        }
        if (!canManageProjectMembers()) {
            membersError = "Only project owners and managers can add members."
            return
        }
        membersBusy = true
        membersError = ""
        membersInfo = ""
        apiRequest("POST", "/projects/" + encodeURIComponent(currentProjectId) + "/members",
                   { username: username, role: role.toLowerCase() }, function(status, body) {
            membersBusy = false
            if (status !== 200 && status !== 201) {
                if (status === 401)
                    backendLoggedIn = false
                membersError = apiErrorText(status, body)
                return
            }
            memberUsernameField.text = ""
            membersInfo = "Member added."
            loadProjectMembers()
        })
    }

    // PATCH /api/projects/:id/members/:userId.
    function updateProjectMemberRole(member, role) {
        var userId = projectMemberUserId(member)
        membersInfo = ""
        if (userId === "" || !canEditProjectMember(member)) {
            membersError = "You don't have permission to change this member's role."
            return
        }
        membersBusy = true
        membersError = ""
        membersInfo = ""
        apiRequest("PATCH", "/projects/" + encodeURIComponent(currentProjectId)
                   + "/members/" + encodeURIComponent(userId),
                   { role: role.toLowerCase() }, function(status, body) {
            membersBusy = false
            if (status !== 200) {
                if (status === 401)
                    backendLoggedIn = false
                membersError = apiErrorText(status, body)
                return
            }
            membersInfo = "Member role updated."
            loadProjectMembers()
        })
    }

    // DELETE /api/projects/:id/members/:userId.
    function removeProjectMember(member) {
        var userId = projectMemberUserId(member)
        membersInfo = ""
        if (userId === "" || !canRemoveProjectMember(member)) {
            membersError = "You don't have permission to remove this member."
            return
        }
        var isSelf = currentUserId !== "" && userId === currentUserId
        membersBusy = true
        membersError = ""
        membersInfo = ""
        apiRequest("DELETE", "/projects/" + encodeURIComponent(currentProjectId)
                   + "/members/" + encodeURIComponent(userId), null, function(status, body) {
            membersBusy = false
            if (status !== 200 && status !== 204) {
                if (status === 401)
                    backendLoggedIn = false
                membersError = apiErrorText(status, body)
                return
            }
            if (isSelf) {
                currentScreen = "dashboard"
                loadProjects()
            } else {
                membersInfo = "Member removed."
                loadProjectMembers()
            }
        })
    }

    // Metadata JSON part for POST /api/projects/:id/commits (API contract, section 7).
    function buildCommitMetadata(message, parentHash, scorePath) {
        return {
            branch: currentBranch,
            parentHash: parentHash !== "" ? parentHash : null,   // null for the first commit
            message: message,
            newBranch: null,
            files: [ { field: "f0", path: scorePath, format: "MUSICXML", role: "primary" } ]
        }
    }

    function newIdempotencyKey() {
        var randomPart = Math.floor(Math.random() * 1000000000).toString()
        return "SC" + Date.now().toString() + "-" + randomPart
    }

    function validBranchName(name) {
        name = (name || "").trim()
        if (name.length < 1 || name.length > 64)
            return false
        if (!/^[A-Za-z0-9._/-]+$/.test(name))
            return false
        if (name.charAt(0) === "/" || name.charAt(0) === ".")
            return false
        if (name.substring(name.length - 5) === ".lock")
            return false
        if (name.indexOf("..") !== -1 || name.indexOf("//") !== -1)
            return false
        if (name.charAt(name.length - 1) === "/" || name.charAt(name.length - 1) === ".")
            return false
        return true
    }

    // ------------------------------------------------------------------
    // FINDING THE OPEN SCORE'S .mscx FILE
    // MuseScore 4 doesn't tell plugins where a score is saved (curScore.path
    // was removed), so the plugin looks in this order:
    //   1. a path it already knows for this score: a pulled .mscx it wrote,
    //      or a path the user pasted on the Commit screen
    //   2. curScore.path, in case a MuseScore version still offers it
    //   3. MuseScore's default Scores folder (next to the Plugins folder):
    //      Scores/<name>/<name>.mscx  ("Uncompressed MuseScore folder")
    //      Scores/<name>.mscx
    // A path counts only if the file exists. Paths can be a .mscx file or the
    // folder that "Uncompressed MuseScore folder" creates.
    // ------------------------------------------------------------------
    // Known .mscx paths by score name: { "<score name>": "<path>" }
    property var knownMscxPaths: ({})
    property string mscxPathError: ""

    // Accepts C:\Users\me\score1, a quoted path from "Copy as path", or a file:/// URL.
    // Returns forward slashes with no trailing slash: C:/Users/me/score1
    function cleanScorePath(raw) {
        return String(raw || "").trim()
                .replace(/^["']+|["']+$/g, "")
                .replace(/^file:\/\/\/([A-Za-z]:)/, "$1")
                .replace(/^file:\/\//, "")
                .replace(/\\/g, "/")
                .replace(/\/+$/, "")
    }

    // A path to an existing .mscx (given a .mscx file or its folder), or "".
    function existingMscx(raw) {
        var clean = cleanScorePath(raw)
        if (clean === "")
            return ""
        if (/\.mscx$/i.test(clean)) {
            scoreFileIO.source = clean
            return scoreFileIO.exists() ? clean : ""
        }
        if (/\.(mscz|musicxml|xml|mxl)$/i.test(clean))
            return ""
        var parts = clean.split("/")
        var base = parts[parts.length - 1]
        if (base !== "") {
            var nested = clean + "/" + base + ".mscx"
            scoreFileIO.source = nested
            if (scoreFileIO.exists())
                return nested
        }
        return ""
    }

    // MuseScore's Scores folder, assuming it sits next to the Plugins folder
    // (the default: Documents/MuseScore4/Plugins and Documents/MuseScore4/Scores).
    function defaultScoresFolder() {
        var folder = pluginFolder()
        var i = folder.toLowerCase().lastIndexOf("/plugins")
        return i < 0 ? "" : folder.substring(0, i) + "/Scores"
    }

    function rememberMscxPath(path) {
        var name = openScoreName()
        if (name === "" || path === "")
            return
        var copy = {}
        for (var k in knownMscxPaths)
            copy[k] = knownMscxPaths[k]
        copy[name] = path
        knownMscxPaths = copy
        try {
            // Also stored in the score, so it's remembered after a restart (once saved).
            scoreControlPlugin.curScore.setMetaTag("scorecontrol-mscxPath", path)
        } catch (e) {
            console.warn("Could not store the .mscx path in the score: " + e)
        }
    }

    function resolveOpenMscxPath() {
        var score = scoreControlPlugin.curScore
        if (!score)
            return ""
        var name = openScoreName()
        var candidates = []
        if (knownMscxPaths[name])
            candidates.push(knownMscxPaths[name])
        candidates.push(readScoreTag("mscxPath"))
        try {
            if (score.path)
                candidates.push(String(score.path))
        } catch (e) {
            // not available in MuseScore 4
        }
        var scores = defaultScoresFolder()
        if (scores !== "" && name !== "") {
            candidates.push(scores + "/" + name)
            candidates.push(scores + "/" + name + ".mscx")
        }
        var artifacts = artifactsFolder()
        if (artifacts !== "" && name !== "") {
            candidates.push(artifacts + "/" + name + ".mscx")
        }
        for (var i = 0; i < candidates.length; ++i) {
            var found = existingMscx(candidates[i])
            if (found !== "")
                return found
        }
        return ""
    }

    // The Commit screen's "Use this file" button.
    function useTypedMscxPath(raw) {
        mscxPathError = ""
        var found = existingMscx(raw)
        if (found === "") {
            mscxPathError = "No .mscx file there. Paste the path of the .mscx file, or of the"
                    + " folder MuseScore made when you saved as an Uncompressed MuseScore folder."
            return
        }
        rememberMscxPath(found)
        openMscxPath = found
        mscxEditing = false
    }

    // Shown on the Commit screen; refreshed when it opens.
    property string openMscxPath: ""
    // true while the Commit screen shows the box for pasting a different path
    property bool mscxEditing: false

    function readOpenMscxText() {
        var mscxPath = resolveOpenMscxPath()
        if (mscxPath === "")
            return ""
        scoreFileIO.source = mscxPath
        if (!scoreFileIO.exists())
            return ""
        var content = scoreFileIO.read()
        if (content && content.indexOf("<museScore") !== -1 && content.indexOf("</museScore>") !== -1)
            return stripPluginMetaTags(content)
        return ""
    }

    // Reads the sibling audiosettings.json from an Uncompressed MuseScore folder
    // (next to the open .mscx) so playback/mixer diffs work on plugin commits.
    function readOpenAudioSettingsText() {
        var mscxPath = resolveOpenMscxPath()
        if (mscxPath === "")
            return ""
        var slash = mscxPath.lastIndexOf("/")
        var audioPath = (slash >= 0 ? mscxPath.substring(0, slash + 1) : "") + "audiosettings.json"
        scoreFileIO.source = audioPath
        if (!scoreFileIO.exists())
            return ""
        var content = scoreFileIO.read()
        if (!content)
            return ""
        var trimmed = String(content).trim()
        if (trimmed === "")
            return ""
        try {
            var parsed = JSON.parse(trimmed)
            if (parsed && typeof parsed === "object" && !Array.isArray(parsed))
                return trimmed
        } catch (e) {
            console.warn("Ignoring unreadable audiosettings.json: " + e)
        }
        return ""
    }

    // The plugin's own meta tags (scorecontrol-branch, -commit, -mscxPath, ...) only
    // matter on this computer. Every branch writes different values, so uploading
    // them makes every merge report a metadata conflict. Leave them out of commits;
    // the plugin writes them again whenever it opens a score.
    function stripPluginMetaTags(mscx) {
        return mscx.replace(/[ \t]*<metaTag\s+name="scorecontrol-[^"]*"\s*(?:\/>|>[^<]*<\/metaTag>)[ \t]*\r?\n?/g, "")
    }

    function exportCurrentScoreForCommit(callback) {
        if (!scoreControlPlugin.curScore) {
            callback(false, "", "There is no score open.")
            return
        }
        if (pendingExportCallback) {
            callback(false, "", "A score export is already in progress.")
            return
        }
        // Flush any unsaved edits to the open .mscx file before reading it.
        if (resolveOpenMscxPath() !== "")
            scoreControlPlugin.cmd("file-save")
        var workDir = artifactsFolder()
        if (!workDir) {
            callback(false, "", "MuseScore could not determine the plugin folder.")
            return
        }
        var path = workDir + "/scorecontrol-temp-" + Date.now() + ".musicxml"
        scoreFileIO.source = path
        pendingExportPath = path
        pendingExportCallback = callback
        exportPollAttempts = 0
        var exported = scoreControlPlugin.writeScore(scoreControlPlugin.curScore, path, "musicxml")
        if (exported === false) {
            finishScoreExport(false, "", "MuseScore could not export this score as MusicXML.")
            return
        }
        if (commitBusy)
            commitStatus = "Waiting for MuseScore to write MusicXML..."
        // MuseScore queues the actual export for the next event-loop turn.
        // Defer file reads so the queued write can run before checking its output.
        exportOutputTimer.start()
    }

    function finishScoreExport(ok, xml, error) {
        exportOutputTimer.stop()
        var callback = pendingExportCallback
        var path = pendingExportPath
        pendingExportCallback = null
        pendingExportPath = ""
        if (ok && path !== "") {
            scoreFileIO.source = path
            if (!scoreFileIO.remove())
                console.warn("Could not remove temporary MusicXML export: " + path)
        }
        if (callback)
            callback(ok, xml, error)
    }

    function pollScoreExportOutput() {
        if (pendingExportPath === "" || !pendingExportCallback)
            return
        scoreFileIO.source = pendingExportPath
        if (scoreFileIO.exists()
                && (exportPollAttempts === 0 || exportPollAttempts % 5 === 0)) {
            var xml = scoreFileIO.read()
            var rootMatch = xml.match(/<score-(partwise|timewise)\b/)
            const closedRoot = /<\/score-(partwise|timewise)\s*>/.test(xml)
            if (rootMatch && closedRoot) {
                finishScoreExport(true, xml, "")
                return
            }
        }
        exportPollAttempts++
        if (exportPollAttempts >= 150) {
            finishScoreExport(false, "", "MuseScore did not finish writing valid MusicXML within 30 seconds.")
            return
        }
        exportOutputTimer.start()
    }

    // The multipart body shared by commits and commit-message suggestions:
    // a JSON "metadata" part, the MusicXML as f0, the .mscx as f1 (if any),
    // and audiosettings.json as f2 (if any).
    function buildScoreMultipart(boundary, metadata, xml, mscx, audioSettings) {
        var body = "--" + boundary + "\r\n"
                 + "Content-Disposition: form-data; name=\"metadata\"\r\n\r\n"
                 + JSON.stringify(metadata) + "\r\n"
                 + "--" + boundary + "\r\n"
                 + "Content-Disposition: form-data; name=\"f0\"; filename=\"sonata.musicxml\"\r\n"
                 + "Content-Type: application/vnd.recordare.musicxml+xml\r\n\r\n"
                 + xml + "\r\n"
        if (mscx && mscx !== "") {
            body += "--" + boundary + "\r\n"
                  + "Content-Disposition: form-data; name=\"f1\"; filename=\"sonata.mscx\"\r\n"
                  + "Content-Type: application/xml\r\n\r\n"
                  + mscx + "\r\n"
        }
        if (audioSettings && audioSettings !== "") {
            body += "--" + boundary + "\r\n"
                  + "Content-Disposition: form-data; name=\"f2\"; filename=\"audiosettings.json\"\r\n"
                  + "Content-Type: application/json\r\n\r\n"
                  + audioSettings + "\r\n"
        }
        return body + "--" + boundary + "--\r\n"
    }

    // The file list for commit or suggestion metadata.
    function scoreFileEntries(mscx, audioSettings) {
        var files = [ { field: "f0", path: "sonata.musicxml", format: "MUSICXML", role: "primary" } ]
        if (mscx && mscx !== "")
            files.push({ field: "f1", path: "sonata.mscx", format: "MSCX", role: "native" })
        if (audioSettings && audioSettings !== "")
            files.push({ field: "f2", path: "audiosettings.json", format: "OTHER", role: "attachment" })
        return files
    }

    // The commit the open score came from, when the plugin knows it;
    // otherwise the branch's latest. "" for a branch with no commits.
    function localParentHash() {
        var sameBranch = scoreBranch === "" || scoreBranch === currentBranch
        return (trackedScoreIsOpen() && scoreProjectId === currentProjectId && sameBranch && scoreCommitHash !== "")
               ? scoreCommitHash : (hasCommit ? commitHash : "")
    }

    function sendCommitRequest(metadata, xml, mscx, audioSettings, idempotencyKey, callback) {
        var boundary = "----ScoreControl" + Date.now() + "-" + Math.floor(Math.random() * 1000000)
        var body = buildScoreMultipart(boundary, metadata, xml, mscx, audioSettings)

        var xhr = new XMLHttpRequest()
        var handled = false
        function finish(status, body) {
            if (handled) return
            handled = true
            callback(status, body)
        }
        xhr.onreadystatechange = function() {
            if (xhr.readyState !== XMLHttpRequest.DONE)
                return
            var response = {}
            try {
                response = JSON.parse(xhr.responseText)
            } catch (e) {
                // empty or non-JSON body
            }
            finish(xhr.status, response)
        }
        xhr.timeout = 120000
        xhr.ontimeout = function() {
            finish(0, { error: { code: "SERVICE_UNAVAILABLE",
                                 message: "The commit upload timed out. The commit was not confirmed; retry safely." } })
        }
        xhr.onerror = function() {
            finish(0, { error: { code: "SERVICE_UNAVAILABLE",
                                 message: "The commit connection failed. The commit was not confirmed; retry safely." } })
        }
        xhr.onabort = function() {
            finish(0, { error: { code: "SERVICE_UNAVAILABLE",
                                 message: "The commit upload was cancelled." } })
        }
        if (xhr.upload) {
            xhr.upload.onprogress = function(event) {
                if (event.total > 0)
                    commitStatus = "Uploading... "
                        + Math.round(event.loaded * 100 / event.total) + "%"
            }
        }
        xhr.open("POST", apiBase + "/projects/"
                 + encodeURIComponent(currentProjectId) + "/commits")
        xhr.setRequestHeader("Content-Type", "multipart/form-data; boundary=" + boundary)
        xhr.setRequestHeader("Idempotency-Key", idempotencyKey)
        xhr.setRequestHeader("X-Client", "scorecontrol-plugin/0.1.0")
        if (accessToken !== "")
            xhr.setRequestHeader("Authorization", "Bearer " + accessToken)
        xhr.send(body)
    }

    // ------------------------------------------------------------------
    // AI COMMIT MESSAGE: POST /api/projects/:id/commit-message-suggestions
    // Same multipart body as a commit, without the message. Returns
    // { suggestion, summary, model, basis }. Errors never block committing.
    // ------------------------------------------------------------------
    function suggestCommitMessage() {
        suggestError = ""
        suggestInfo = ""
        if (!backendLoggedIn || currentProjectId === "") {
            suggestError = "Log in and open a project first."
            return
        }
        if (currentProjectRole === "VIEWER") {
            suggestError = "Only editors and owners can commit."
            return
        }
        if (!scoreControlPlugin.curScore) {
            suggestError = "Open a score first."
            return
        }
        if (suggestBusy || commitBusy)
            return
        suggestBusy = true
        // Like the commit export, start it on a timer rather than straight from the click.
        suggestExportTimer.start()
    }

    function exportForSuggestion() {
        exportCurrentScoreForCommit(function(ok, xml, exportError) {
            if (!ok) {
                suggestBusy = false
                suggestError = exportError
                return
            }
            var mscx = readOpenMscxText()
            var audioSettings = readOpenAudioSettingsText()
            var parent = localParentHash()
            var metadata = {
                branch: currentBranch,
                parentHash: parent !== "" ? parent : null,
                files: scoreFileEntries(mscx, audioSettings)
            }
            sendSuggestionRequest(metadata, xml, mscx, audioSettings, function(status, body) {
                suggestBusy = false
                if (status === 200) {
                    var data = body.data || {}
                    var suggestion = String(data.suggestion || "").trim()
                    if (suggestion === "") {
                        suggestError = "No suggestion came back. Write the message yourself."
                        return
                    }
                    // The model may return a multi-line suggestion; the first line is the summary.
                    newCommitMessage.text = commitTitle(suggestion)
                    var extra = commitBody(suggestion)
                    var summary = String(data.summary || "").trim()
                    newCommitDescription.text = summary !== "" ? summary : extra
                    pendingAiSummary = summary
                    aiSummaryScoreXml = summary !== "" ? normalizeScoreXml(xml) : ""
                    var model = String(data.model || "")
                    suggestInfo = (model.indexOf("anthropic/") === 0
                                   ? "Suggested by Claude" : "Suggested from the changes")
                                + ". Edit it if anything's off."
                    return
                }
                var e = body.error || {}
                if (status === 429 || e.code === "RATE_LIMITED")
                    suggestError = "Too many suggestions right now. Try again in a minute, or write the message yourself."
                else if (status === 0)
                    suggestError = e.message || "Couldn't get a suggestion. Write the message yourself."
                else
                    suggestError = "Couldn't get a suggestion: " + apiErrorText(status, body)
            })
        })
    }

    function sendSuggestionRequest(metadata, xml, mscx, audioSettings, callback) {
        var boundary = "----ScoreControl" + Date.now() + "-" + Math.floor(Math.random() * 1000000)
        var body = buildScoreMultipart(boundary, metadata, xml, mscx, audioSettings)
        var xhr = new XMLHttpRequest()
        var handled = false
        function finish(status, response) {
            if (handled) return
            handled = true
            callback(status, response)
        }
        xhr.onreadystatechange = function() {
            if (xhr.readyState !== XMLHttpRequest.DONE)
                return
            var response = {}
            try {
                response = JSON.parse(xhr.responseText)
            } catch (e) {
                // empty or non-JSON body
            }
            finish(xhr.status, response)
        }
        // The server gives up on the model after about 10 seconds; allow for the upload too.
        xhr.timeout = 30000
        xhr.ontimeout = function() {
            finish(0, { error: { code: "SERVICE_UNAVAILABLE",
                                 message: "The suggestion took too long. Write the message yourself, or try again." } })
        }
        xhr.onerror = function() {
            finish(0, { error: { code: "SERVICE_UNAVAILABLE",
                                 message: "Couldn't reach the server for a suggestion." } })
        }
        xhr.open("POST", apiBase + "/projects/"
                 + encodeURIComponent(currentProjectId) + "/commit-message-suggestions")
        xhr.setRequestHeader("Content-Type", "multipart/form-data; boundary=" + boundary)
        xhr.setRequestHeader("X-Client", "scorecontrol-plugin/0.1.0")
        if (accessToken !== "")
            xhr.setRequestHeader("Authorization", "Bearer " + accessToken)
        xhr.send(body)
    }

    // The AI summary, but only if the score hasn't changed since it was written.
    function aiSummaryFor(xml) {
        if (pendingAiSummary === "" || aiSummaryScoreXml === "")
            return ""
        return normalizeScoreXml(xml) === aiSummaryScoreXml ? pendingAiSummary : ""
    }

    function clearSuggestion() {
        suggestError = ""
        suggestInfo = ""
        pendingAiSummary = ""
        aiSummaryScoreXml = ""
    }

    function commitWithMetadata(metadata, xml, mscx, audioSettings, idempotencyKey) {
        pendingCommitMetadata = metadata
        pendingCommitXml = xml
        pendingCommitMscx = mscx || ""
        pendingCommitAudioSettings = audioSettings || ""
        pendingCommitKey = idempotencyKey
        sendCommitRequest(metadata, xml, pendingCommitMscx, pendingCommitAudioSettings, idempotencyKey, function(status, body) {
            commitBusy = false
            if (status === 201) {
                var data = body.data || {}
                var c = data.commit || {}
                var b = data.branch || {}
                commitStatus = "Saved new version"
                commitError = ""
                newCommitMessage.text = ""
                newCommitDescription.text = ""
                forkBranchName = ""
                clearSuggestion()
                syncedScoreXml = normalizeScoreXml(xml)
                if (b.name)
                    currentBranch = b.name
                rememberOpenScore(c.hash || "")
                firstCommitMessage = ""
                // Committing the restored stash makes it stale, so delete it.
                // Other work committed on the branch leaves the stash alone.
                if (restoredStashBranch !== "" && restoredStashBranch === metadata.branch)
                    deleteStash(restoredStashBranch)
                restoredStashBranch = ""
                if (b.name)
                    currentBranch = b.name
                clearCommit()
                loadCurrentCommit()
                // Leave the Commit screen so it's clear the commit went through.
                homeNotice = "✓  Saved new version on " + displayBranch(currentBranch) + "."
                commitStatus = ""
                currentScreen = "home"
                return
            }
            var e = body.error || {}
            if (e.code === "STALE_PARENT") {
                var d = e.details || {}
                commitStatus = ""
                commitError = "Someone saved a newer version to this draft while you were working."
                        + " Enter a new draft name below to save your edits separately."
                forkBranchName = forkBranchName !== "" ? forkBranchName : "draft-" + Date.now()
            } else if (e.code === "NO_CHANGES") {
                commitStatus = ""
                commitError = "No changes detected compared to the previous saved version."
            } else if (e.code === "BRANCH_EXISTS") {
                commitStatus = ""
                commitError = "A draft with that name already exists. Choose another name."
            } else if (e.code === "BRANCH_ARCHIVED") {
                commitStatus = ""
                commitError = "This draft is archived. Switch to an active draft first."
            } else if (status === 401) {
                backendLoggedIn = false
                commitError = apiErrorText(status, body)
            } else {
                commitStatus = ""
                commitError = apiErrorText(status, body)
            }
        })
    }

    function commitChanges(message) {
        if (!backendLoggedIn || currentProjectId === "") {
            commitError = "Log in and open a project before committing."
            return
        }
        if (currentProjectRole === "VIEWER") {
            commitError = "Your role is Viewer (read-only); only collaborators and owners can save versions."
            return
        }
        message = (message || "").trim()
        if (message === "") {
            commitError = "Enter a short version note."
            return
        }
        commitBusy = true
        commitError = ""
        pendingCommitMessage = message
        commitStatus = "Preparing score..."
        commitExportTimer.start()
    }

    function exportPendingCommit() {
        var message = pendingCommitMessage
        exportCurrentScoreForCommit(function(ok, xml, exportError) {
            if (!ok) {
                commitBusy = false
                commitStatus = ""
                commitError = exportError
                return
            }
            commitStatus = "Checking branch status..."
            // Parent = the commit the open score came from, when the plugin knows it;
            // otherwise the branch's latest (the old behavior).
            var localHash = localParentHash()
            var syncPath = "/projects/" + encodeURIComponent(currentProjectId) + "/sync"
                         + "?branch=" + encodeURIComponent(currentBranch)
                         + (localHash !== "" ? "&commit=" + encodeURIComponent(localHash) : "")
            apiRequest("GET", syncPath, null, function(status, body) {
                if (status !== 200) {
                    commitBusy = false
                    commitStatus = ""
                    commitError = apiErrorText(status, body)
                    return
                }
                var data = body.data || {}
                var branch = data.branch || {}
                var relation = data.relation || "none"
                var parentHash = null
                var newBranch = null

                if (relation === "same")
                    parentHash = branch.headHash || localHash
                else if (relation === "empty")
                    parentHash = null
                else if (relation === "behind" || relation === "unrelated"
                         ) {
                    if (!validBranchName(forkBranchName)) {
                        commitBusy = false
                        commitStatus = ""
                        commitError = "A newer version exists on this draft. Enter a new draft name"
                                + " below (letters, numbers, hyphens, or underscores) to save your edits separately."
                        return
                    }
                    parentHash = localHash !== "" ? localHash : branch.headHash
                    newBranch = { name: forkBranchName.trim() }
                } else if (relation === "none") {
                    parentHash = branch.headHash || null
                }

                var mscxText = readOpenMscxText()
                var audioSettingsText = readOpenAudioSettingsText()
                var metadata = {
                    branch: currentBranch,
                    parentHash: parentHash,
                    message: message,
                    newBranch: newBranch,
                    files: scoreFileEntries(mscxText, audioSettingsText)
                }
                // Keep the AI's longer summary with the commit (if it still matches the score).
                var aiSummary = aiSummaryFor(xml)
                if (aiSummary !== "")
                    metadata.aiSummary = aiSummary
                commitStatus = mscxText !== "" ? "Saving score & MuseScore project..." : "Saving score..."
                commitWithMetadata(metadata, xml, mscxText, audioSettingsText, newIdempotencyKey())
            })
        })
    }

    function retryCommitOnNewBranch() {
        if (!pendingCommitMetadata || pendingCommitXml === "") {
            commitError = "No failed commit is ready to retry."
            return
        }
        if (!validBranchName(forkBranchName)) {
            commitError = "Enter a valid branch name."
            return
        }
        var metadata = {
            branch: pendingCommitMetadata.branch,
            parentHash: pendingCommitMetadata.parentHash,
            message: pendingCommitMetadata.message,
            newBranch: { name: forkBranchName.trim() },
            files: pendingCommitMetadata.files
        }
        if (pendingCommitMetadata.aiSummary)
            metadata.aiSummary = pendingCommitMetadata.aiSummary
        commitBusy = true
        commitError = ""
        commitStatus = "Uploading fork..."
        commitWithMetadata(metadata, pendingCommitXml, pendingCommitMscx, pendingCommitAudioSettings, newIdempotencyKey())
    }

    function loadOpenPullRequests(callback) {
        if (!backendLoggedIn || currentProjectId === "")
            return
        pullRequestsLoading = true
        mergeStatus = ""
        apiRequest("GET", "/projects/" + encodeURIComponent(currentProjectId)
                   + "/pulls?status=open", null, function(status, body) {
            pullRequestsLoading = false
            if (status !== 200) {
                mergeStatus = apiErrorText(status, body)
                openPullRequests = []
                if (callback) callback(false)
                return
            }
            var data = body.data || {}
            openPullRequests = data.pullRequests || data
            if (callback) callback(true)
        })
    }

    function canEditPulls() {
        return currentProjectRole === "OWNER" || currentProjectRole === "ADMIN"
            || currentProjectRole === "EDITOR"
    }

    function pullsPath(number) {
        return "/projects/" + encodeURIComponent(currentProjectId) + "/pulls"
             + (number ? "/" + encodeURIComponent(number) : "")
    }

    function branchNameList() {
        var names = []
        for (var i = 0; i < projectBranches.length; ++i)
            if (!projectBranches[i].archived)
                names.push(projectBranches[i].name)
        return names
    }

    // GET /api/projects/:id/pulls?status=open|merged|closed|all
    function loadPullRequests() {
        if (!backendLoggedIn || currentProjectId === "")
            return
        pullsLoading = true
        pullsError = ""
        apiRequest("GET", pullsPath() + "?status=" + encodeURIComponent(pullsFilter), null,
            function(status, body) {
                pullsLoading = false
                if (status !== 200) {
                    pullsList = []
                    pullsError = apiErrorText(status, body)
                    return
                }
                pullsList = (body.data && body.data.pullRequests) || []
            })
    }

    function openPullDetail(number) {
        currentPullNumber = number
        currentPull = null
        pullChanges = null
        pullDetailError = ""
        pullChangesError = ""
        mergeStatus = ""
        mergeConflicts = []
        conflictChoices = ({})
        mergeSentChoices = false
        currentScreen = "pullDetail"
        loadPullDetail(number)
        loadPullChanges(number)
    }

    // GET /api/projects/:id/pulls/:number
    function loadPullDetail(number) {
        if (!number)
            return
        pullDetailLoading = true
        pullDetailError = ""
        apiRequest("GET", pullsPath(number), null, function(status, body) {
            pullDetailLoading = false
            if (status !== 200) {
                pullDetailError = apiErrorText(status, body)
                return
            }
            currentPull = (body.data && body.data.pullRequest) || null
            mergeConflicts = (currentPull && currentPull.conflicts) || []
            startConflictNotePolling(number)
        })
    }

    // GET /api/projects/:id/pulls/:number/changes: the diff of the source branch.
    function loadPullChanges(number) {
        if (!number)
            return
        pullChangesLoading = true
        pullChangesError = ""
        apiRequest("GET", pullsPath(number) + "/changes", null, function(status, body) {
            pullChangesLoading = false
            if (status !== 200) {
                pullChanges = null
                var e = body.error || {}
                pullChangesError = e.code === "RATE_LIMITED"
                    ? "Too many diff requests. Wait a moment and press Refresh."
                    : apiErrorText(status, body)
                return
            }
            pullChanges = body.data || null
        })
    }

    // POST /api/projects/:id/pulls. Opens the new pull request's screen on success.
    function createPullRequest(title, description, source, target) {
        title = (title || "").trim()
        description = (description || "").trim()
        source = (source || "").trim()
        target = (target || "").trim()
        createPullError = ""
        if (title === "" || source === "" || target === "") {
            createPullError = "Enter a title and pick both branches."
            return
        }
        if (source === target) {
            createPullError = "Pick two different branches."
            return
        }
        createPullBusy = true
        apiRequest("POST", pullsPath(),
            { title: title, description: description !== "" ? description : null,
              source: source, target: target },
            function(status, body) {
                createPullBusy = false
                if (status === 201) {
                    var pr = (body.data && body.data.pullRequest) || {}
                    createPullFormOpen = false
                    loadOpenPullRequests()
                    if (pr.number)
                        openPullDetail(pr.number)
                    else
                        loadPullRequests()
                    return
                }
                var e = body.error || {}
                if (e.code === "PR_EXISTS" && e.details && e.details.number)
                    createPullError = "Pull request #" + e.details.number
                            + " already proposes " + source + " into " + target + "."
                else
                    createPullError = apiErrorText(status, body)
            })
    }

    // PATCH /api/projects/:id/pulls/:number with { status: "closed" | "open" }
    function setPullStatus(number, newStatus) {
        pullUpdateBusy = true
        mergeStatus = ""
        apiRequest("PATCH", pullsPath(number), { status: newStatus }, function(status, body) {
            pullUpdateBusy = false
            if (status !== 200) {
                mergeStatus = apiErrorText(status, body)
                return
            }
            currentPull = (body.data && body.data.pullRequest) || currentPull
            mergeConflicts = (currentPull && currentPull.conflicts) || []
            loadOpenPullRequests()
        })
    }

    // Claude's conflict notes arrive a few seconds after a merge attempt.
    // Poll for about a minute, then stop (notes stay empty without an API key).
    function startConflictNotePolling(number) {
        mergePollNumber = number
        mergePollAttempts = 0
        if (conflictNotesPending())
            mergeConflictTimer.restart()
    }

    function conflictNotesPending() {
        for (var i = 0; i < mergeConflicts.length; ++i)
            if (!mergeConflicts[i].note)
                return true
        return false
    }

    function pollMergePullRequest(number) {
        if (!number || currentScreen !== "pullDetail" || number !== currentPullNumber)
            return
        apiRequest("GET", pullsPath(number), null, function(status, body) {
            if (status !== 200)
                return
            var pr = (body.data && body.data.pullRequest) || null
            if (!pr)
                return
            currentPull = pr
            mergeConflicts = pr.conflicts || []
            mergePollAttempts++
            if (conflictNotesPending() && mergePollAttempts < 24)
                mergeConflictTimer.restart()
        })
    }

    // ------------------------------------------------------------------
    // CONFLICT CHOICES: pick a branch's version for each conflict, then
    // merge with { resolutions: { "<conflict key>": "ours" | "theirs" } }.
    // ------------------------------------------------------------------
    function setConflictChoice(key, side) {
        var copy = {}
        for (var k in conflictChoices)
            copy[k] = conflictChoices[k]
        copy[key] = side
        conflictChoices = copy   // reassign so the buttons update
    }

    function setAllConflictChoices(side) {
        var copy = {}
        for (var i = 0; i < mergeConflicts.length; ++i)
            if (mergeConflicts[i].key)
                copy[mergeConflicts[i].key] = side
        conflictChoices = copy
    }

    function chosenConflictCount() {
        var n = 0
        for (var i = 0; i < mergeConflicts.length; ++i) {
            var c = conflictChoices[mergeConflicts[i].key]
            if (c === "ours" || c === "theirs")
                n++
        }
        return n
    }

    // Only the choices for conflicts that are on screen now.
    function currentResolutions() {
        var out = {}
        for (var i = 0; i < mergeConflicts.length; ++i) {
            var key = mergeConflicts[i].key
            if (key && conflictChoices[key])
                out[key] = conflictChoices[key]
        }
        return out
    }

    function mergeWithChoices() {
        mergePullRequest(currentPullNumber, currentResolutions())
    }

    // POST /api/projects/:id/pulls/:number/merge
    // Body: {} for a plain merge, or { resolutions } after choosing versions.
    // The route reads a JSON body, so always send an object (never an empty body).
    function mergePullRequest(number, resolutions) {
        if (!number) {
            mergeStatus = "No merge proposal selected."
            return
        }
        var sentChoices = !!resolutions && Object.keys(resolutions).length > 0
        mergeBusy = true
        mergeSentChoices = sentChoices
        mergeStatus = sentChoices ? "Combining with your choices..."
                                  : "Combining proposal #" + number + "..."
        mergeConflicts = []
        apiRequest("POST", pullsPath(number) + "/merge",
                   sentChoices ? { resolutions: resolutions } : {},
                   function(status, body) {
            mergeBusy = false
            var e = body.error || {}
            var code = e.code || ""
            if (status === 200) {
                var data = body.data || {}
                if (data.pullRequest)
                    currentPull = data.pullRequest
                mergeStatus = data.fastForward
                        ? "Updated cleanly with the latest changes."
                        : "Drafts combined into a new saved version."
                mergeConflicts = []
                conflictChoices = ({})
                mergeSentChoices = false
                loadOpenPullRequests()
                loadCurrentCommit()
                return
            }
            if (status === 422 && code === "NO_CHANGES") {
                mergeStatus = "This draft has no new changes to combine."
            } else if (status === 409 && code === "MERGE_CONFLICTS") {
                mergeConflicts = (e.details && e.details.conflicts) ? e.details.conflicts : []
                var count = mergeConflicts.length + " overlapping edit"
                        + (mergeConflicts.length === 1 ? "" : "s")
                if (sentChoices)
                    // Choices only apply when every version has a MuseScore file (.mscx).
                    mergeStatus = "Your choices couldn't be applied automatically to " + count + "."
                        + " This usually means one of the versions wasn't saved as an"
                        + " Uncompressed MuseScore folder (.mscx)."
                        + " Open the draft in MuseScore, apply the edits you want, save a new version, and try again."
                else
                    mergeStatus = count + ". Choose which draft to keep for each overlap below,"
                        + " then press \"Combine with these choices\"."
                startConflictNotePolling(number)
            } else if (status === 409 && code === "NEEDS_MANUAL_MERGE") {
                mergeStatus = "These drafts can't be combined automatically. "
                        + "Open the score in MuseScore, apply the edits you want, save a new version, and try again."
            } else if (status === 409 && code === "STALE_PARENT") {
                mergeStatus = "A newer version was saved while combining. Try combining again."
            } else if (status === 503) {
                mergeStatus = "The combining service is temporarily unavailable. Try again shortly."
            } else {
                mergeStatus = apiErrorText(status, body)
            }
            if (currentScreen === "pullDetail" && code !== "MERGE_CONFLICTS")
                loadPullDetail(number)
        })
    }

    // The project's page on the website, where pull requests show the diff as sheet music.
    // The website has no link to one pull request yet, so this opens the project.
    function projectWebUrl() {
        return serverOrigin + "/projects/" + encodeURIComponent(currentProjectId)
    }

    function pullStateColor(state) {
        return state === "open" ? themeAdd : (state === "merged" ? "#8250df" : themeDel)
    }

    function describeScoreChange(c) {
        var where = []
        if (c.measure) where.push("Bar " + c.measure)
        if (c.partName) where.push(c.partName)
        else if (c.staff) where.push("Staff " + c.staff)
        if (c.beat) where.push("beat " + c.beat)
        var change = c.before && c.after ? c.before + "  →  " + c.after
                   : (c.after ? "added " + c.after : (c.before ? "removed " + c.before : ""))
        return (where.length ? where.join(", ") + ": " : "") + c.kind
             + (change !== "" ? "\n" + change : "")
    }

    function describeFileChanges(files) {
        if (!files)
            return ""
        var lines = []
        for (var i = 0; i < files.added.length; ++i) lines.push("+ " + files.added[i])
        for (var j = 0; j < files.removed.length; ++j) lines.push("− " + files.removed[j])
        for (var k = 0; k < files.changed.length; ++k) lines.push("~ " + files.changed[k])
        return lines.length ? lines.join("\n") : "No file changes."
    }

    // Message for the next commit: the one typed on Create Project if this
    // branch has no commits yet, otherwise whatever the user types.
    function nextCommitMessage(typed) {
        typed = (typed || "").trim()
        if (typed !== "")
            return typed
        return hasCommit ? "" : firstCommitMessage
    }

    // A commit message is a one-line summary, then an optional description
    // after a blank line (the same convention as git). The API stores it as
    // one "message" string.
    function joinCommitMessage(summary, description) {
        summary = (summary || "").trim()
        description = (description || "").trim()
        return description !== "" ? summary + "\n\n" + description : summary
    }

    function commitTitle(message) {
        message = message || ""
        var i = message.indexOf("\n")
        return (i < 0 ? message : message.substring(0, i)).trim()
    }

    function commitBody(message) {
        message = message || ""
        var i = message.indexOf("\n")
        return i < 0 ? "" : message.substring(i + 1).trim()
    }

    function submitCommit() {
        if (newCommitMessage.text.trim() === "") {
            commitError = "Enter a summary."
            return
        }
        commitChanges(joinCommitMessage(newCommitMessage.text, newCommitDescription.text))
    }

    function clearCommit() {
        hasCommit = false
        commitError = ""
        commitHash = ""
        commitShortHash = ""
        commitMessage = ""
        commitDate = ""
        commitAuthor = ""
    }

    // "2026-11-03T18:22:10.000Z" -> "Nov 3, 2026, 10:22 AM" (in the user's time zone)
    function formatDate(iso) {
        if (!iso) return ""
        var d = new Date(iso)
        if (isNaN(d.getTime())) return iso
        return Qt.formatDateTime(d, "MMM d, yyyy, h:mm AP")
    }

    // Loads the newest commit on the current branch:
    // GET /api/projects/:id/branches/:name/commits?limit=1 (API contract, section 8)
    function loadCurrentCommit() {
        if (currentProjectId === "" || !backendLoggedIn)
            return
        var requestGeneration = ++currentCommitLoadGeneration
        commitLoading = true
        commitError = ""
        var path = "/projects/" + currentProjectId + "/branches/"
                 + encodeURIComponent(currentBranch) + "/commits?limit=1"
        apiRequest("GET", path, null, function(status, body) {
            if (requestGeneration !== currentCommitLoadGeneration)
                return
            commitLoading = false
            if (status !== 200) {
                clearCommit()
                if (status === 401)
                    backendLoggedIn = false
                if (status === 404 && !(body.error && body.error.code))
                    commitError = "The server doesn't have commit history yet."
                else
                    commitError = apiErrorText(status, body)
                return
            }
            var data = body.data || {}
            var list = data.commits || data
            if (!list || !list.length) {
                // New project: main exists but has no commits yet.
                clearCommit()
                return
            }
            var c = list[0]
            hasCommit = true
            commitHash = c.hash || ""
            commitShortHash = c.shortHash || (c.hash ? c.hash.substring(0, 7) : "")
            commitMessage = c.message || ""
            commitDate = formatDate(c.createdAt)
            commitAuthor = (c.author && c.author.username) ? c.author.username : ""
        })
    }

    function loadProjectBranches() {
        if (currentProjectId === "" || !backendLoggedIn)
            return
        branchesLoading = true
        branchesError = ""
        apiRequest("GET", "/projects/" + encodeURIComponent(currentProjectId)
                   + "/branches" + (showArchivedBranches ? "?includeArchived=1" : ""),
                   null, function(status, body) {
            branchesLoading = false
            if (status !== 200) {
                projectBranches = []
                branchesError = apiErrorText(status, body)
                return
            }
            var data = body.data || {}
            projectBranches = data.branches || []
        })
    }

    function canCreateBranch() {
        return currentProjectRole === "OWNER" || currentProjectRole === "ADMIN"
            || currentProjectRole === "EDITOR"
    }

    // Choices for "Start from": the open score's commit first (if any), then
    // every branch head. Each entry is { label, hash, isCurrent }.
    function branchStartOptions() {
        var options = []
        if (hasCommit && commitHash !== "")
            options.push({ label: "This score (" + currentBranch + " @ "
                                  + commitHash.substring(0, 7) + ")",
                           hash: commitHash, isCurrent: true })
        for (var i = 0; i < projectBranches.length; ++i) {
            var b = projectBranches[i]
            if (b.headHash && !b.archived)
                options.push({ label: "Latest on " + b.name + " ("
                                      + b.headHash.substring(0, 7) + ")",
                               hash: b.headHash, isCurrent: false })
        }
        return options
    }

    // POST /api/projects/:id/branches (API contract, section 5). Min role: editor.
    // Starting from the open score's commit switches to the new branch right
    // away: the score's contents are already that commit, so nothing is pulled.
    function createBranch(name, startOption) {
        name = (name || "").trim()
        createBranchError = ""
        createBranchInfo = ""
        if (!canCreateBranch()) {
            createBranchError = "Only collaborators, managers, and owners can create drafts."
            return
        }
        if (!validBranchName(name)) {
            createBranchError = "Draft names can be 1–64 characters using letters, numbers, hyphens, underscores, dots, or slashes (no spaces)."
            return
        }
        if (!startOption || !startOption.hash) {
            createBranchError = "Save a version of your score first before creating a separate draft."
            return
        }
        createBranchBusy = true
        apiRequest("POST", "/projects/" + encodeURIComponent(currentProjectId) + "/branches",
            { name: name, fromHash: startOption.hash },
            function(status, body) {
                createBranchBusy = false
                if (status === 201) {
                    var data = body.data || {}
                    var created = data.branch || { name: name }
                    if (startOption.isCurrent) {
                        currentBranch = created.name
                        createBranchInfo = "Created draft \"" + displayBranch(created.name)
                                + "\" and switched to it. Your next saved version goes here."
                    } else {
                        createBranchInfo = "Created draft \"" + displayBranch(created.name)
                                + "\". Click it below to open it."
                    }
                    createBranchFormOpen = false
                    loadProjectBranches()
                    return
                }
                var e = body.error || {}
                if (e.code === "BRANCH_EXISTS")
                    createBranchError = "A draft named \"" + name + "\" already exists."
                else if (e.code === "AMBIGUOUS_HASH")
                    createBranchError = "Could not identify that starting version. Refresh and try again."
                else if (status === 404)
                    createBranchError = "That version or project no longer exists. Refresh and try again."
                else
                    createBranchError = apiErrorText(status, body)
            })
    }

    // Archiving is how a branch is removed: the backend has no DELETE route.
    // Archived branches are hidden from lists and can't be committed to, but
    // their history is kept and they can be restored. Min role: admin.
    function canArchiveBranches() {
        return currentProjectRole === "OWNER" || currentProjectRole === "ADMIN"
    }

    // PATCH /api/projects/:id/branches/:name with { archived: true | false }
    function setBranchArchived(name, archived) {
        confirmArchiveBranch = ""
        createBranchError = ""
        createBranchInfo = ""
        branchActionBusy = name
        apiRequest("PATCH", "/projects/" + encodeURIComponent(currentProjectId)
                   + "/branches/" + encodeURIComponent(name), { archived: archived },
            function(status, body) {
                branchActionBusy = ""
                if (status === 200) {
                    createBranchInfo = archived
                        ? "Archived \"" + displayBranch(name) + "\". Turn on \"Show archived drafts\" to restore it."
                        : "Restored \"" + displayBranch(name) + "\"."
                    if (archived && currentBranch === name) {
                        currentBranch = currentProjectDefaultBranch
                        createBranchInfo += " Open " + displayBranch(currentProjectDefaultBranch)
                                + " before saving your next version."
                    }
                    loadProjectBranches()
                    loadOpenPullRequests()
                    return
                }
                var e = body.error || {}
                if (e.code === "VALIDATION_FAILED")
                    createBranchError = "The Main Score draft can't be archived."
                else if (status === 403)
                    createBranchError = "Only managers and the owner can archive drafts."
                else
                    createBranchError = apiErrorText(status, body)
            })
    }

    function loadBranchHistory(branchName, cursor) {
        branchName = branchName || currentBranch
        cursor = cursor || ""
        if (currentProjectId === "")
            return
        historyLoading = true
        historyError = ""
        var path = "/projects/" + encodeURIComponent(currentProjectId)
                 + "/branches/" + encodeURIComponent(branchName) + "/commits?limit=30"
        if (cursor !== "")
            path += "&cursor=" + encodeURIComponent(cursor)
        apiRequest("GET", path, null, function(status, body) {
            historyLoading = false
            if (status !== 200) {
                historyCommits = []
                historyCursor = ""
                historyError = apiErrorText(status, body)
                return
            }
            var data = body.data || {}
            var commits = data.commits || []
            if (cursor === "")
                historyCommits = commits
            else
                historyCommits = historyCommits.concat(commits)
            historyCursor = data.nextCursor || ""
        })
    }

    // ------------------------------------------------------------------
    // LOCAL STASH: unfinished work saved on this computer, one per branch.
    // Files live in the plugin folder:
    //   scorecontrol-stash-<project id>-<branch>.musicxml   the score
    //   scorecontrol-stash-<project id>-<branch>.json       which commit it was based on
    // MusicXML, not .mscz: MuseScore 4 plugins can only export (writeScore),
    // and .mscz isn't an export format. Commits are MusicXML too.
    // Nothing is uploaded. A stash is deleted once you commit the restored work.
    // ------------------------------------------------------------------
    function pluginFolder() {
        return Qt.resolvedUrl(".").toString()
                .replace(/^file:\/\/\/+/, "").replace(/\/+$/, "")
    }

    // One-time best-effort migration of legacy ScoreControl artifacts from the
    // plugin root into scorecontrol-data/ without overwriting newer files or
    // touching ScoreControlPlugin.qml / other plugins.
    function migrateLegacyArtifacts(base, sub) {
        if (artifactsMigrated || base === "" || sub === "" || base === sub)
            return
        artifactsMigrated = true
        try {
            if (Qt.platform.os === "windows") {
                var winBase = base.replace(/\//g, "\\").replace(/"/g, "")
                var winSub = sub.replace(/\//g, "\\").replace(/"/g, "")
                var patterns = [
                    winBase + "\\scorecontrol-stash-*",
                    winBase + "\\scorecontrol-temp-*.musicxml",
                    winBase + "\\scorecontrol-pull-*",
                    winBase + "\\audiosettings.json",
                    winBase + "\\*.mscx",
                    winBase + "\\*.musicxml"
                ]
                var cmd = 'cmd /c "for %f in ('
                        + patterns.map(function(p) { return '"' + p + '"' }).join(" ")
                        + ') do @if exist "%~f" if not exist "' + winSub + '\\%~nxf" move /Y "%~f" "' + winSub + '\\" >nul 2>&1"'
                dirProcess.start(cmd)
            } else {
                var unixBase = base.charAt(0) === "/" ? base : ("/" + base)
                var unixSub = sub.charAt(0) === "/" ? sub : ("/" + sub)
                var escBase = unixBase.replace(/'/g, "'\\''")
                var escSub = unixSub.replace(/'/g, "'\\''")
                var sh = "for f in "
                       + "'" + escBase + "'/scorecontrol-stash-* "
                       + "'" + escBase + "'/scorecontrol-temp-*.musicxml "
                       + "'" + escBase + "'/scorecontrol-pull-* "
                       + "'" + escBase + "'/audiosettings.json "
                       + "'" + escBase + "'/*.mscx "
                       + "'" + escBase + "'/*.musicxml; "
                       + "do [ -f \"$f\" ] && mv -n \"$f\" '" + escSub + "/' 2>/dev/null || true; done"
                dirProcess.start('/bin/sh -c "' + sh.replace(/"/g, '\\"') + '"')
            }
            dirProcess.waitForFinished(3000)
        } catch (e) {
            console.warn("Could not migrate legacy artifacts: " + e)
        }
    }

    // Subfolder inside the plugin folder for all local plugin artifacts
    // (pulled scores, audiosettings.json, stashes, temporary MusicXML exports).
    // Falls back to pluginFolder() if the subfolder cannot be created.
    function artifactsFolder() {
        var base = pluginFolder()
        if (base === "")
            return ""
        var sub = base + "/scorecontrol-data"
        if (artifactsDirReady) {
            migrateLegacyArtifacts(base, sub)
            return sub
        }
        dirCheckFileIO.source = sub
        if (dirCheckFileIO.exists()) {
            artifactsDirReady = true
            migrateLegacyArtifacts(base, sub)
            return sub
        }
        try {
            if (Qt.platform.os === "windows") {
                var winPath = sub.replace(/\//g, "\\").replace(/"/g, "")
                dirProcess.start('cmd /c mkdir "' + winPath + '"')
            } else {
                var unixPath = sub.charAt(0) === "/" ? sub : ("/" + sub)
                var escaped = unixPath.replace(/'/g, "'\\''")
                dirProcess.start("/bin/sh -c \"mkdir -p '" + escaped + "'\"")
            }
            dirProcess.waitForFinished(2000)
        } catch (e) {
            console.warn("Could not create scorecontrol-data folder: " + e)
        }
        dirCheckFileIO.source = sub
        if (dirCheckFileIO.exists()) {
            artifactsDirReady = true
            migrateLegacyArtifacts(base, sub)
            return sub
        }
        return base
    }

    // Branch names may contain "/", which can't go in a file name.
    function stashBase(branch) {
        var branchPart = encodeURIComponent(branch || "").replace(/%/g, "~")
        return artifactsFolder() + "/scorecontrol-stash-"
             + currentProjectId.substring(0, 8) + "-" + branchPart
    }

    // The saved info for a branch's stash, or null when there is none.
    function readStashInfo(branch) {
        if (currentProjectId === "" || !branch)
            return null
        var base = stashBase(branch)
        stashFileIO.source = base + ".musicxml"
        if (!stashFileIO.exists())
            return null
        stashFileIO.source = base + ".json"
        if (!stashFileIO.exists())
            return null
        var info = null
        try {
            info = JSON.parse(stashFileIO.read())
        } catch (e) {
            return null
        }
        if (!info || info.projectId !== currentProjectId)
            return null
        return info
    }

    function hasStash(branch) {
        return readStashInfo(branch) !== null
    }

    function deleteStash(branch) {
        if (currentProjectId === "" || !branch)
            return
        var base = stashBase(branch)
        var paths = [base + ".musicxml", base + ".json"]
        for (var i = 0; i < paths.length; ++i) {
            stashFileIO.source = paths[i]
            if (stashFileIO.exists() && !stashFileIO.remove())
                console.warn("Could not remove stash file: " + paths[i])
        }
    }

    // Every branch switch goes through here. openLatest() pulls the target
    // branch's latest commit; it runs unless the user restores a stash.
    // alwaysCheck: also check when staying on the same branch (pulling its latest).
    // allowSave false: the open score belongs to another project, so it can't be
    // stashed under this one; the prompt only offers to open without saving.
    function requestBranchSwitch(targetBranch, openLatest, alwaysCheck, allowSave) {
        stashError = ""
        stashTargetBranch = targetBranch
        stashFromBranch = currentBranch
        stashContinue = openLatest
        stashTargetInfo = null
        stashPromptAllowSave = allowSave !== false
        if (!stashPromptAllowSave && scoreControlPlugin.curScore) {
            stashPrompt = "leave"
            return
        }
        if ((targetBranch !== currentBranch || alwaysCheck) && scoreControlPlugin.curScore) {
            if (syncedScoreXml === "") {
                stashPrompt = "leave"   // no record of the last commit or pull to compare with
                return
            }
            switchCheckBusy = true
            switchCheckTimer.start()
            return
        }
        continueBranchSwitch()
    }

    // After the "leave" step: offer the target branch's stash, if it has one.
    function continueBranchSwitch() {
        stashError = ""
        var sameBranchOpen = stashTargetBranch === currentBranch && scoreControlPlugin.curScore
        var info = sameBranchOpen ? null : readStashInfo(stashTargetBranch)
        if (info) {
            stashTargetInfo = info
            stashPrompt = "restore"
            return
        }
        openLatestForSwitch()
    }

    function openLatestForSwitch() {
        var openLatest = stashContinue
        stashPrompt = ""
        stashContinue = null
        stashTargetInfo = null
        if (openLatest)
            openLatest()
    }

    function cancelBranchSwitch() {
        if (stashBusy)
            return
        stashPrompt = ""
        stashContinue = null
        stashTargetInfo = null
        stashError = ""
    }

    // Switch the active draft WITHOUT pulling/overwriting the score currently
    // open in MuseScore (e.g., when adding a local/untracked score to a draft).
    function switchBranchKeepingOpenScore(targetBranch) {
        targetBranch = (targetBranch || "").trim()
        if (targetBranch === "" || stashBusy)
            return
        stashPrompt = ""
        stashContinue = null
        stashTargetInfo = null
        stashError = ""
        currentBranch = targetBranch
        restoredStashBranch = ""
        syncedScoreXml = ""
        // Detach from any previous branch's commit hash so saving attaches to targetBranch's head.
        if (scoreProjectId !== currentProjectId || (scoreBranch !== "" && scoreBranch !== targetBranch) || readScoreTag("branch") !== targetBranch) {
            scoreCommitHash = ""
            scoreBranch = ""
        }
        forkBranchName = ""
        commitError = ""
        clearCommit()
        loadCurrentCommit()
        refreshSyncStatus()
        homeNotice = "Switched to " + displayBranch(targetBranch) + " — keeping your open score."
        if (currentScreen === "branches")
            currentScreen = "home"
    }

    function activeBranchOptions() {
        var opts = []
        var foundCurrent = false
        for (var i = 0; i < projectBranches.length; ++i) {
            var b = projectBranches[i]
            if (b.archived)
                continue
            if (b.name === currentBranch)
                foundCurrent = true
            opts.push({ name: b.name, label: displayBranch(b.name) })
        }
        if (!foundCurrent && currentBranch !== "") {
            opts.unshift({ name: currentBranch, label: displayBranch(currentBranch) })
        }
        return opts
    }

    // ------------------------------------------------------------------
    // CHANGE DETECTION: export the open score and compare it with the
    // version last committed or opened. MuseScore 4 plugins can't ask
    // whether a score is modified, so this is the reliable way.
    // ------------------------------------------------------------------
    function normalizeScoreXml(xml) {
        return (xml || "").replace(/<encoding-date>[^<]*<\/encoding-date>/g, "").trim()
    }

    // Called after a pull or restore: remember what the score looks like now.
    function startBaselineExport() {
        syncedScoreXml = ""
        baselineExportAttempts = 0
        baselineExportTimer.start()
    }

    function runBaselineExport() {
        if (!scoreControlPlugin.curScore)
            return
        if (pendingExportCallback) {
            // Another export (e.g. a commit) is running; try again shortly.
            if (++baselineExportAttempts < 20)
                baselineExportTimer.start()
            return
        }
        exportCurrentScoreForCommit(function(ok, xml) {
            if (ok)
                syncedScoreXml = normalizeScoreXml(xml)
        })
    }

    function runSwitchCheck() {
        if (pendingExportCallback) {
            switchCheckBusy = false
            stashPrompt = "leave"   // can't check right now; ask to be safe
            return
        }
        exportCurrentScoreForCommit(function(ok, xml) {
            switchCheckBusy = false
            if (ok && syncedScoreXml !== "" && normalizeScoreXml(xml) === syncedScoreXml) {
                continueBranchSwitch()   // nothing changed since the last commit or pull
                return
            }
            stashPrompt = "leave"
        })
    }

    // MuseScore 4 shows its Home screen when the plugin closes the open score.
    // Ask it to show the score again. The launcher isn't an official plugin API,
    // so this does nothing on versions that don't offer it.
    function showScorePage() {
        try {
            if (typeof api !== "undefined" && api && api.launcher && api.launcher.open)
                api.launcher.open("musescore://notation")
        } catch (e) {
            console.warn("Could not switch MuseScore to the score page: " + e)
        }
    }

    // ------------------------------------------------------------------
    // SYNC STATUS + PULL LATEST
    // The plugin remembers which project and commit the open score came from
    // (set when it opens a commit or restores a stash, and when you commit).
    // Home asks GET /sync whether that commit is still the branch's latest.
    // ------------------------------------------------------------------

    // True when the open score is the one the plugin last opened or committed.
    function openScoreName() {
        var score = scoreControlPlugin.curScore
        if (!score)
            return ""
        return String(score.scoreName || score.title || "")
    }

    function trackedScoreIsOpen() {
        return hasTrackedScore && !!scoreControlPlugin.curScore
               && openScoreName() === trackedScoreName
    }

    // The open score's ScoreControl info is also stored inside the score as
    // meta tags (saved with the file), so it survives restarting MuseScore.
    function readScoreTag(name) {
        try {
            var score = scoreControlPlugin.curScore
            return score ? String(score.metaTag("scorecontrol-" + name) || "") : ""
        } catch (e) {
            return ""
        }
    }

    function writeScoreTags(projectId, projectName, branch, commit) {
        try {
            var score = scoreControlPlugin.curScore
            if (!score)
                return
            score.setMetaTag("scorecontrol-project", projectId)
            score.setMetaTag("scorecontrol-projectName", projectName)
            score.setMetaTag("scorecontrol-branch", branch)
            score.setMetaTag("scorecontrol-commit", commit)
        } catch (e) {
            console.warn("Could not store ScoreControl info in the score: " + e)
        }
    }

    // When the plugin has no memory of the open score (MuseScore restarted, or the
    // plugin reloaded), pick up the info stored in the score, if it has any.
    function adoptScoreTags() {
        if (trackedScoreIsOpen() || !scoreControlPlugin.curScore)
            return
        var project = readScoreTag("project")
        if (project === "")
            return
        hasTrackedScore = true
        trackedScoreName = openScoreName()
        scoreProjectId = project
        scoreProjectName = readScoreTag("projectName")
        scoreBranch = readScoreTag("branch")
        scoreCommitHash = readScoreTag("commit")
    }

    function rememberOpenScore(commit) {
        hasTrackedScore = !!scoreControlPlugin.curScore
        trackedScoreName = openScoreName()
        writeScoreTags(currentProjectId, currentProjectName, currentBranch, commit || "")
        scoreProjectId = currentProjectId
        scoreProjectName = currentProjectName
        scoreBranch = currentBranch
        scoreCommitHash = commit || ""
    }

    function forgetOpenScore() {
        hasTrackedScore = false
        trackedScoreName = ""
        scoreProjectId = ""
        scoreProjectName = ""
        scoreBranch = ""
        scoreCommitHash = ""
    }

    // syncState: "checking" | "same" | "behind" | "unrelated" | "unknown"
    //            | "noScore" | "otherProject" | "empty" | "error"
    function refreshSyncStatus() {
        if (!backendLoggedIn || currentProjectId === "")
            return
        syncError = ""
        adoptScoreTags()
        if (!scoreControlPlugin.curScore) {
            syncState = "noScore"
        } else if (trackedScoreIsOpen() && scoreProjectId !== ""
                   && scoreProjectId !== currentProjectId) {
            syncState = "otherProject"
            return
        }
        var sameBranch = scoreBranch === "" || scoreBranch === currentBranch
        var known = trackedScoreIsOpen() && scoreProjectId === currentProjectId
                    && sameBranch && scoreCommitHash !== ""
        var generation = ++syncGeneration
        if (syncState !== "noScore")
            syncState = "checking"
        var path = "/projects/" + encodeURIComponent(currentProjectId) + "/sync"
                 + "?branch=" + encodeURIComponent(currentBranch)
                 + (known ? "&commit=" + encodeURIComponent(scoreCommitHash) : "")
        apiRequest("GET", path, null, function(status, body) {
            if (generation !== syncGeneration)
                return
            if (status !== 200) {
                syncState = "error"
                syncError = apiErrorText(status, body)
                return
            }
            var data = body.data || {}
            var branch = data.branch || {}
            syncHeadHash = branch.headHash || ""
            syncCommitsAhead = data.commitsAhead || 0
            if (!scoreControlPlugin.curScore) {
                syncState = syncHeadHash === "" ? "empty" : "noScore"
                return
            }
            var relation = data.relation || "none"
            if (relation === "empty" || syncHeadHash === "")
                syncState = "empty"
            else if (!known || relation === "none")
                syncState = "unknown"
            else
                syncState = relation   // same | behind | unrelated
        })
    }

    // Opens the current branch's latest commit, checking for unsaved changes first.
    function pullLatest() {
        var branch = currentBranch
        var otherProject = syncState === "otherProject"
        var go = function(head) {
            if (!head) {
                syncState = "empty"
                return
            }
            requestBranchSwitch(branch, function() { pullCommit(head, branch) },
                                true, !otherProject)
        }
        if (syncHeadHash !== "" && !otherProject) {
            go(syncHeadHash)
            return
        }
        apiRequest("GET", "/projects/" + encodeURIComponent(currentProjectId) + "/branches/"
                   + encodeURIComponent(branch) + "/commits?limit=1", null,
            function(status, body) {
                if (status !== 200) {
                    syncState = "error"
                    syncError = apiErrorText(status, body)
                    return
                }
                var list = (body.data && body.data.commits) || []
                go(list.length ? list[0].hash : "")
            })
    }

    function syncBannerText() {
        var b = displayBranch(currentBranch)
        if (syncState === "checking") return "Checking for updates on " + b + "..."
        if (syncState === "same")
            return "✓  You have the latest version of " + b + "."
        if (syncState === "behind")
            return b + " has " + syncCommitsAhead + " newer version" + (syncCommitsAhead === 1 ? "" : "s")
                   + ". Update to open your collaborators' changes."
        if (syncState === "unrelated")
            return "Your open score isn't from " + b + " (it may be from another draft)."
        if (syncState === "unknown")
            return "Can't tell whether your open score is the latest version of " + b + "."
        if (syncState === "noScore") return "No score is open."
        if (syncState === "otherProject")
            return "The open score belongs to " + (scoreProjectName || "another project")
                   + ", not " + currentProjectName + "."
        if (syncState === "empty")
            return b + " has no saved versions yet. Save your score to create its first version."
        if (syncState === "error") return syncError
        return ""
    }

    function syncButtonText() {
        if (syncState === "behind") return "Open latest version  ↓"
        if (syncState === "otherProject") return "Open " + currentProjectName + "  →"
        if (syncState === "unrelated" || syncState === "unknown" || syncState === "noScore")
            return "Open latest version of " + displayBranch(currentBranch)
        return ""
    }

    function stashAndSwitch() {
        stashBusy = true
        stashError = ""
        stashExportTimer.start()
    }

    // Saves the open score as this branch's stash. Uses the same export as
    // committing (exportCurrentScoreForCommit), then copies the MusicXML text
    // into the stash file.
    function saveStash(branch, callback) {
        if (!scoreControlPlugin.curScore) {
            callback(false, "There is no score open.")
            return
        }
        var info = {
            projectId: currentProjectId,
            projectName: currentProjectName,
            branch: branch,
            baseHash: hasCommit ? commitHash : "",
            shortHash: hasCommit ? commitShortHash : "",
            message: hasCommit ? commitMessage : "",
            savedAt: new Date().toISOString()
        }
        exportCurrentScoreForCommit(function(ok, xml, exportError) {
            if (!ok) {
                callback(false, exportError)
                return
            }
            var base = stashBase(branch)
            stashFileIO.source = base + ".musicxml"
            if (!stashFileIO.write(xml)) {
                console.warn("Could not write stash file: " + base + ".musicxml")
                callback(false, "Couldn't write the saved work to " + base + ".musicxml.")
                return
            }
            stashFileIO.source = base + ".json"
            if (!stashFileIO.write(JSON.stringify(info))) {
                callback(false, "Couldn't save which commit the work is based on.")
                return
            }
            callback(true, "")
        })
    }

    // Opens the stash instead of the latest commit. The stash is copied to a
    // temporary file named after the project (like a pulled commit), so
    // MuseScore shows the project's name. The stash file itself stays put.
    function restoreStash() {
        var info = stashTargetInfo || {}
        var branch = stashTargetBranch
        stashPrompt = ""
        stashContinue = null
        stashTargetInfo = null
        stashFileIO.source = stashBase(branch) + ".musicxml"
        var xml = stashFileIO.exists() ? stashFileIO.read() : ""
        if (xml === "") {
            failPull("Couldn't read your saved work for " + branch + ".")
            return
        }
        var openPath = artifactsFolder() + "/" + pullFileName("MUSICXML")
        scoreFileIO.source = openPath
        if (!scoreFileIO.write(xml)) {
            failPull("Couldn't prepare your saved work for opening.")
            return
        }
        pendingPullFromStash = true
        pendingPullDoneText = "Restored your unfinished work on " + branch + "."
        pullBusy = true
        pullStatus = "Opening your unfinished work..."
        beginPullReplacement(openPath, branch, info.baseHash || "",
            { hash: info.baseHash || "", shortHash: info.shortHash || "",
              message: info.message || "", createdAt: null })
    }

    function discardStashAndOpenLatest() {
        deleteStash(stashTargetBranch)
        if (restoredStashBranch === stashTargetBranch)
            restoredStashBranch = ""
        openLatestForSwitch()
    }

    // Downloaded scores are named after the project, so saving one in
    // MuseScore always suggests the same file instead of a new one.
    function pullFileName(format) {
        var name = (currentProjectName || "").replace(/[\\\/:*?"<>|]+/g, "_").trim()
        if (name === "" || name.charAt(0) === ".")
            name = "score"
        if (format === "MSCZ")
            return name + ".mscz"
        if (format === "MSCX")
            return name + ".mscx"
        return name + ".musicxml"
    }

    function openBranchCommit(branchName) {
        branchName = (branchName || "").trim()
        if (branchName === "")
            return
        var branch = null
        for (var i = 0; i < projectBranches.length; ++i) {
            if (projectBranches[i].name === branchName) {
                branch = projectBranches[i]
                break
            }
        }
        if (!branch) {
            branchesError = "That draft could not be found."
            return
        }
        if (!branch.headHash) {
            switchBranchKeepingOpenScore(branchName)
            return
        }
        var headHash = branch.headHash
        requestBranchSwitch(branchName, function() { pullCommit(headHash, branchName) }, true)
    }

    function failPull(message) {
        pullBusy = false
        pullStatus = message
        if (currentScreen === "history")
            historyError = message
        else if (currentScreen === "branches")
            branchesError = message
    }

    function removePullFile(path) {
        if (path === "")
            return
        scoreFileIO.source = path
        if (scoreFileIO.exists() && !scoreFileIO.remove())
            console.warn("Could not remove temporary pulled score: " + path)
    }

    function pullCommit(commitHash, branchName) {
        commitHash = (commitHash || "").trim()
        if (commitHash === "" || currentProjectId === "") {
            failPull("No commit is available to pull.")
            return
        }
        branchName = branchName || currentBranch
        pullBusy = true
        pullStatus = "Loading commit " + commitHash.substring(0, 7) + "..."
        historyError = ""
        branchesError = ""

        apiRequest("GET", "/projects/" + encodeURIComponent(currentProjectId)
                   + "/commits/" + encodeURIComponent(commitHash), null,
            function(detailStatus, detailBody) {
                if (detailStatus !== 200) {
                    failPull(apiErrorText(detailStatus, detailBody))
                    return
                }
                var detail = (detailBody.data && detailBody.data.commit)
                           ? detailBody.data.commit
                           : (detailBody.commit || {})
                var files = detail.files || []
                var targetFile = null
                for (var i = 0; i < files.length; ++i) {
                    if (files[i].format === "MSCX" && (files[i].role === "native" || files[i].role === "primary")) {
                        targetFile = files[i]
                        break
                    }
                }
                if (!targetFile) {
                    for (var j = 0; j < files.length; ++j) {
                        if (files[j].role === "primary") {
                            targetFile = files[j]
                            break
                        }
                    }
                }
                if (!targetFile) {
                    failPull("This commit has no score file to pull.")
                    return
                }
                if (targetFile.format === "MSCZ") {
                    failPull("This commit only has a binary .mscz file. Download it from the ScoreControl website.")
                    return
                }
                apiRequest("GET", "/projects/" + encodeURIComponent(currentProjectId)
                           + "/blobs/" + encodeURIComponent(targetFile.sha256)
                           + "?encoding=base64", null,
                    function(blobStatus, blobBody) {
                        if (blobStatus !== 200) {
                            failPull(apiErrorText(blobStatus, blobBody))
                            return
                        }
                        var data = blobBody.data || {}
                        var base64 = data.base64 || ""
                        if (base64 === "") {
                            failPull("The server returned an empty score blob.")
                            return
                        }
                        var text = Qt.atob(base64)
                        if (!text) {
                            failPull("The downloaded score could not be decoded.")
                            return
                        }
                        var workDir = artifactsFolder()
                        var tempPath = workDir + "/" + pullFileName(targetFile.format)
                        scoreFileIO.source = tempPath
                        var wrote = scoreFileIO.write(text)
                        if (!wrote) {
                            failPull("MuseScore could not write the downloaded score.")
                            return
                        }
                        // Keep pulled .mscx files on disk so curScore.path stays valid
                        // and the next commit automatically includes the .mscx native file.
                        pendingPullKeepFile = (targetFile.format === "MSCX")
                        var audioFile = null
                        if (targetFile.format === "MSCX") {
                            for (var k = 0; k < files.length; ++k) {
                                var p = String(files[k].path || "")
                                if (p === "audiosettings.json" || p.slice(-19) === "/audiosettings.json") {
                                    audioFile = files[k]
                                    break
                                }
                            }
                        }
                        if (audioFile && audioFile.sha256) {
                            apiRequest("GET", "/projects/" + encodeURIComponent(currentProjectId)
                                       + "/blobs/" + encodeURIComponent(audioFile.sha256)
                                       + "?encoding=base64", null,
                                function(audioStatus, audioBody) {
                                    if (audioStatus === 200) {
                                        var ad = audioBody.data || {}
                                        var ab64 = ad.base64 || ""
                                        if (ab64 !== "") {
                                            try {
                                                var audioText = Qt.atob(ab64)
                                                if (audioText) {
                                                    scoreFileIO.source = workDir + "/audiosettings.json"
                                                    scoreFileIO.write(audioText)
                                                }
                                            } catch (e) {
                                                console.warn("Could not restore audiosettings.json: " + e)
                                            }
                                        }
                                    }
                                    beginPullReplacement(tempPath, branchName, commitHash, detail)
                                })
                            return
                        }
                        beginPullReplacement(tempPath, branchName, commitHash, detail)
                    })
            })
    }

    function beginPullReplacement(path, branchName, commitHash, detail) {
        pendingPullPath = path
        pendingPullBranch = branchName
        pendingPullHash = commitHash
        pendingPullCommit = detail
        pendingPullOriginalScore = scoreControlPlugin.curScore
        pendingPullAttempts = 0
        pullBusy = true

        if (pendingPullOriginalScore) {
            pendingPullPhase = "closing"
            // MuseScore marks opened MusicXML as modified, so it may ask to save.
            pullStatus = "If MuseScore asks to save the old score, choose \"Don't save\":"
                       + " ScoreControl already has your committed or saved work."
            scoreControlPlugin.closeScore(pendingPullOriginalScore)
            pullReplacementTimer.start()
        } else {
            openPendingPullScore()
        }
    }

    function openPendingPullScore() {
        pendingPullPhase = "opening"
        pendingPullAttempts = 0
        pendingPullBaselineScore = scoreControlPlugin.curScore
        pullStatus = "Opening selected commit..."
        scoreControlPlugin.readScore(pendingPullPath, false)
        pullReplacementTimer.start()
    }

    function pollPullReplacement() {
        if (pendingPullPath === "" || pendingPullPhase === "")
            return

        var currentScore = scoreControlPlugin.curScore
        if (pendingPullPhase === "closing") {
            if (currentScore === pendingPullOriginalScore) {
                pendingPullAttempts++
                if (pendingPullAttempts >= 600) {
                    finishPullReplacement(false,
                        "The current score remained open; the selected commit was not loaded.")
                    return
                }
                pullReplacementTimer.start()
                return
            }
            openPendingPullScore()
            return
        }

        if (pendingPullPhase === "opening") {
            if (!currentScore || currentScore === pendingPullBaselineScore) {
                pendingPullAttempts++
                if (pendingPullAttempts >= 600) {
                    finishPullReplacement(false,
                        "MuseScore did not open the selected commit.")
                    return
                }
                pullReplacementTimer.start()
                return
            }
            finishPullReplacement(true, "")
        }
    }

    function finishPullReplacement(ok, error) {
        pullReplacementTimer.stop()
        if (!ok) {
            if (pendingPullPhase === "closing" && !pendingPullKeepFile)
                removePullFile(pendingPullPath)
            pendingPullKeepFile = false
            pendingPullFromStash = false
            pendingPullDoneText = ""
            failPull(error)
            pendingPullPath = ""
            pendingPullBranch = ""
            pendingPullHash = ""
            pendingPullCommit = null
            pendingPullOriginalScore = null
            pendingPullBaselineScore = null
            pendingPullPhase = ""
            return
        }

        if (!pendingPullKeepFile)
            removePullFile(pendingPullPath)
        // A pulled .mscx stays on disk; remember it so the next commit includes it.
        var keptMscxPath = pendingPullKeepFile && /\.mscx$/i.test(pendingPullPath)
                           ? pendingPullPath : ""
        // A restored stash is now the open score; any other pull replaces it.
        restoredStashBranch = pendingPullFromStash ? pendingPullBranch : ""
        var doneText = pendingPullDoneText
        pendingPullKeepFile = false
        pendingPullFromStash = false
        pendingPullDoneText = ""
        var detail = pendingPullCommit || {}
        currentBranch = pendingPullBranch
        commitHash = detail.hash || pendingPullHash
        commitShortHash = detail.shortHash
            || (commitHash ? commitHash.substring(0, 7) : "")
        commitMessage = detail.message || ""
        commitDate = formatDate(detail.createdAt)
        commitAuthor = (detail.author && detail.author.username)
            ? detail.author.username : ""
        hasCommit = commitHash !== ""
        ++currentCommitLoadGeneration
        commitLoading = false
        pullBusy = false
        pullStatus = doneText !== "" ? doneText : "Pulled " + commitShortHash + "."
        skipNextHomeCommitRefresh = true
        pendingPullPath = ""
        pendingPullBranch = ""
        pendingPullHash = ""
        pendingPullCommit = null
        pendingPullOriginalScore = null
        pendingPullBaselineScore = null
        pendingPullPhase = ""
        rememberOpenScore(commitHash)
        if (keptMscxPath !== "")
            rememberMscxPath(keptMscxPath)
        currentScreen = "home"
        showScorePage()
        startBaselineExport()
        refreshSyncStatus()
    }

    function startSession(body) {
        accessToken = body.access_token
        refreshToken = body.refresh_token
        userEmail = (body.user && body.user.email) ? body.user.email : ""
        currentUserId = (body.user && body.user.id) ? body.user.id : ""
    }

    function clearForms() {
        loginPasswordField.text = ""
        signupPasswordField.text = ""
        signupConfirmField.text = ""
    }

        // Puts the Create Project form back to its defaults.
    function resetCreateProjectForm() {
        projectNameField.text = "My First Score"
        projectSlugField.text = ""
        projectDescriptionField.text = ""
        commitMessageField.text = "Initial commit from MuseScore"
        projectError = ""
    }

    // Mirrors scorecontrol_auth.normalize_username and the website's usernameSchema.
    // The database is still the final authority; this only gives faster feedback.
    property var reservedUsernames: ["admin", "api", "auth", "login", "logout",
        "signup", "settings", "support", "help", "www", "scorecontrol"]

    // Returns "" when valid, otherwise a message for the user.
    function usernameProblem(name) {
        if (name.length < 1 || name.length > 39)
            return "Username must be 1 to 39 characters."
        if (!/^[a-z0-9]+(-[a-z0-9]+)*$/.test(name))
            return "Use letters, numbers, and single hyphens; start and end with a letter or number."
        if (reservedUsernames.indexOf(name) !== -1)
            return "This username is reserved."
        return ""
    }

    function signUp(username, email, password, confirm) {
        authError = ""
        authInfo = ""
        // Same normalization as the database: trim + lowercase.
        var name = username.trim().toLowerCase()
        var problem = usernameProblem(name)
        if (problem !== "") {
            authError = problem
            return
        }
        if (email === "" || password === "") {
            authError = "Enter an email and a password."
            return
        }
        if (password.length < 8) {
            authError = "Password must be at least 8 characters."
            return
        }
        if (password !== confirm) {
            authError = "Passwords do not match."
            return
        }
        authBusy = true
        apiRequest("POST", "/auth/signup",
            { email: email, password: password, username: name },
            function(status, body) {
                authBusy = false
                if (status === 202) {
                    clearForms()
                    authInfo = "Account created. Check your email to confirm it, then log in."
                    currentScreen = "login"
                    return
                }
                if (status !== 201) {
                    authError = apiErrorText(status, body)
                    return
                }
                clearForms()
                routeAfterApiSignUp(email)
            })
    }

    function logIn(email, password) {
        authError = ""
        authInfo = ""
        if (email === "" || password === "") {
            authError = "Enter your email and password."
            return
        }
        authBusy = true
        authStage = "Signing in..."
        backendLogIn(email, password, function(ok, message) {
            authBusy = false
            authStage = ""
            if (!ok) {
                authError = message
                return
            }
            clearForms()
            authStage = "Loading your projects..."
            authBusy = true
            loadProjects(function(loaded) {
                authBusy = false
                authStage = ""
                if (loaded && userProjects.length === 0)
                    currentScreen = "createProject"
                else
                    currentScreen = "dashboard"
            })
        })
    }

    function requestPasswordReset(email) {
        authError = ""
        authInfo = ""
        if (email === "") {
            authError = "Enter your email address first."
            return
        }
        authBusy = true
        apiRequest("POST", "/auth/forgot-password", { email: email },
            function(status, body) {
                authBusy = false
                if (status < 200 || status >= 300) {
                    authError = apiErrorText(status, body)
                    return
                }
                authInfo = "If an account exists for that email, a password reset link has been sent."
            })
    }

    function logOut() {
        var token = accessToken
        accessToken = ""
        refreshToken = ""
        clearPersistedSession()
        userEmail = ""
        authError = ""
        authInfo = ""
        backendLoggedIn = false
        projectError = ""
        userProjects = []
        projectsError = ""
        projectsLoading = false
        authStage = ""
        currentProjectId = ""
        currentProjectName = ""
        currentProjectSlug = ""
        currentProjectRole = ""
        currentBranch = "main"
        restoredStashBranch = ""
        syncedScoreXml = ""
        forgetOpenScore()
        syncState = ""
        firstCommitMessage = ""
        currentUserId = ""
        projectMembers = []
        projectOwner = null
        membersLoading = false
        membersBusy = false
        membersError = ""
        membersInfo = ""
        clearCommit()
        clearForms()
        resetCreateProjectForm()
        currentScreen = "login"
        if (token !== "") {
            authRequest("/auth/v1/logout", {}, token, function(status, body) {
                if (status !== 204 && status !== 200 && status !== 401 && status !== 403) {
                    authInfo = "Signed out here, but the server could not end the session: "
                               + errorText(status, body)
                }
            })
        }
    }

    Control {
        anchors.fill: parent
        // Buttons use the website's secondary color with white text.
        palette.button: themeSecondary
        palette.buttonText: "#ffffff"
        palette.highlight: themePrimary
        background: Rectangle { color: themeBg }

        // HEADER
        Rectangle {
            id: header
            width: parent.width
            height: 55
            color: themeNavbar

            Row {
                anchors.fill: parent
                anchors.leftMargin: 16
                spacing: 10

                // Embedded white SCORECONTROL SVG wordmark (791.1 x 102.3).
                // Falls back to white SCORECONTROL text if Qt SVG rendering is unavailable.
                Image {
                    id: headerLogo
                    anchors.verticalCenter: parent.verticalCenter
                    source: logoSvgDataUri
                    height: 22
                    width: Math.round(height * 791.1 / 102.3)
                    sourceSize.height: height * 2
                    sourceSize.width: width * 2
                    fillMode: Image.PreserveAspectFit
                    smooth: true
                    mipmap: true
                    visible: status === Image.Ready
                }

                Text {
                    visible: headerLogo.status !== Image.Ready
                    anchors.verticalCenter: parent.verticalCenter
                    text: "SCORECONTROL"
                    color: "#ffffff"
                    font.pixelSize: 18
                    font.bold: true
                    font.letterSpacing: 0.8
                }
            }
        }
        // CONTENT AREA: everything below the header. Screens fill this,
        // so they can never draw over the header bar.
        Item {
            id: content
            anchors.top: header.bottom
            anchors.left: parent.left
            anchors.right: parent.right
            anchors.bottom: parent.bottom
            clip: true


            // LOGIN SCREEN
            Column {
                visible: currentScreen === "login"

                anchors.centerIn: parent
                width: parent.width - 48
                spacing: 14

                Text {
                    text: "Sign in to ScoreControl"
                    font.pixelSize: 24
                    font.bold: true
                    color: themeSecondary
                    anchors.horizontalCenter: parent.horizontalCenter
                }

                Text {
                    text: "Sign in to save versions and collaborate\n"
                          + "on your scores in MuseScore."
                    horizontalAlignment: Text.AlignHCenter
                    color: themeInk2
                    font.pixelSize: 13
                    width: parent.width
                }

                Rectangle {
                    width: parent.width
                    height: loginCardColumn.implicitHeight + 36
                    radius: 14
                    color: themeSurface
                    border.color: themeLine

                    Column {
                        id: loginCardColumn
                        anchors.left: parent.left
                        anchors.right: parent.right
                        anchors.top: parent.top
                        anchors.margins: 18
                        spacing: 12

                        TextField {
                            id: loginEmailField
                            width: parent.width
                            height: 42
                            placeholderText: "Username or email"
                            inputMethodHints: Qt.ImhNone
                            enabled: !authBusy
                        }

                        TextField {
                            id: loginPasswordField
                            width: parent.width
                            height: 42
                            placeholderText: "Password"
                            echoMode: TextInput.Password
                            enabled: !authBusy
                            onAccepted: logIn(loginEmailField.text.trim(), text)
                        }

                        Text {
                            visible: authError !== ""
                            text: authError
                            color: themeDel
                            font.pixelSize: 12
                            wrapMode: Text.WordWrap
                            width: parent.width
                        }
                        Text {
                            visible: authInfo !== ""
                            text: authInfo
                            color: themeAdd
                            font.pixelSize: 12
                            wrapMode: Text.WordWrap
                            width: parent.width
                        }

                        CheckBox {
                            id: keepSignedInCheck
                            visible: canPersistSession
                            checked: keepSignedIn
                            enabled: !authBusy
                            text: "Keep me signed in on this computer"
                            font.pixelSize: 12
                            onCheckedChanged: keepSignedIn = checked
                        }

                        Button {
                            id: forgotPasswordButton
                            text: "Forgot password?"
                            flat: true
                            width: parent.width
                            enabled: !authBusy

                            contentItem: Text {
                                text: forgotPasswordButton.text
                                font: forgotPasswordButton.font
                                color: (forgotPasswordButton.hovered || forgotPasswordButton.down) ? "#ffffff" : themeSecondary
                                horizontalAlignment: Text.AlignHCenter
                                verticalAlignment: Text.AlignVCenter
                            }

                            onClicked: requestPasswordReset(loginEmailField.text.trim())
                        }

                        Button {
                            text: authBusy ? (authStage !== "" ? authStage : "Signing in...") : "Sign in"

                            width: parent.width
                            height: 44
                            enabled: !authBusy

                            onClicked: logIn(loginEmailField.text.trim(), loginPasswordField.text)
                        }

                        Button {
                            id: createAccountButton
                            text: "Create an account"
                            flat: true
                            width: parent.width
                            enabled: !authBusy

                            contentItem: Text {
                                text: createAccountButton.text
                                font: createAccountButton.font
                                color: (createAccountButton.hovered || createAccountButton.down) ? "#ffffff" : themeSecondary
                                horizontalAlignment: Text.AlignHCenter
                                verticalAlignment: Text.AlignVCenter
                            }

                            onClicked: {
                                authError = ""
                                authInfo = ""
                                currentScreen = "signup"
                            }
                        }
                    }
                }
            }

            // SIGN UP SCREEN
            Column {
                visible: currentScreen === "signup"

                anchors.centerIn: parent
                width: parent.width - 48
                spacing: 14

                Text {
                    text: "Create Your Account"
                    font.pixelSize: 24
                    font.bold: true
                    color: themeSecondary
                    anchors.horizontalCenter: parent.horizontalCenter
                }

                Text {
                    text: "Start saving versions and collaborating\n"
                          + "on your scores today."
                    horizontalAlignment: Text.AlignHCenter
                    color: themeInk2
                    font.pixelSize: 13
                    width: parent.width
                }

                Rectangle {
                    width: parent.width
                    height: signupCardColumn.implicitHeight + 36
                    radius: 14
                    color: themeSurface
                    border.color: themeLine

                    Column {
                        id: signupCardColumn
                        anchors.left: parent.left
                        anchors.right: parent.right
                        anchors.top: parent.top
                        anchors.margins: 18
                        spacing: 12

                        TextField {
                            id: signupUsernameField
                            width: parent.width
                            height: 42
                            placeholderText: "Username"
                            enabled: !authBusy
                        }

                        TextField {
                            id: signupEmailField
                            width: parent.width
                            height: 42
                            placeholderText: "Email"
                            inputMethodHints: Qt.ImhEmailCharactersOnly
                            enabled: !authBusy
                        }

                        TextField {
                            id: signupPasswordField
                            width: parent.width
                            height: 42
                            placeholderText: "Password"
                            echoMode: TextInput.Password
                            enabled: !authBusy
                        }

                        TextField {
                            id: signupConfirmField
                            width: parent.width
                            height: 42
                            placeholderText: "Confirm password"
                            echoMode: TextInput.Password
                            enabled: !authBusy
                            onAccepted: signUp(signupUsernameField.text.trim(),
                                               signupEmailField.text.trim(),
                                               signupPasswordField.text, text)
                        }

                        Text {
                            visible: authError !== ""
                            text: authError
                            color: themeDel
                            font.pixelSize: 12
                            wrapMode: Text.WordWrap
                            width: parent.width
                        }

                        Button {
                            text: authBusy ? (authStage !== "" ? authStage : "Creating account...") : "Create account"

                            width: parent.width
                            height: 44
                            enabled: !authBusy

                            onClicked: signUp(signupUsernameField.text.trim(),
                                              signupEmailField.text.trim(),
                                              signupPasswordField.text,
                                              signupConfirmField.text)
                        }

                        Button {
                            id: backToLoginButton
                            text: "‹  Back to sign in"
                            flat: true
                            width: parent.width
                            enabled: !authBusy

                            contentItem: Text {
                                text: backToLoginButton.text
                                font: backToLoginButton.font
                                color: (backToLoginButton.hovered || backToLoginButton.down) ? "#ffffff" : themeSecondary
                                horizontalAlignment: Text.AlignHCenter
                                verticalAlignment: Text.AlignVCenter
                            }

                            onClicked: {
                                authError = ""
                                authInfo = ""
                                currentScreen = "login"
                            }
                        }
                    }
                }
            }

            // DASHBOARD SCREEN: every project the user owns or belongs to,
            // newest first. Click one to open it on the Home screen.
            ColumnLayout {
                visible: currentScreen === "dashboard"

                anchors.fill: parent
                anchors.margins: 20
                spacing: 10

                RowLayout {
                    Layout.fillWidth: true

                    Text {
                        Layout.fillWidth: true
                        text: "Your Projects"
                        font.pixelSize: 22
                        font.bold: true
                        color: themeInk
                    }

                    Text {
                        text: projectsLoading ? "Loading..." : "↻ Refresh"
                        color: themeSecondary
                        font.pixelSize: 11
                        MouseArea {
                            anchors.fill: parent
                            enabled: !projectsLoading
                            cursorShape: Qt.PointingHandCursor
                            onClicked: loadProjects()
                        }
                    }
                }

                Text {
                    Layout.fillWidth: true
                    text: userProjects.length === 1 ? "1 project, newest first"
                          : userProjects.length + " projects, newest first"
                    visible: userProjects.length > 0
                    color: themeInk2
                    font.pixelSize: 12
                }

                // Error + retry
                Rectangle {
                    Layout.fillWidth: true
                    visible: projectsError !== ""
                    implicitHeight: dashboardErrorCol.implicitHeight + 24
                    color: themeDelBg
                    border.color: themeDel
                    radius: 6

                    Column {
                        id: dashboardErrorCol
                        anchors.left: parent.left
                        anchors.right: parent.right
                        anchors.top: parent.top
                        anchors.margins: 12
                        spacing: 6

                        Text {
                            text: projectsError
                            color: themeDel
                            font.pixelSize: 12
                            wrapMode: Text.WordWrap
                            width: parent.width
                        }

                        Text {
                            text: "Retry"
                            color: themeSecondary
                            font.pixelSize: 12
                            font.bold: true
                            MouseArea {
                                anchors.fill: parent
                                enabled: !projectsLoading
                                cursorShape: Qt.PointingHandCursor
                                onClicked: {
                                    if (backendLoggedIn)
                                        loadProjects()
                                    else
                                        logOut()   // can't reconnect without the password
                                }
                            }
                        }
                    }
                }

                // Empty state (e.g. the last project was deleted on the website)
                Text {
                    Layout.fillWidth: true
                    visible: !projectsLoading && projectsError === "" && userProjects.length === 0
                    text: "You don't have any projects yet."
                    color: themeInk2
                    font.pixelSize: 13
                    wrapMode: Text.WordWrap
                }

                ListView {
                    id: projectList
                    Layout.fillWidth: true
                    Layout.fillHeight: true
                    clip: true
                    spacing: 8
                    model: userProjects
                    ScrollBar.vertical: ScrollBar {}

                    delegate: Rectangle {
                        width: projectList.width
                        height: projectCard.implicitHeight + 24
                        radius: 7
                        color: projectCardArea.containsMouse ? themeSurface2 : "white"
                        border.color: modelData.id === currentProjectId ? themePrimary : themeLine
                        border.width: modelData.id === currentProjectId ? 2 : 1

                        Column {
                            id: projectCard
                            anchors.left: parent.left
                            anchors.right: parent.right
                            anchors.top: parent.top
                            anchors.margins: 12
                            spacing: 5

                            Row {
                                width: parent.width
                                spacing: 8

                                Text {
                                    id: projectCardName
                                    text: modelData.name || "(untitled)"
                                    font.pixelSize: 14
                                    font.bold: true
                                    color: themeSecondary
                                    elide: Text.ElideRight
                                    width: Math.min(implicitWidth,
                                                    parent.width - roleBadge.width - parent.spacing)
                                }

                                Rectangle {
                                    id: roleBadge
                                    visible: !!modelData.role
                                    anchors.verticalCenter: projectCardName.verticalCenter
                                    width: roleText.implicitWidth + 12
                                    height: roleText.implicitHeight + 4
                                    radius: height / 2
                                    color: "transparent"
                                    border.color: themeLine

                                    Text {
                                        id: roleText
                                        anchors.centerIn: parent
                                        text: displayRole(modelData.role)
                                        font.pixelSize: 10
                                        color: themeInk2
                                    }
                                }
                            }

                            Text {
                                visible: !!modelData.description
                                text: modelData.description || ""
                                color: themeInk2
                                font.pixelSize: 12
                                wrapMode: Text.WordWrap
                                maximumLineCount: 2
                                elide: Text.ElideRight
                                width: parent.width
                            }

                            Text {
                                text: {
                                    var h = modelData.head
                                    var branch = (h && h.name) || modelData.defaultBranch || "main"
                                    if (h && h.headMessage)
                                        return "⑂ " + branch + "  ·  " + h.headMessage
                                    if (h)
                                        return "⑂ " + branch + "  ·  no commits yet"
                                    return "⑂ " + branch
                                }
                                color: themeInk2
                                font.pixelSize: 11
                                elide: Text.ElideRight
                                width: parent.width
                            }

                            Text {
                                visible: projectCreatedAt(modelData) > 0
                                text: "Created " + formatDate(modelData.createdAt || modelData.created_at)
                                color: themeInk3
                                font.pixelSize: 10
                            }
                        }

                        MouseArea {
                            id: projectCardArea
                            anchors.fill: parent
                            hoverEnabled: true
                            cursorShape: Qt.PointingHandCursor
                            onClicked: openProject(modelData)
                        }
                    }
                }

                Button {
                    Layout.fillWidth: true
                    Layout.preferredHeight: 43
                    text: "+  New Project"
                    onClicked: {
                        projectError = ""
                        currentScreen = "createProject"
                    }
                }

                Button {
                    id: dashboardLogOutButton
                    Layout.fillWidth: true
                    Layout.preferredHeight: 36
                    text: "Log out" + (userEmail !== "" ? " (" + userEmail + ")" : "")
                    flat: true

                    contentItem: Text {
                        text: dashboardLogOutButton.text
                        font: dashboardLogOutButton.font
                        color: (dashboardLogOutButton.hovered || dashboardLogOutButton.down) ? "#ffffff" : themeSecondary
                        horizontalAlignment: Text.AlignHCenter
                        verticalAlignment: Text.AlignVCenter
                    }

                    onClicked: logOut()
                }
            }

            // CREATE PROJECT SCREEN
            ScrollView {
                visible: currentScreen === "createProject"
                anchors.fill: parent
                contentWidth: availableWidth

                Column {
                    x: 25
                    y: 25
                    width: parent.width - 50
                    spacing: 12

                    // With projects: back to the dashboard. Without any: there's
                    // nothing to go back to, so offer to log out instead.
                    Button {
                        id: createProjectBackButton
                        text: userProjects.length > 0 ? "‹  Back to projects" : "‹  Log out"
                        flat: true
                        enabled: !projectBusy

                        contentItem: Text {
                            text: createProjectBackButton.text
                            font: createProjectBackButton.font
                            color: (createProjectBackButton.hovered || createProjectBackButton.down) ? "#ffffff" : themeSecondary
                            horizontalAlignment: Text.AlignHCenter
                            verticalAlignment: Text.AlignVCenter
                        }

                        onClicked: {
                            projectError = ""
                            if (userProjects.length > 0)
                                currentScreen = "dashboard"
                            else
                                logOut()
                        }
                    }

                    Text {
                        text: "Create a New Project"
                        font.pixelSize: 22
                        font.bold: true
                        color: themeInk
                    }

                    Text {
                        text: userProjects.length > 0
                              ? "Start a new project for this score."
                              : "You don't have a project yet.\n"
                                + "Would you like to create one for this score?"
                        color: themeInk2
                        font.pixelSize: 13
                    }

                    Text {
                        text: "Project name"
                        font.bold: true
                        color: themeInk
                    }

                    TextField {
                        id: projectNameField

                        width: parent.width
                        height: 42

                        text: "My First Score"
                        placeholderText: "Project name"
                        enabled: !projectBusy
                        onAccepted: createProject(text, projectDescriptionField.text,
                                                  projectSlugField.text)
                    }

                    Text {
                        text: "Project slug (optional)"
                        font.bold: true
                        color: themeInk
                    }

                    TextField {
                        id: projectSlugField

                        width: parent.width
                        height: 42

                        placeholderText: "my-score"
                        enabled: !projectBusy
                    }

                    Text {
                        text: "Description (optional)"
                        font.bold: true
                        color: themeInk
                    }

                    TextField {
                        id: projectDescriptionField

                        width: parent.width
                        height: 42

                        placeholderText: "What is this score?"
                        enabled: !projectBusy
                        onAccepted: createProject(projectNameField.text, text,
                                                  projectSlugField.text)
                    }

                    Text {
                        text: "First version note"
                        font.bold: true
                        color: themeInk
                    }

                    TextField {
                        id: commitMessageField

                        width: parent.width
                        height: 42

                        text: "First version from MuseScore"
                        placeholderText: "Version note"
                        enabled: !projectBusy
                    }

                    Text {
                        text: "Used when you save your first version on Main Score."
                        color: themeInk2
                        font.pixelSize: 11
                        wrapMode: Text.WordWrap
                        width: parent.width
                    }

                    Text {
                        visible: projectError !== ""
                        text: projectError
                        color: themeDel
                        font.pixelSize: 12
                        wrapMode: Text.WordWrap
                        width: parent.width
                    }

                    Button {
                        text: projectBusy ? "Creating project..." : "Create Project"

                        width: parent.width
                        height: 45
                        enabled: !projectBusy

                        onClicked: createProject(projectNameField.text,
                                                 projectDescriptionField.text,
                                                 projectSlugField.text)
                    }

                    Text {
                        text: "Starts a new project with a Main Score draft ready for your first version."
                        color: themeInk2
                        font.pixelSize: 11
                        horizontalAlignment: Text.AlignHCenter
                        width: parent.width
                    }
                }
            }

            // HOME SCREEN
            Flickable {
                id: homeScroll
                visible: currentScreen === "home"
                anchors.fill: parent
                contentWidth: width
                contentHeight: homeScrollColumn.implicitHeight + 40
                clip: true
                boundsBehavior: Flickable.StopAtBounds
                ScrollBar.vertical: ScrollBar {}
                onVisibleChanged: if (visible) contentY = 0

                Column {
                    id: homeScrollColumn
                    x: 20
                    y: 20
                    width: homeScroll.width - 40
                    // Fetch the real commit every time Home opens.
                    onVisibleChanged: if (!visible) { homeNotice = "" } else {
                        if (skipNextHomeCommitRefresh)
                            skipNextHomeCommitRefresh = false
                        else
                            loadCurrentCommit()
                        loadOpenPullRequests()
                        refreshSyncStatus()
                    }

                    spacing: 12

                    Text {
                        text: "‹  All projects"
                        color: allProjectsArea.containsMouse ? themePrimary : themeSecondary
                        font.pixelSize: 12
                        MouseArea {
                            id: allProjectsArea
                            anchors.fill: parent
                            hoverEnabled: true
                            cursorShape: Qt.PointingHandCursor
                            onClicked: {
                                loadProjects()   // picks up projects created since the last load
                                currentScreen = "dashboard"
                            }
                        }
                    }

                    Text {
                        text: currentProjectName !== "" ? currentProjectName : "My First Score"
                        font.pixelSize: 21
                        font.bold: true
                        color: themeInk
                    }

                    Text {
                        text: "⑂  " + displayBranch(currentBranch)
                        color: themeSecondary
                        font.pixelSize: 13
                    }

                    Rectangle {
                        width: parent.width
                        height: commitInfo.implicitHeight + 30   // grows with long messages

                        color: "white"
                        border.color: themeLine
                        radius: 7

                        Column {
                            id: commitInfo
                            anchors.left: parent.left
                            anchors.right: parent.right
                            anchors.top: parent.top
                            anchors.margins: 15
                            spacing: 7

                            Row {
                                width: parent.width

                                Text {
                                    text: "LATEST SAVED VERSION"
                                    font.pixelSize: 10
                                    font.bold: true
                                    color: themeInk2
                                    width: parent.width - refreshCommit.width
                                    anchors.verticalCenter: parent.verticalCenter
                                }

                                Text {
                                    id: refreshCommit
                                    text: commitLoading ? "Loading..." : "↻ Refresh"
                                    color: themeSecondary
                                    font.pixelSize: 11
                                    MouseArea {
                                        anchors.fill: parent
                                        enabled: !commitLoading
                                        onClicked: {
                                            loadCurrentCommit()
                                            refreshSyncStatus()
                                        }
                                    }
                                }
                            }

                            // Error
                            Text {
                                visible: commitError !== ""
                                text: commitError
                                color: themeDel
                                font.pixelSize: 12
                                wrapMode: Text.WordWrap
                                width: parent.width
                            }

                            // Empty branch (new project)
                            Text {
                                visible: commitError === "" && !hasCommit && !commitLoading
                                text: "No saved versions on " + displayBranch(currentBranch) + " yet.\n"
                                      + "Save your score to create its first version."
                                color: themeInk2
                                font.pixelSize: 12
                                wrapMode: Text.WordWrap
                                width: parent.width
                            }

                            // Real commit
                            Text {
                                visible: hasCommit
                                text: commitTitle(commitMessage) || "Saved version"
                                font.bold: true
                                font.pixelSize: 13
                                color: themeInk
                                wrapMode: Text.WordWrap
                                width: parent.width
                            }

                            Text {
                                visible: hasCommit && commitBody(commitMessage) !== ""
                                text: commitBody(commitMessage)
                                color: themeInk2
                                font.pixelSize: 11
                                wrapMode: Text.WordWrap
                                textFormat: Text.PlainText
                                width: parent.width
                            }

                            Text {
                                visible: hasCommit
                                text: commitDate + (commitAuthor !== "" ? "  ·  " + commitAuthor : "")
                                color: themeInk2
                                font.pixelSize: 10
                            }
                        }
                    }

                    Rectangle {
                        visible: homeNotice !== ""
                        width: parent.width
                        height: homeNoticeText.implicitHeight + 20
                        color: themeAddBg
                        border.color: themeAdd
                        radius: 6

                        Text {
                            id: homeNoticeText
                            anchors.left: parent.left
                            anchors.right: parent.right
                            anchors.verticalCenter: parent.verticalCenter
                            anchors.margins: 12
                            wrapMode: Text.WordWrap
                            text: homeNotice
                            color: themeAdd
                            font.pixelSize: 12
                            font.bold: true
                        }
                    }

                    // SYNC STATUS: is the open score the branch's latest commit?
                    Rectangle {
                        visible: syncState !== ""
                        width: parent.width
                        height: syncBannerColumn.implicitHeight + 24
                        radius: 6
                        color: syncState === "same" ? themeAddBg
                             : syncState === "error" ? themeDelBg
                             : (syncState === "behind" || syncState === "otherProject"
                                || syncState === "unrelated") ? themeConfBg
                             : themePrimaryTint
                        border.color: syncState === "same" ? themeAdd
                                    : syncState === "error" ? themeDel
                                    : (syncState === "behind" || syncState === "otherProject"
                                       || syncState === "unrelated") ? themeConf
                                    : themePrimary

                        Column {
                            id: syncBannerColumn
                            anchors.left: parent.left
                            anchors.right: parent.right
                            anchors.top: parent.top
                            anchors.margins: 12
                            spacing: 8

                            Text {
                                width: parent.width
                                wrapMode: Text.WordWrap
                                textFormat: Text.PlainText
                                font.pixelSize: 12
                                font.bold: syncState === "same" || syncState === "behind"
                                color: syncState === "same" ? themeAdd
                                     : syncState === "error" ? themeDel
                                     : (syncState === "behind" || syncState === "otherProject"
                                        || syncState === "unrelated") ? themeConf
                                     : themeInk2
                                text: syncBannerText()
                            }

                            Button {
                                visible: syncButtonText() !== ""
                                width: parent.width
                                height: 36
                                text: pullBusy ? "Opening..." : syncButtonText()
                                enabled: !pullBusy && !switchCheckBusy && stashPrompt === ""
                                onClicked: pullLatest()
                            }

                            Text {
                                visible: syncState === "error"
                                text: "Try again"
                                color: themeSecondary
                                font.pixelSize: 12
                                font.bold: true
                                MouseArea {
                                    anchors.fill: parent
                                    cursorShape: Qt.PointingHandCursor
                                    onClicked: refreshSyncStatus()
                                }
                            }
                        }
                    }

                    Button {
                        text: "Save New Version  →"

                        width: parent.width
                        height: 43

                        onClicked: {
                            // First commit: start with the message typed on Create Project.
                            newCommitMessage.text = nextCommitMessage(newCommitMessage.text)
                            currentScreen = "commit"
                        }
                    }

                    Button {
                        text: "Merge Proposals"
                              + (openPullRequests.length > 0
                                 ? "  (" + openPullRequests.length + " open)" : "")
                              + "  →"
                        width: parent.width
                        height: 43
                        enabled: currentProjectId !== ""
                        onClicked: currentScreen = "pulls"
                    }

                    Button {
                        text: "Version History  →"

                        width: parent.width
                        height: 43

                        onClicked: {
                            currentScreen = "history"
                        }
                    }

                    Button {
                        text: "Switch Draft  →"

                        width: parent.width
                        height: 43

                        onClicked: {
                            currentScreen = "branches"
                        }
                    }

                    Row {
                        width: parent.width
                        height: 40
                        spacing: 8

                        Button {
                            text: "Version Info"
                            width: (parent.width - parent.spacing) / 2
                            height: parent.height
                            onClicked: currentScreen = "metadata"
                        }

                        Button {
                            text: "Project Members"
                            width: (parent.width - parent.spacing) / 2
                            height: parent.height
                            enabled: currentProjectId !== ""
                            onClicked: {
                                membersError = ""
                                membersInfo = ""
                                currentScreen = "members"
                            }
                        }
                    }

                    Button {
                        id: logOutButton
                        text: "Log out" + (userEmail !== "" ? " (" + userEmail + ")" : "")
                        flat: true

                        width: parent.width
                        height: 40

                        contentItem: Text {
                            text: logOutButton.text
                            font: logOutButton.font
                            color: (logOutButton.hovered || logOutButton.down) ? "#ffffff" : themeSecondary
                            horizontalAlignment: Text.AlignHCenter
                            verticalAlignment: Text.AlignVCenter
                        }

                        onClicked: logOut()
                    }
                }
            }

            // PROJECT MEMBERS SCREEN
            // One scrolling page: the owner gets its own highlighted card at the
            // top, collaborators are listed below it, and the add form comes last.
            // Every card sizes to its content, so nothing stretches or squishes.
            Flickable {
                id: membersScroll
                visible: currentScreen === "members"
                onVisibleChanged: if (visible) {
                    contentY = 0
                    loadProjectMembers()
                }
                anchors.fill: parent
                contentWidth: width
                contentHeight: membersColumn.implicitHeight + 36
                clip: true
                boundsBehavior: Flickable.StopAtBounds
                ScrollBar.vertical: ScrollBar {}

                Column {
                    id: membersColumn
                    x: 18
                    y: 18
                    width: membersScroll.width - 36
                    spacing: 10

                    Row {
                        width: parent.width

                        Button {
                            id: membersBackButton
                            text: "‹  Back"
                            flat: true

                            contentItem: Text {
                                text: membersBackButton.text
                                font: membersBackButton.font
                                color: (membersBackButton.hovered || membersBackButton.down) ? "#ffffff" : themeSecondary
                                horizontalAlignment: Text.AlignHCenter
                                verticalAlignment: Text.AlignVCenter
                            }

                            onClicked: currentScreen = "home"
                        }

                        Item {
                            width: parent.width - membersBackButton.width - membersRefresh.width
                            height: 1
                        }

                        Text {
                            id: membersRefresh
                            anchors.verticalCenter: parent.verticalCenter
                            text: membersLoading ? "Loading..." : "↻ Refresh"
                            color: themeSecondary
                            font.pixelSize: 11
                            MouseArea {
                                anchors.fill: parent
                                enabled: !membersLoading && !membersBusy
                                cursorShape: Qt.PointingHandCursor
                                onClicked: loadProjectMembers()
                            }
                        }
                    }

                    Text {
                        text: "Project Members"
                        font.pixelSize: 22
                        font.bold: true
                        color: themeInk
                    }

                    Text {
                        width: parent.width
                        text: currentProjectName + "  ·  you are " + displayRole(currentProjectRole)
                        color: themeInk2
                        font.pixelSize: 12
                        elide: Text.ElideRight
                    }

                    Text {
                        width: parent.width
                        visible: membersError !== ""
                        text: membersError
                        color: themeDel
                        font.pixelSize: 12
                        wrapMode: Text.WordWrap
                    }

                    Text {
                        width: parent.width
                        visible: membersInfo !== ""
                        text: membersInfo
                        color: themeAdd
                        font.pixelSize: 12
                        wrapMode: Text.WordWrap
                    }

                    // OWNER
                    Text {
                        visible: membersByRole(true).length > 0
                        text: "OWNER"
                        font.pixelSize: 10
                        font.bold: true
                        color: themeInk2
                    }

                    Repeater {
                        model: membersByRole(true)

                        delegate: Rectangle {
                            // Blue outline marks your own card.
                            property bool isSelf: projectMemberUserId(modelData) === currentUserId
                            width: membersColumn.width
                            height: 60
                            radius: 8
                            color: themePrimaryTint
                            border.color: isSelf ? themePrimary : themeLine
                            border.width: isSelf ? 2 : 1

                            Rectangle {
                                id: ownerAvatar
                                anchors.left: parent.left
                                anchors.leftMargin: 12
                                anchors.verticalCenter: parent.verticalCenter
                                width: 36
                                height: 36
                                radius: 18
                                color: themeSecondary

                                Text {
                                    anchors.centerIn: parent
                                    text: projectMemberName(modelData).charAt(0).toUpperCase()
                                    color: "white"
                                    font.bold: true
                                    font.pixelSize: 15
                                }
                            }

                            Column {
                                anchors.left: ownerAvatar.right
                                anchors.leftMargin: 10
                                anchors.right: ownerBadge.left
                                anchors.rightMargin: 8
                                anchors.verticalCenter: parent.verticalCenter
                                spacing: 2

                                Text {
                                    width: parent.width
                                    text: projectMemberName(modelData)
                                          + (projectMemberUserId(modelData) === currentUserId ? "  (you)" : "")
                                    font.bold: true
                                    font.pixelSize: 13
                                    color: themeInk
                                    elide: Text.ElideRight
                                }

                                Text {
                                    text: "Full control of the project"
                                    font.pixelSize: 11
                                    color: themeInk2
                                }
                            }

                            Rectangle {
                                id: ownerBadge
                                anchors.right: parent.right
                                anchors.rightMargin: 12
                                anchors.verticalCenter: parent.verticalCenter
                                width: ownerBadgeText.implicitWidth + 16
                                height: 22
                                radius: 11
                                color: themeSecondary

                                Text {
                                    id: ownerBadgeText
                                    anchors.centerIn: parent
                                    text: "★ Owner"
                                    color: "white"
                                    font.pixelSize: 11
                                    font.bold: true
                                }
                            }
                        }
                    }

                    // COLLABORATORS
                    Text {
                        topPadding: 6
                        text: "COLLABORATORS (" + membersByRole(false).length + ")"
                        font.pixelSize: 10
                        font.bold: true
                        color: themeInk2
                    }

                    Rectangle {
                        visible: !membersLoading && membersError === ""
                                 && membersByRole(false).length === 0
                        width: parent.width
                        height: 44
                        radius: 6
                        color: "white"
                        border.color: themeLine

                        Text {
                            anchors.centerIn: parent
                            text: canManageProjectMembers()
                                  ? "No collaborators yet. Add one below."
                                  : "No collaborators yet."
                            color: themeInk2
                            font.pixelSize: 12
                        }
                    }

                    Repeater {
                        model: membersByRole(false)

                        // Same layout as the owner card: avatar | name + what the role
                        // can do | role pill (a dropdown if you can change it) | action
                        delegate: Rectangle {
                            id: memberCardBox
                            property bool canEdit: canEditProjectMember(modelData)
                            property bool canRemove: canRemoveProjectMember(modelData)
                            property bool isSelf: projectMemberUserId(modelData) === currentUserId
                            property string role: projectMemberRole(modelData)
                            width: membersColumn.width
                            height: 64
                            radius: 8
                            color: "white"
                            // Blue outline marks your own card.
                            border.color: isSelf ? themePrimary : themeLine
                            border.width: isSelf ? 2 : 1

                            Rectangle {
                                id: memberAvatar
                                anchors.left: parent.left
                                anchors.leftMargin: 12
                                anchors.verticalCenter: parent.verticalCenter
                                width: 36
                                height: 36
                                radius: 18
                                color: themePrimary

                                Text {
                                    anchors.centerIn: parent
                                    text: projectMemberName(modelData).charAt(0).toUpperCase()
                                    color: "white"
                                    font.bold: true
                                    font.pixelSize: 15
                                }
                            }

                            Column {
                                anchors.left: memberAvatar.right
                                anchors.leftMargin: 10
                                anchors.right: memberRoleArea.left
                                anchors.rightMargin: 8
                                anchors.verticalCenter: parent.verticalCenter
                                spacing: 2

                                Text {
                                    width: parent.width
                                    text: projectMemberName(modelData) + (memberCardBox.isSelf ? "  (you)" : "")
                                    font.bold: true
                                    font.pixelSize: 13
                                    color: themeInk
                                    elide: Text.ElideRight
                                }

                                Text {
                                    width: parent.width
                                    text: roleDescription(memberCardBox.role)
                                    font.pixelSize: 11
                                    color: themeInk2
                                    elide: Text.ElideRight
                                }
                            }

                            // ROLE: a pill like the owner's, or a same-size dropdown for managers/owner
                            Item {
                                id: memberRoleArea
                                anchors.right: memberActionArea.left
                                anchors.rightMargin: memberActionArea.width > 0 ? 8 : 0
                                anchors.verticalCenter: parent.verticalCenter
                                width: memberCardBox.canEdit ? 118 : memberRolePill.width
                                height: 26

                                ComboBox {
                                    id: memberRoleCombo
                                    palette.button: "#ffffff"
                                    palette.buttonText: themeInk
                                    visible: memberCardBox.canEdit
                                    anchors.fill: parent
                                    font.pixelSize: 12
                                    model: currentProjectRole === "OWNER"
                                           ? ["Manager", "Collaborator", "Viewer"]
                                           : ["Collaborator", "Viewer"]
                                    currentIndex: memberRoleCombo.model.indexOf(displayRole(memberCardBox.role))
                                    enabled: !membersBusy
                                    // Picking a new role saves it right away.
                                    onActivated: {
                                        var nextRole = roleFromDisplay(currentText)
                                        if (nextRole !== memberCardBox.role)
                                            updateProjectMemberRole(modelData, nextRole)
                                    }
                                }

                                Rectangle {
                                    id: memberRolePill
                                    visible: !memberCardBox.canEdit
                                    anchors.right: parent.right
                                    anchors.verticalCenter: parent.verticalCenter
                                    width: memberRoleText.implicitWidth + 20
                                    height: 24
                                    radius: 12
                                    color: themePrimary

                                    Text {
                                        id: memberRoleText
                                        anchors.centerIn: parent
                                        text: displayRole(memberCardBox.role)
                                        color: "white"
                                        font.pixelSize: 12
                                        font.bold: true
                                    }
                                }
                            }

                            // ACTION: Leave (yourself) or Remove, after the role pill
                            Item {
                                id: memberActionArea
                                anchors.right: parent.right
                                anchors.rightMargin: 12
                                anchors.verticalCenter: parent.verticalCenter
                                width: memberCardBox.canRemove ? 66 : 0
                                height: 28

                                Button {
                                    visible: memberCardBox.canRemove
                                    anchors.fill: parent
                                    text: memberCardBox.isSelf ? "Leave" : "Remove"
                                    font.pixelSize: 12
                                    enabled: !membersBusy
                                    onClicked: removeProjectMember(modelData)
                                }
                            }
                        }
                    }

                    // ADD MEMBER
                    Rectangle {
                        visible: canManageProjectMembers()
                        width: parent.width
                        height: addMemberColumn.implicitHeight + 24
                        radius: 6
                        color: themeSurface2
                        border.color: themeLine

                        Column {
                            id: addMemberColumn
                            anchors.left: parent.left
                            anchors.right: parent.right
                            anchors.top: parent.top
                            anchors.margins: 12
                            spacing: 6

                            Text {
                                text: "Add a collaborator"
                                font.bold: true
                                color: themeInk
                            }

                            TextField {
                                id: memberUsernameField
                                width: parent.width
                                placeholderText: "Username"
                                enabled: !membersBusy
                                onAccepted: addProjectMember(text, roleFromDisplay(addMemberRoleCombo.currentText))
                            }

                            Row {
                                width: parent.width
                                spacing: 6

                                ComboBox {

                                    palette.button: "#ffffff"

                                    palette.buttonText: themeInk
                                    id: addMemberRoleCombo
                                    width: parent.width - addMemberButton.width - parent.spacing
                                    model: currentProjectRole === "OWNER"
                                           ? ["Manager", "Collaborator", "Viewer"]
                                           : ["Collaborator", "Viewer"]
                                    enabled: !membersBusy
                                }

                                Button {
                                    id: addMemberButton
                                    width: 80
                                    text: membersBusy ? "..." : "Add"
                                    enabled: !membersBusy && memberUsernameField.text.trim() !== ""
                                    onClicked: addProjectMember(memberUsernameField.text,
                                                                roleFromDisplay(addMemberRoleCombo.currentText))
                                }
                            }
                        }
                    }
                }
            }

            // COMMIT SCREEN
            Flickable {
                id: commitScroll
                visible: currentScreen === "commit"
                anchors.fill: parent
                contentWidth: width
                contentHeight: commitScrollColumn.implicitHeight + 50
                clip: true
                boundsBehavior: Flickable.StopAtBounds
                ScrollBar.vertical: ScrollBar {}
                onVisibleChanged: if (visible) {
                    contentY = 0
                    mscxPathError = ""
                    suggestError = ""
                    mscxEditing = false
                    openMscxPath = resolveOpenMscxPath()
                    loadProjectBranches()
                }

                Column {
                    id: commitScrollColumn
                    x: 25
                    y: 25
                    width: commitScroll.width - 50

                    spacing: 15

                    Button {
                        id: commitBackButton
                        text: "‹  Back"
                        flat: true

                        contentItem: Text {
                            text: commitBackButton.text
                            font: commitBackButton.font
                            color: (commitBackButton.hovered || commitBackButton.down) ? "#ffffff" : themeSecondary
                            horizontalAlignment: Text.AlignHCenter
                            verticalAlignment: Text.AlignVCenter
                        }

                        onClicked: {
                            currentScreen = "home"
                        }
                    }

                    Text {
                        text: "Save New Version"
                        font.pixelSize: 22
                        font.bold: true
                    }

                    Row {
                        width: parent.width
                        spacing: 8

                        Text {
                            id: commitDraftLabel
                            anchors.verticalCenter: parent.verticalCenter
                            text: "Draft:"
                            font.bold: true
                            color: themeInk2
                        }

                        ComboBox {
                            id: commitBranchCombo
                            palette.button: "#ffffff"
                            palette.buttonText: themeInk
                            width: parent.width - commitDraftLabel.width - parent.spacing
                            height: 36
                            font.pixelSize: 12
                            model: currentScreen === "commit"
                                   ? (projectBranches, activeBranchOptions())
                                   : []
                            textRole: "label"
                            currentIndex: {
                                var opts = model || []
                                for (var i = 0; i < opts.length; ++i) {
                                    if (opts[i].name === currentBranch)
                                        return i
                                }
                                return 0
                            }
                            enabled: !commitBusy && !suggestBusy && count > 0
                            onActivated: function(idx) {
                                var opts = model || []
                                if (idx >= 0 && idx < opts.length && opts[idx].name !== currentBranch) {
                                    switchBranchKeepingOpenScore(opts[idx].name)
                                }
                            }
                        }
                    }

                    // SCORE FILE: is the .mscx going up with this commit?
                    Rectangle {
                        width: parent.width
                        height: mscxBox.implicitHeight + 20
                        radius: 6
                        color: openMscxPath !== "" ? themeAddBg : themeConfBg
                        border.color: openMscxPath !== "" ? themeAdd : themeConf

                        Column {
                            id: mscxBox
                            anchors.left: parent.left
                            anchors.right: parent.right
                            anchors.top: parent.top
                            anchors.margins: 10
                            spacing: 6

                            Text {
                                width: parent.width
                                wrapMode: Text.WrapAnywhere
                                textFormat: Text.PlainText
                                font.pixelSize: 12
                                color: openMscxPath !== "" ? themeAdd : themeConf
                                font.bold: true
                                text: openMscxPath !== ""
                                      ? "✓  MuseScore project linked (automatic combining enabled)"
                                      : "Link your MuseScore folder for automatic combining"
                            }

                            Text {
                                visible: openMscxPath === ""
                                width: parent.width
                                wrapMode: Text.WordWrap
                                font.pixelSize: 11
                                color: themeInk2
                                text: "To combine edits with collaborators automatically later, save this"
                                      + " score once via File → Save As → Uncompressed MuseScore folder,"
                                      + " then paste the folder path below:"
                            }

                            Row {
                                visible: openMscxPath === "" || mscxEditing
                                width: parent.width
                                spacing: 6

                                TextField {
                                    id: mscxPathField
                                    width: parent.width - useMscxButton.width - parent.spacing
                                    height: 34
                                    font.pixelSize: 11
                                    placeholderText: "C:\\Users\\you\\Documents\\MuseScore4\\Scores\\score1"
                                    onAccepted: useTypedMscxPath(text)
                                }

                                Button {
                                    id: useMscxButton
                                    width: 70
                                    height: 34
                                    font.pixelSize: 12
                                    text: "Use"
                                    enabled: mscxPathField.text.trim() !== ""
                                    onClicked: useTypedMscxPath(mscxPathField.text)
                                }
                            }

                            Text {
                                visible: mscxPathError !== ""
                                width: parent.width
                                wrapMode: Text.WordWrap
                                font.pixelSize: 11
                                color: themeDel
                                text: mscxPathError
                            }

                            Text {
                                visible: openMscxPath !== "" && !mscxEditing
                                text: "Wrong file? Use a different one"
                                font.pixelSize: 11
                                color: themeSecondary
                                MouseArea {
                                    anchors.fill: parent
                                    cursorShape: Qt.PointingHandCursor
                                    onClicked: {
                                        mscxPathField.text = ""
                                        mscxPathError = ""
                                        mscxEditing = true
                                    }
                                }
                            }
                        }
                    }

                    Row {
                        width: parent.width

                        Text {
                            id: commitSummaryLabel
                            anchors.verticalCenter: parent.verticalCenter
                            text: "Summary"
                            font.bold: true
                        }

                        Item {
                            width: parent.width - commitSummaryLabel.width - suggestButton.width
                            height: 1
                        }

                        // AI COMMIT MESSAGE: fills Summary and Description from the changes.
                        Button {
                            id: suggestButton
                            height: 30
                            font.pixelSize: 12
                            text: suggestBusy ? "Suggesting..." : "Suggest"
                            enabled: !suggestBusy && !commitBusy && currentProjectRole !== "VIEWER"
                            onClicked: suggestCommitMessage()
                        }
                    }

                    Text {
                        visible: suggestInfo !== "" || suggestError !== "" || suggestBusy
                        width: parent.width
                        wrapMode: Text.WordWrap
                        font.pixelSize: 11
                        color: suggestError !== "" ? themeDel : themeInk2
                        text: suggestBusy ? "Reading your changes and writing a suggestion (up to about 10 seconds)..."
                              : (suggestError !== "" ? suggestError : suggestInfo)
                    }

                    TextField {
                        id: newCommitMessage

                        width: parent.width
                        height: 40

                        placeholderText: "e.g. Add second verse"
                        onAccepted: newCommitDescription.forceActiveFocus()
                    }

                    Text {
                        text: "Description (optional)"
                        font.bold: true
                    }

                    TextArea {
                        id: newCommitDescription

                        width: parent.width
                        height: 100
                        wrapMode: TextEdit.Wrap

                        placeholderText: "More detail: what changed and why..."
                    }

                    Text {
                        visible: commitError !== ""
                        text: commitError
                        wrapMode: Text.WordWrap
                        color: themeDel
                    }

                    Text {
                        visible: commitStatus !== ""
                        text: commitStatus
                        wrapMode: Text.WordWrap
                        color: themeInk2
                    }

                    TextField {
                        id: forkBranchField
                        width: parent.width
                        placeholderText: "New draft name (only if a newer version exists)"
                        text: forkBranchName
                        onTextChanged: forkBranchName = text
                    }

                    Item {
                        width: 1
                        height: 20
                    }

                    Button {
                        text: "Save Version"

                        width: parent.width
                        height: 45
                        enabled: !commitBusy

                        onClicked: submitCommit()
                    }
                }
            }

            // HISTORY SCREEN
            Flickable {
                id: historyScroll
                visible: currentScreen === "history"
                anchors.fill: parent
                contentWidth: width
                contentHeight: historyScrollColumn.implicitHeight + 40
                clip: true
                boundsBehavior: Flickable.StopAtBounds
                ScrollBar.vertical: ScrollBar {}
                onVisibleChanged: if (visible) contentY = 0

                Column {
                    id: historyScrollColumn
                    x: 20
                    y: 20
                    width: historyScroll.width - 40
                    onVisibleChanged: if (visible) {
                        selectedHistoryCommit = null
                        historyCursor = ""
                        loadBranchHistory(currentBranch, "")
                    }

                    spacing: 10

                    Button {
                        id: historyBackButton
                        text: "‹  Back"
                        flat: true

                        contentItem: Text {
                            text: historyBackButton.text
                            font: historyBackButton.font
                            color: (historyBackButton.hovered || historyBackButton.down) ? "#ffffff" : themeSecondary
                            horizontalAlignment: Text.AlignHCenter
                            verticalAlignment: Text.AlignVCenter
                        }

                        onClicked: {
                            currentScreen = "home"
                        }
                    }

                    Text {
                        text: "Version History"
                        font.pixelSize: 22
                        font.bold: true
                    }

                    Text {
                        text: "Choose a saved version of this score to open."
                        color: themeInk2
                        font.pixelSize: 12
                    }

                    Text {
                        visible: historyError !== ""
                        text: historyError
                        color: themeDel
                        wrapMode: Text.WordWrap
                        width: parent.width
                    }

                    Text {
                        visible: historyLoading
                        text: "Loading history..."
                        color: themeInk2
                    }

                    ListView {
                        id: historyList
                        width: parent.width
                        height: 360
                        clip: true
                        spacing: 8
                        model: historyCommits

                        delegate: Rectangle {
                            width: historyList.width
                            height: 76
                            color: "white"
                            border.color: selectedHistoryCommit
                                && selectedHistoryCommit.hash === modelData.hash
                                ? themeSecondary : themeLine
                            border.width: selectedHistoryCommit
                                && selectedHistoryCommit.hash === modelData.hash ? 2 : 1
                            radius: 6

                            Column {
                                anchors.fill: parent
                                anchors.margins: 12
                                spacing: 4

                                Text {
                                    text: "●  " + (commitTitle(modelData.message) || "Saved version")
                                    font.bold: true
                                    elide: Text.ElideRight
                                    width: parent.width
                                }
                                Text {
                                    text: formatDate(modelData.createdAt)
                                          + (modelData.author && modelData.author.username
                                             ? "  ·  " + modelData.author.username : "")
                                    color: themeInk2
                                    font.pixelSize: 11
                                    elide: Text.ElideRight
                                    width: parent.width
                                }
                            }

                            MouseArea {
                                anchors.fill: parent
                                onClicked: selectedHistoryCommit = modelData
                            }
                        }
                    }

                    Button {
                        text: historyLoading ? "Loading..." : "Load More"
                        width: parent.width
                        enabled: !historyLoading && historyCursor !== ""
                        visible: historyCursor !== ""
                        onClicked: loadBranchHistory(currentBranch, historyCursor)
                    }

                    Text {
                        visible: !historyLoading && historyError === "" && historyCommits.length === 0
                        text: "No saved versions on " + displayBranch(currentBranch) + " yet."
                        color: themeInk2
                    }

                    Button {
                        text: "Open This Version"
                        width: parent.width
                        height: 45
                        enabled: !pullBusy && selectedHistoryCommit !== null
                        onClicked: {
                            // Same unsaved-changes check as switching branches.
                            var hash = selectedHistoryCommit.hash
                            var branch = currentBranch
                            requestBranchSwitch(branch, function() { pullCommit(hash, branch) }, true)
                        }
                    }

                    Text {
                        visible: pullBusy && pullStatus !== ""
                        text: pullStatus
                        color: themeInk2
                        wrapMode: Text.WordWrap
                        width: parent.width
                    }
                }
            }

            // BRANCH SCREEN
            Flickable {
                id: branchesScroll
                visible: currentScreen === "branches"
                anchors.fill: parent
                contentWidth: width
                contentHeight: branchesScrollColumn.implicitHeight + 40
                clip: true
                boundsBehavior: Flickable.StopAtBounds
                ScrollBar.vertical: ScrollBar {}
                onVisibleChanged: if (visible) contentY = 0

                Column {
                    id: branchesScrollColumn
                    x: 20
                    y: 20
                    width: branchesScroll.width - 40
                    onVisibleChanged: if (visible) {
                        createBranchFormOpen = false
                        createBranchError = ""
                        createBranchInfo = ""
                        confirmArchiveBranch = ""
                        loadProjectBranches()
                    }

                    spacing: 10

                    Button {
                        id: branchesBackButton
                        text: "‹  Back"
                        flat: true

                        contentItem: Text {
                            text: branchesBackButton.text
                            font: branchesBackButton.font
                            color: (branchesBackButton.hovered || branchesBackButton.down) ? "#ffffff" : themeSecondary
                            horizontalAlignment: Text.AlignHCenter
                            verticalAlignment: Text.AlignVCenter
                        }

                        onClicked: {
                            currentScreen = "home"
                        }
                    }

                    Text {
                        text: "Switch Draft"
                        font.pixelSize: 22
                        font.bold: true
                    }

                    Button {
                        text: "↻ Refresh"
                        width: parent.width
                        height: 38
                        enabled: !branchesLoading
                        onClicked: loadProjectBranches()
                    }

                    Button {
                        visible: canCreateBranch()
                        text: createBranchFormOpen ? "Cancel new draft" : "＋ New draft"
                        width: parent.width
                        height: 38
                        enabled: !createBranchBusy
                        onClicked: {
                            createBranchFormOpen = !createBranchFormOpen
                            createBranchError = ""
                            createBranchInfo = ""
                            if (createBranchFormOpen) {
                                newBranchNameField.text = ""
                                newBranchNameField.forceActiveFocus()
                            }
                        }
                    }

                    Rectangle {
                        visible: createBranchFormOpen
                        width: parent.width
                        height: createBranchForm.implicitHeight + 24
                        color: themeSurface2
                        border.color: themeLine
                        radius: 6

                        Column {
                            id: createBranchForm
                            anchors.fill: parent
                            anchors.margins: 12
                            spacing: 6

                            Text {
                                text: "Draft name"
                                font.bold: true
                            }

                            TextField {
                                id: newBranchNameField
                                width: parent.width
                                placeholderText: "e.g. brass-arrangement or verse-2"
                                enabled: !createBranchBusy
                                onAccepted: createBranch(text,
                                    branchStartCombo.model[branchStartCombo.currentIndex])
                            }

                            Text {
                                text: "Start from"
                                font.bold: true
                            }

                            ComboBox {

                                palette.button: "#ffffff"

                                palette.buttonText: themeInk
                                id: branchStartCombo
                                width: parent.width
                                model: createBranchFormOpen ? branchStartOptions() : []
                                textRole: "label"
                                enabled: !createBranchBusy && count > 0
                            }

                            Text {
                                visible: branchStartCombo.count === 0
                                text: "No saved versions yet. Save your score first, then create a draft."
                                color: themeInk2
                                font.pixelSize: 11
                                wrapMode: Text.WordWrap
                                width: parent.width
                            }

                            Button {
                                text: createBranchBusy ? "Creating..." : "Create draft"
                                width: parent.width
                                height: 36
                                enabled: !createBranchBusy && branchStartCombo.count > 0
                                         && newBranchNameField.text.trim() !== ""
                                onClicked: createBranch(newBranchNameField.text,
                                    branchStartCombo.model[branchStartCombo.currentIndex])
                            }
                        }
                    }

                    Text {
                        visible: createBranchError !== ""
                        text: createBranchError
                        color: themeDel
                        wrapMode: Text.WordWrap
                        width: parent.width
                    }

                    Text {
                        visible: createBranchInfo !== ""
                        text: createBranchInfo
                        color: themeAdd
                        wrapMode: Text.WordWrap
                        width: parent.width
                    }

                    Text {
                        visible: branchesError !== ""
                        text: branchesError
                        color: themeDel
                        wrapMode: Text.WordWrap
                        width: parent.width
                    }

                    Text {
                        visible: branchesLoading
                        text: "Loading drafts..."
                        color: themeInk2
                    }

                    Text {
                        visible: pullStatus !== ""
                        text: pullStatus
                        color: pullStatus.indexOf("Pulled ") === 0 ? themeAdd : themeInk2
                        wrapMode: Text.WordWrap
                        width: parent.width
                    }

                    CheckBox {
                        visible: canArchiveBranches()
                        text: "Show archived drafts"
                        checked: showArchivedBranches
                        onToggled: {
                            showArchivedBranches = checked
                            confirmArchiveBranch = ""
                            loadProjectBranches()
                        }
                    }

                    ListView {
                        id: branchesList
                        width: parent.width
                        height: createBranchFormOpen ? 170 : 340
                        clip: true
                        spacing: 8
                        model: projectBranches

                        delegate: Rectangle {
                            id: branchRow
                            property bool removable: canArchiveBranches()
                                                     && modelData.name !== currentProjectDefaultBranch
                            property bool confirming: confirmArchiveBranch === modelData.name
                            width: branchesList.width
                            height: confirming ? 100 : 65
                            color: modelData.archived ? themeSurface2 : "white"
                            border.color: modelData.name === currentBranch
                                ? themeSecondary : themeLine
                            radius: 6

                            Text {
                                anchors.left: parent.left
                                anchors.top: parent.top
                                anchors.right: branchRowAction.left
                                anchors.margins: 12
                                text: "⑂  " + displayBranch(modelData.name)
                                      + (modelData.archived ? "  (archived)" : "") + "\n\n"
                                      + (modelData.headMessage
                                         ? commitTitle(modelData.headMessage)
                                         : (modelData.headHash ? "Saved version available" : "No saved versions yet"))
                                      + (hasStash(modelData.name) ? "   ·   unfinished work saved" : "")
                                color: modelData.archived ? themeInk2 : themeInk
                                elide: Text.ElideRight
                                font.pixelSize: 12
                            }

                            // Opens the branch. Sits under the button so the button gets its clicks.
                            MouseArea {
                                anchors.fill: parent
                                enabled: !pullBusy && !modelData.archived && !branchRow.confirming
                                onClicked: openBranchCommit(modelData.name)
                            }

                            Button {
                                id: branchRowAction
                                visible: branchRow.removable && !branchRow.confirming
                                anchors.right: parent.right
                                anchors.top: parent.top
                                anchors.margins: 12
                                height: 30
                                text: branchActionBusy === modelData.name ? "..."
                                      : (modelData.archived ? "Restore" : "Remove")
                                enabled: branchActionBusy === ""
                                onClicked: {
                                    if (modelData.archived)
                                        setBranchArchived(modelData.name, false)
                                    else
                                        confirmArchiveBranch = modelData.name
                                }
                            }

                            Row {
                                visible: branchRow.confirming
                                anchors.left: parent.left
                                anchors.bottom: parent.bottom
                                anchors.margins: 10
                                spacing: 8

                                Text {
                                    text: "Archive this draft?"
                                    color: themeDel
                                    font.pixelSize: 12
                                    anchors.verticalCenter: parent.verticalCenter
                                }

                                Button {
                                    text: "Remove"
                                    height: 30
                                    enabled: branchActionBusy === ""
                                    onClicked: setBranchArchived(modelData.name, true)
                                }

                                Button {
                                    palette.buttonText: (hovered || down) ? "#ffffff" : themeSecondary
                                    text: "Cancel"
                                    height: 30
                                    flat: true
                                    onClicked: confirmArchiveBranch = ""
                                }
                            }
                        }
                    }
                }
            }

            // PULL REQUESTS SCREEN
            Flickable {
                id: pullsScroll
                visible: currentScreen === "pulls"
                anchors.fill: parent
                contentWidth: width
                contentHeight: pullsScrollColumn.implicitHeight + 40
                clip: true
                boundsBehavior: Flickable.StopAtBounds
                ScrollBar.vertical: ScrollBar {}
                onVisibleChanged: if (visible) contentY = 0

                Column {
                    id: pullsScrollColumn
                    x: 20
                    y: 20
                    width: pullsScroll.width - 40
                    onVisibleChanged: if (visible) {
                        createPullFormOpen = false
                        createPullError = ""
                        loadProjectBranches()
                        loadPullRequests()
                    }

                    spacing: 10

                    Button {
                        id: pullsBackButton
                        text: "‹  Back"
                        flat: true
                        contentItem: Text {
                            text: pullsBackButton.text
                            font: pullsBackButton.font
                            color: (pullsBackButton.hovered || pullsBackButton.down) ? "#ffffff" : themeSecondary
                            horizontalAlignment: Text.AlignHCenter
                            verticalAlignment: Text.AlignVCenter
                        }
                        onClicked: currentScreen = "home"
                    }

                    Text {
                        text: "Merge Proposals"
                        font.pixelSize: 22
                        font.bold: true
                    }

                    Row {
                        width: parent.width
                        spacing: 8

                        ComboBox {

                            palette.button: "#ffffff"

                            palette.buttonText: themeInk
                            id: pullsFilterCombo
                            width: parent.width - pullsRefreshButton.width - parent.spacing
                            model: [
                                { value: "open", label: "Open" },
                                { value: "merged", label: "Combined" },
                                { value: "closed", label: "Closed" },
                                { value: "all", label: "All" }
                            ]
                            textRole: "label"
                            currentIndex: Math.max(0, ["open", "merged", "closed", "all"].indexOf(pullsFilter))
                            onActivated: {
                                pullsFilter = model[index].value
                                loadPullRequests()
                            }
                        }

                        Button {
                            id: pullsRefreshButton
                            text: "↻"
                            width: 44
                            enabled: !pullsLoading
                            onClicked: loadPullRequests()
                        }
                    }

                    Button {
                        visible: canEditPulls()
                        text: createPullFormOpen ? "Cancel new proposal" : "＋ New proposal"
                        width: parent.width
                        height: 38
                        enabled: !createPullBusy
                        onClicked: {
                            createPullFormOpen = !createPullFormOpen
                            createPullError = ""
                            if (createPullFormOpen) {
                                newPullTitleField.text = ""
                                newPullDescriptionField.text = ""
                                var names = branchNameList()
                                var mainIndex = names.indexOf("main")
                                pullTargetCombo.currentIndex = mainIndex >= 0 ? mainIndex : 0
                                var sourceIndex = names.indexOf(currentBranch)
                                if (sourceIndex < 0 || sourceIndex === pullTargetCombo.currentIndex)
                                    sourceIndex = names.length > 1
                                        ? (pullTargetCombo.currentIndex === 0 ? 1 : 0) : 0
                                pullSourceCombo.currentIndex = sourceIndex
                                newPullTitleField.forceActiveFocus()
                            }
                        }
                    }

                    Rectangle {
                        visible: createPullFormOpen
                        width: parent.width
                        height: createPullForm.implicitHeight + 24
                        color: themeSurface2
                        border.color: themeLine
                        radius: 6

                        Column {
                            id: createPullForm
                            anchors.fill: parent
                            anchors.margins: 12
                            spacing: 6

                            TextField {
                                id: newPullTitleField
                                width: parent.width
                                placeholderText: "Title, e.g. New voicing for the chorus"
                                enabled: !createPullBusy
                            }

                            TextArea {
                                id: newPullDescriptionField
                                width: parent.width
                                height: 54
                                placeholderText: "Description (optional)"
                                wrapMode: TextEdit.Wrap
                                enabled: !createPullBusy
                            }

                            Text {
                                text: "Combine changes from"
                                font.bold: true
                            }

                            ComboBox {

                                palette.button: "#ffffff"

                                palette.buttonText: themeInk
                                id: pullSourceCombo
                                width: parent.width
                                model: branchNameList()
                                enabled: !createPullBusy
                            }

                            Text {
                                text: "into"
                                font.bold: true
                            }

                            ComboBox {

                                palette.button: "#ffffff"

                                palette.buttonText: themeInk
                                id: pullTargetCombo
                                width: parent.width
                                model: branchNameList()
                                enabled: !createPullBusy
                            }

                            Text {
                                visible: projectBranches.length < 2
                                text: "You need at least two drafts. Create one on the Switch Draft screen first."
                                color: themeInk2
                                font.pixelSize: 11
                                wrapMode: Text.WordWrap
                                width: parent.width
                            }

                            Button {
                                text: createPullBusy ? "Opening..." : "Create proposal"
                                width: parent.width
                                height: 36
                                enabled: !createPullBusy && projectBranches.length >= 2
                                         && newPullTitleField.text.trim() !== ""
                                onClicked: createPullRequest(newPullTitleField.text,
                                                             newPullDescriptionField.text,
                                                             pullSourceCombo.currentText,
                                                             pullTargetCombo.currentText)
                            }
                        }
                    }

                    Text {
                        visible: createPullError !== ""
                        text: createPullError
                        color: themeDel
                        wrapMode: Text.WordWrap
                        width: parent.width
                    }

                    Text {
                        visible: pullsError !== ""
                        text: pullsError
                        color: themeDel
                        wrapMode: Text.WordWrap
                        width: parent.width
                    }

                    Text {
                        visible: pullsLoading
                        text: "Loading merge proposals..."
                        color: themeInk2
                    }

                    Text {
                        visible: !pullsLoading && pullsError === "" && pullsList.length === 0
                        text: pullsFilter === "all" ? "No merge proposals yet."
                                                    : "No " + displayPullStatus(pullsFilter).toLowerCase() + " proposals."
                        color: themeInk2
                    }

                    ListView {
                        id: pullsListView
                        width: parent.width
                        height: createPullFormOpen ? 120 : 360
                        clip: true
                        spacing: 8
                        model: pullsList
                        ScrollBar.vertical: ScrollBar {}

                        delegate: Rectangle {
                            width: pullsListView.width
                            height: pullCardText.implicitHeight + 24
                            color: pullCardArea.containsMouse ? themeSurface2 : "white"
                            border.color: themeLine
                            radius: 6

                            Text {
                                id: pullCardText
                                anchors.left: parent.left
                                anchors.right: parent.right
                                anchors.top: parent.top
                                anchors.margins: 12
                                wrapMode: Text.WordWrap
                                textFormat: Text.PlainText
                                font.pixelSize: 12
                                text: "#" + modelData.number + "  " + modelData.title + "\n"
                                      + displayBranch(modelData.source) + "  →  "
                                      + displayBranch(modelData.target)
                                      + "   ·   " + displayPullStatus(modelData.status)
                                      + (modelData.author ? "   ·   " + modelData.author.username : "")
                            }

                            MouseArea {
                                id: pullCardArea
                                anchors.fill: parent
                                hoverEnabled: true
                                cursorShape: Qt.PointingHandCursor
                                onClicked: openPullDetail(modelData.number)
                            }
                        }
                    }
                }
            }

            // PULL REQUEST DETAIL SCREEN
            Item {
                visible: currentScreen === "pullDetail"
                anchors.fill: parent
                anchors.margins: 20

                Flickable {
                    id: pullDetailFlick
                    anchors.fill: parent
                    contentWidth: width
                    contentHeight: pullDetailColumn.implicitHeight
                    clip: true
                    ScrollBar.vertical: ScrollBar {}

                    Column {
                        id: pullDetailColumn
                        width: pullDetailFlick.width - 12
                        spacing: 10

                        Row {
                            width: parent.width

                            Button {
                                id: pullDetailBackButton
                                text: "‹  Proposals"
                                flat: true
                                contentItem: Text {
                                    text: pullDetailBackButton.text
                                    font: pullDetailBackButton.font
                                    color: (pullDetailBackButton.hovered || pullDetailBackButton.down) ? "#ffffff" : themeSecondary
                                    horizontalAlignment: Text.AlignHCenter
                                    verticalAlignment: Text.AlignVCenter
                                }
                                onClicked: currentScreen = "pulls"
                            }

                            Item {
                                width: parent.width - pullDetailBackButton.width
                                       - pullDetailRefresh.width
                                height: 1
                            }

                            Button {
                                id: pullDetailRefresh
                                text: "↻"
                                width: 44
                                enabled: !pullDetailLoading && !pullChangesLoading
                                onClicked: {
                                    loadPullDetail(currentPullNumber)
                                    loadPullChanges(currentPullNumber)
                                }
                            }
                        }

                        Text {
                            visible: pullDetailLoading && !currentPull
                            text: "Loading proposal..."
                            color: themeInk2
                        }

                        Text {
                            visible: pullDetailError !== ""
                            text: pullDetailError
                            color: themeDel
                            wrapMode: Text.WordWrap
                            width: parent.width
                        }

                        Text {
                            visible: !!currentPull
                            width: parent.width
                            wrapMode: Text.WordWrap
                            textFormat: Text.PlainText
                            font.pixelSize: 18
                            font.bold: true
                            text: currentPull ? "#" + currentPull.number + "  " + currentPull.title : ""
                        }

                        Text {
                            visible: !!currentPull
                            width: parent.width
                            wrapMode: Text.WordWrap
                            textFormat: Text.PlainText
                            font.pixelSize: 12
                            color: themeInk2
                            text: !currentPull ? "" :
                                  displayBranch(currentPull.source) + "  →  "
                                  + displayBranch(currentPull.target)
                                  + (currentPull.author ? "   ·   opened by "
                                     + currentPull.author.username : "")
                                  + "   ·   " + formatDate(currentPull.createdAt)
                        }

                        Rectangle {
                            visible: !!currentPull
                            width: pullStateLabel.implicitWidth + 16
                            height: 22
                            radius: 11
                            color: currentPull ? pullStateColor(currentPull.status) : "white"

                            Text {
                                id: pullStateLabel
                                anchors.centerIn: parent
                                color: "white"
                                font.pixelSize: 11
                                font.bold: true
                                text: currentPull ? displayPullStatus(currentPull.status) : ""
                            }
                        }

                        Text {
                            visible: !!currentPull && !!currentPull.description
                            width: parent.width
                            wrapMode: Text.WordWrap
                            textFormat: Text.PlainText
                            font.pixelSize: 12
                            text: currentPull && currentPull.description ? currentPull.description : ""
                        }

                        Text {
                            visible: !!currentPull && currentPull.status === "merged"
                            width: parent.width
                            wrapMode: Text.WordWrap
                            font.pixelSize: 12
                            color: "#8250df"
                            text: !currentPull || currentPull.status !== "merged" ? "" :
                                  "Combined" + (currentPull.mergedBy ? " by "
                                  + currentPull.mergedBy.username : "")
                                  + (currentPull.mergedAt ? " on " + formatDate(currentPull.mergedAt) : "")
                        }

                        // ACTIONS
                        Button {
                            visible: !!currentPull && currentPull.status === "open" && canEditPulls()
                            width: parent.width
                            height: 40
                            text: mergeBusy ? "Combining..." : "Combine drafts"
                            enabled: !mergeBusy && !pullUpdateBusy
                                     && !!currentPull && !!currentPull.source && !!currentPull.target
                            onClicked: mergePullRequest(currentPullNumber)
                        }

                        Button {
                            visible: !!currentPull && currentPull.status === "merged"
                                     && !!currentPull.mergeCommitHash && !!currentPull.target
                            width: parent.width
                            height: 40
                            text: pullBusy ? "Opening..." : "Open combined score  →"
                            enabled: !pullBusy
                            onClicked: {
                                var mergedHash = currentPull.mergeCommitHash
                                var target = currentPull.target
                                requestBranchSwitch(target, function() { pullCommit(mergedHash, target) })
                            }
                        }

                        Text {
                            visible: pullStatus !== "" && !!currentPull
                                     && currentPull.status === "merged"
                            text: pullStatus
                            color: themeInk2
                            wrapMode: Text.WordWrap
                            width: parent.width
                            font.pixelSize: 11
                        }

                        Button {
                            palette.buttonText: (hovered || down) ? "#ffffff" : themeSecondary
                            visible: !!currentPull && currentPull.status !== "merged" && canEditPulls()
                            width: parent.width
                            height: 36
                            flat: true
                            text: pullUpdateBusy ? "..."
                                  : (currentPull && currentPull.status === "open"
                                     ? "Close proposal" : "Reopen proposal")
                            enabled: !pullUpdateBusy && !mergeBusy
                            onClicked: setPullStatus(currentPullNumber,
                                currentPull.status === "open" ? "closed" : "open")
                        }

                        // MERGE RESULT
                        Rectangle {
                            visible: mergeStatus !== ""
                            width: parent.width
                            height: pullMergeStatusText.implicitHeight + 20
                            radius: 6
                            color: mergeConflicts.length > 0 ? themeConfBg : themePrimaryTint
                            border.color: mergeConflicts.length > 0 ? themeConf : themePrimary

                            Text {
                                id: pullMergeStatusText
                                anchors.left: parent.left
                                anchors.right: parent.right
                                anchors.top: parent.top
                                anchors.margins: 10
                                wrapMode: Text.WordWrap
                                font.pixelSize: 12
                                color: mergeConflicts.length > 0 ? themeConf : themeInk
                                text: mergeStatus
                            }
                        }

                        // CONFLICTS
                        Text {
                            visible: mergeConflicts.length > 0
                            text: "Overlapping Edits (" + mergeConflicts.length + ")"
                            font.bold: true
                            font.pixelSize: 15
                        }

                        Repeater {
                            model: mergeConflicts

                            // One conflict: what each branch did, then a button per branch.
                            // "ours" = the target branch (e.g. main), "theirs" = the source.
                            delegate: Rectangle {
                                id: conflictCard
                                // Kept as a property: the inner Repeater has its own modelData.
                                property string conflictKey: modelData.key || ""
                                property string choice: conflictChoices[modelData.key] || ""
                                property bool canChoose: !!modelData.key && !!currentPull
                                                         && currentPull.status === "open" && canEditPulls()
                                width: pullDetailColumn.width
                                height: conflictCardColumn.implicitHeight + 20
                                radius: 6
                                color: "white"
                                border.color: choice !== "" ? themeAdd : themeConf
                                border.width: choice !== "" ? 2 : 1

                                Column {
                                    id: conflictCardColumn
                                    anchors.left: parent.left
                                    anchors.right: parent.right
                                    anchors.top: parent.top
                                    anchors.margins: 10
                                    spacing: 8

                                    Text {
                                        width: parent.width
                                        wrapMode: Text.WordWrap
                                        textFormat: Text.PlainText
                                        font.pixelSize: 12
                                        text: modelData.location + "   [" + displayLayer(modelData.layer) + "]\n"
                                              + modelData.description
                                              + (modelData.ours ? "\n" + displayBranch(currentPull ? currentPull.target : "")
                                                                   + ": " + modelData.ours : "")
                                              + (modelData.theirs ? "\n" + displayBranch(currentPull ? currentPull.source : "")
                                                                     + ": " + modelData.theirs : "")
                                              + (modelData.base ? "\nOriginal (before both): " + modelData.base : "")
                                              + "\n\n" + (modelData.note
                                                          ? "AI note: " + modelData.note
                                                          : "Explanation loading…")
                                    }

                                    Row {
                                        visible: conflictCard.canChoose
                                        width: parent.width
                                        spacing: 8

                                        Repeater {
                                            model: [
                                                { side: "ours",   branch: currentPull ? currentPull.target : "" },
                                                { side: "theirs", branch: currentPull ? currentPull.source : "" }
                                            ]

                                            delegate: Rectangle {
                                                property bool picked: conflictCard.choice === modelData.side
                                                width: (conflictCardColumn.width - 8) / 2
                                                height: 32
                                                radius: 6
                                                color: picked ? themeSecondary
                                                     : (sideArea.containsMouse ? themeSurface2 : "white")
                                                border.color: picked ? themeSecondary : themeLine

                                                Text {
                                                    anchors.fill: parent
                                                    anchors.leftMargin: 6
                                                    anchors.rightMargin: 6
                                                    horizontalAlignment: Text.AlignHCenter
                                                    verticalAlignment: Text.AlignVCenter
                                                    elide: Text.ElideRight
                                                    font.pixelSize: 12
                                                    font.bold: picked
                                                    color: picked ? "white" : themeSecondary
                                                    text: (picked ? "✓ " : "") + "Keep " + displayBranch(modelData.branch)
                                                }

                                                MouseArea {
                                                    id: sideArea
                                                    anchors.fill: parent
                                                    hoverEnabled: true
                                                    enabled: !mergeBusy
                                                    cursorShape: Qt.PointingHandCursor
                                                    onClicked: setConflictChoice(conflictCard.conflictKey,
                                                                                 modelData.side)
                                                }
                                            }
                                        }
                                    }
                                }
                            }
                        }

                        // CHOOSE + MERGE
                        Column {
                            visible: mergeConflicts.length > 0 && !!currentPull
                                     && currentPull.status === "open" && canEditPulls()
                            width: parent.width
                            spacing: 8

                            Text {
                                text: "Quick picks"
                                font.pixelSize: 11
                                font.bold: true
                                color: themeInk2
                            }

                            Row {
                                width: parent.width
                                spacing: 8

                                Button {
                                    width: (parent.width - 8) / 2
                                    height: 34
                                    font.pixelSize: 12
                                    text: "All " + displayBranch(currentPull ? currentPull.target : "")
                                    enabled: !mergeBusy
                                    onClicked: setAllConflictChoices("ours")
                                }

                                Button {
                                    width: (parent.width - 8) / 2
                                    height: 34
                                    font.pixelSize: 12
                                    text: "All " + displayBranch(currentPull ? currentPull.source : "")
                                    enabled: !mergeBusy
                                    onClicked: setAllConflictChoices("theirs")
                                }
                            }

                            Button {
                                width: parent.width
                                height: 40
                                text: mergeBusy ? "Combining..." : "Combine with these choices"
                                enabled: !mergeBusy && !pullUpdateBusy
                                         && chosenConflictCount() === mergeConflicts.length
                                onClicked: mergeWithChoices()
                            }

                            Text {
                                visible: chosenConflictCount() < mergeConflicts.length
                                width: parent.width
                                wrapMode: Text.WordWrap
                                font.pixelSize: 11
                                color: themeInk2
                                text: chosenConflictCount() + " of " + mergeConflicts.length
                                      + " chosen. Pick a version for every overlap to combine."
                            }
                        }

                        // CHANGES (DIFF)
                        Text {
                            text: "Changes"
                            font.bold: true
                            font.pixelSize: 15
                        }

                        // The website shows this diff as sheet music, with highlights and playback.
                        Button {
                            width: parent.width
                            height: 36
                            text: "Open on website  ↗"
                            enabled: currentProjectId !== ""
                            onClicked: Qt.openUrlExternally(projectWebUrl())
                        }

                        Text {
                            width: parent.width
                            wrapMode: Text.WordWrap
                            font.pixelSize: 11
                            color: themeInk2
                            text: "See the changes as sheet music: on the website, open Proposals,"
                                  + " then #" + currentPullNumber + "."
                        }

                        Text {
                            visible: pullChangesLoading
                            text: "Comparing the drafts..."
                            color: themeInk2
                        }

                        Text {
                            visible: pullChangesError !== ""
                            text: pullChangesError
                            color: themeDel
                            wrapMode: Text.WordWrap
                            width: parent.width
                        }

                        Text {
                            visible: !!pullChanges
                            width: parent.width
                            wrapMode: Text.WordWrap
                            textFormat: Text.PlainText
                            font.family: "monospace"
                            font.pixelSize: 11
                            color: themeInk2
                            text: pullChanges ? describeFileChanges(pullChanges.files) : ""
                        }

                        Text {
                            visible: !!pullChanges && pullChanges.score.basis !== "structural_diff"
                            width: parent.width
                            wrapMode: Text.WordWrap
                            font.pixelSize: 12
                            color: themeInk2
                            text: !pullChanges ? "" :
                                  pullChanges.score.basis === "unchanged"
                                  ? "The score itself didn't change."
                                  : "A bar-by-bar comparison isn't available for this proposal right now."
                        }

                        Text {
                            visible: !!pullChanges && pullChanges.score.basis === "structural_diff"
                                     && pullChanges.score.changes.length === 0
                            text: "No notation changes found."
                            color: themeInk2
                            font.pixelSize: 12
                        }

                        Repeater {
                            model: pullChanges && pullChanges.score.basis === "structural_diff"
                                   ? pullChanges.score.changes : []

                            delegate: Rectangle {
                                width: pullDetailColumn.width
                                height: changeText.implicitHeight + 16
                                radius: 6
                                color: "white"
                                border.color: themeLine

                                Text {
                                    id: changeText
                                    anchors.left: parent.left
                                    anchors.right: parent.right
                                    anchors.top: parent.top
                                    anchors.margins: 8
                                    wrapMode: Text.WordWrap
                                    textFormat: Text.PlainText
                                    font.pixelSize: 12
                                    text: describeScoreChange(modelData)
                                }
                            }
                        }

                        Text {
                            visible: !!pullChanges && pullChanges.score.truncated
                            text: "Only the first changes are shown."
                            color: themeInk2
                            font.pixelSize: 11
                        }

                        Item { width: 1; height: 20 }
                    }
                }
            }

            // LIMITED ACCESS
            Flickable {
                id: limitedAccessScroll
                visible: currentScreen === "limitedAccess"
                anchors.fill: parent
                contentWidth: width
                contentHeight: limitedAccessScrollColumn.implicitHeight + 50
                clip: true
                boundsBehavior: Flickable.StopAtBounds
                ScrollBar.vertical: ScrollBar {}
                onVisibleChanged: if (visible) contentY = 0

                Column {
                    id: limitedAccessScrollColumn
                    x: 25
                    y: 25
                    width: limitedAccessScroll.width - 50

                    spacing: 18

                    Button {
                        id: limitedAccessBackButton
                        text: "‹  Back"
                        flat: true

                        contentItem: Text {
                            text: limitedAccessBackButton.text
                            font: limitedAccessBackButton.font
                            color: (limitedAccessBackButton.hovered || limitedAccessBackButton.down) ? "#ffffff" : themeSecondary
                            horizontalAlignment: Text.AlignHCenter
                            verticalAlignment: Text.AlignVCenter
                        }

                        onClicked: {
                            currentScreen = "branches"
                        }
                    }

                    Rectangle {
                        width: parent.width
                        height: 145

                        color: themeConfBg
                        border.color: themeConf
                        radius: 7

                        Column {
                            anchors.fill: parent
                            anchors.margins: 15
                            spacing: 10

                            Text {
                                text: "🔒  Limited Access"
                                font.bold: true
                                font.pixelSize: 16
                            }

                            Text {
                                text: "You don't have direct access to this draft."
                                color: themeInk
                                wrapMode: Text.WordWrap
                                width: parent.width
                            }

                            Text {
                                text: "This draft requires additional\n"
                                      + "permission from the project owner."
                                color: themeInk2
                                font.pixelSize: 11
                            }
                        }
                    }

                    Button {
                        text: "View Version History"

                        width: parent.width
                        height: 45

                        onClicked: {
                            currentScreen = "restrictedCommits"
                        }
                    }
                }
            }

            // RESTRICTED COMMITS
            Flickable {
                id: restrictedCommitsScroll
                visible: currentScreen === "restrictedCommits"
                anchors.fill: parent
                contentWidth: width
                contentHeight: restrictedCommitsScrollColumn.implicitHeight + 40
                clip: true
                boundsBehavior: Flickable.StopAtBounds
                ScrollBar.vertical: ScrollBar {}
                onVisibleChanged: if (visible) contentY = 0

                Column {
                    id: restrictedCommitsScrollColumn
                    x: 20
                    y: 20
                    width: restrictedCommitsScroll.width - 40

                    spacing: 10

                    Button {
                        id: restrictedCommitsBackButton
                        text: "‹  Back"
                        flat: true

                        contentItem: Text {
                            text: restrictedCommitsBackButton.text
                            font: restrictedCommitsBackButton.font
                            color: (restrictedCommitsBackButton.hovered || restrictedCommitsBackButton.down) ? "#ffffff" : themeSecondary
                            horizontalAlignment: Text.AlignHCenter
                            verticalAlignment: Text.AlignVCenter
                        }

                        onClicked: {
                            currentScreen = "limitedAccess"
                        }
                    }

                    Text {
                        text: "Commit Hashes"
                        font.pixelSize: 22
                        font.bold: true
                    }

                    Text {
                        text: "DONTUSETHISBRANCH"
                        color: themeInk2
                    }

                    Rectangle {
                        width: parent.width
                        height: 65

                        color: "white"
                        border.color: themeLine
                        radius: 6

                        Text {
                            anchors.centerIn: parent
                            text: "○  9a8b7c6d     Update"
                            font.pixelSize: 12
                        }
                    }

                    Rectangle {
                        width: parent.width
                        height: 65

                        color: "white"
                        border.color: themeLine
                        radius: 6

                        Text {
                            anchors.centerIn: parent
                            text: "○  6e5d4c3b     WIP changes"
                            font.pixelSize: 12
                        }
                    }

                    Rectangle {
                        width: parent.width
                        height: 65

                        color: "white"
                        border.color: themeLine
                        radius: 6

                        Text {
                            anchors.centerIn: parent
                            text: "○  2d1c0b9a     Experimental"
                            font.pixelSize: 12
                        }
                    }
                }
            }

            // METADATA
            Flickable {
                id: metadataScroll
                visible: currentScreen === "metadata"
                anchors.fill: parent
                contentWidth: width
                contentHeight: metadataScrollColumn.implicitHeight + 50
                clip: true
                boundsBehavior: Flickable.StopAtBounds
                ScrollBar.vertical: ScrollBar {}
                onVisibleChanged: if (visible) contentY = 0

                Column {
                    id: metadataScrollColumn
                    x: 25
                    y: 25
                    width: metadataScroll.width - 50

                    spacing: 12

                    Button {
                        id: metadataBackButton
                        text: "‹  Back"
                        flat: true

                        contentItem: Text {
                            text: metadataBackButton.text
                            font: metadataBackButton.font
                            color: (metadataBackButton.hovered || metadataBackButton.down) ? "#ffffff" : themeSecondary
                            horizontalAlignment: Text.AlignHCenter
                            verticalAlignment: Text.AlignVCenter
                        }

                        onClicked: {
                            currentScreen = "home"
                        }
                    }

                    Text {
                        text: "Version Info"
                        font.pixelSize: 22
                        font.bold: true
                    }

                    Text {
                        text: "Details saved with this score."
                        color: themeInk2
                        font.pixelSize: 12
                    }

                    Rectangle {
                        width: parent.width
                        height: 55
                        color: "white"
                        border.color: themeLine
                        radius: 5

                        Text {
                            anchors.fill: parent
                            anchors.margins: 12
                            text: "Project       " + (currentProjectName !== "" ? currentProjectName : "My First Score")
                            font.pixelSize: 12
                        }
                    }

                    Rectangle {
                        width: parent.width
                        height: 55
                        color: "white"
                        border.color: themeLine
                        radius: 5

                        Text {
                            anchors.fill: parent
                            anchors.margins: 12
                            text: "Draft         " + displayBranch(currentBranch)
                            font.pixelSize: 12
                        }
                    }

                    Rectangle {
                        width: parent.width
                        height: 55
                        color: "white"
                        border.color: themeLine
                        radius: 5

                        Text {
                            anchors.fill: parent
                            anchors.margins: 12
                            text: "Version ID    " + (hasCommit ? commitShortHash : "none yet")
                            font.pixelSize: 12
                        }
                    }

                    Rectangle {
                        width: parent.width
                        height: 55
                        color: "white"
                        border.color: themeLine
                        radius: 5

                        Text {
                            anchors.fill: parent
                            anchors.margins: 12
                            text: "Note          " + (hasCommit ? commitTitle(commitMessage) : "-")
                            font.pixelSize: 12
                        }
                    }
                }
            }

            // CHECKING FOR CHANGES (shown while the score is exported for comparison)
            Rectangle {
                visible: switchCheckBusy && stashPrompt === ""
                anchors.fill: parent
                color: "#66000000"
                z: 99

                MouseArea { anchors.fill: parent }

                Rectangle {
                    anchors.centerIn: parent
                    width: checkingText.implicitWidth + 40
                    height: 50
                    radius: 8
                    color: "white"

                    Text {
                        id: checkingText
                        anchors.centerIn: parent
                        text: "Checking for unsaved changes..."
                        font.pixelSize: 12
                    }
                }
            }

            // STASH PROMPT (shown over any screen during a branch switch)
            Rectangle {
                visible: stashPrompt !== ""
                anchors.fill: parent
                color: "#99000000"
                z: 100

                MouseArea {
                    anchors.fill: parent   // blocks clicks to the screen underneath
                }

                Rectangle {
                    anchors.centerIn: parent
                    width: parent.width - 40
                    height: stashDialog.implicitHeight + 32
                    color: "white"
                    radius: 8

                    Column {
                        id: stashDialog
                        anchors.left: parent.left
                        anchors.right: parent.right
                        anchors.top: parent.top
                        anchors.margins: 16
                        spacing: 10

                        Text {
                            width: parent.width
                            wrapMode: Text.WordWrap
                            font.pixelSize: 16
                            font.bold: true
                            text: stashPrompt === "leave" ? "Save your unfinished work?"
                                  : "Unfinished work on " + displayBranch(stashTargetBranch)
                        }

                        Text {
                            width: parent.width
                            wrapMode: Text.WordWrap
                            textFormat: Text.PlainText
                            font.pixelSize: 12
                            color: themeInk2
                            text: stashPrompt === "leave" && !stashPromptAllowSave
                                  ? "The open score is from " + (scoreProjectName || "another project")
                                    + ". Opening " + currentProjectName + " replaces it. If it has"
                                    + " changes you want to keep, cancel, open that project, and"
                                    + " save them there first."
                                  : stashPrompt === "leave" && stashTargetBranch === stashFromBranch
                                  ? "Before opening the latest version of " + displayBranch(stashTargetBranch)
                                    + ", save your changes as unfinished work on " + displayBranch(stashFromBranch)
                                    + "? It stays on this computer and isn't uploaded. You can"
                                    + " restore it later from the Switch Draft screen."
                                  : stashPrompt === "leave"
                                  ? "Before switching to " + displayBranch(stashTargetBranch)
                                    + ", save the open score as unfinished work on "
                                    + displayBranch(stashFromBranch) + "? It stays on this computer and isn't"
                                    + " uploaded. You can restore it when you come back to "
                                    + displayBranch(stashFromBranch) + "."
                                  : "You saved unfinished work on " + displayBranch(stashTargetBranch)
                                    + (stashTargetInfo && stashTargetInfo.savedAt
                                       ? " on " + formatDate(stashTargetInfo.savedAt) : "")
                                    + ". Restore it, or open this draft's latest version?"
                        }

                        Text {
                            visible: stashError !== ""
                            width: parent.width
                            wrapMode: Text.WordWrap
                            color: themeDel
                            font.pixelSize: 12
                            text: stashError
                        }

                        // LEAVE: save before switching?
                        Button {
                            visible: stashPrompt === "leave" && stashPromptAllowSave
                            width: parent.width
                            height: 38
                            text: stashBusy ? "Saving..."
                                  : (stashTargetBranch === stashFromBranch ? "Save and update" : "Save and switch")
                            enabled: !stashBusy
                            onClicked: stashAndSwitch()
                        }

                        Button {
                            visible: stashPrompt === "leave" && stashTargetBranch !== stashFromBranch
                            width: parent.width
                            height: 36
                            text: "Keep open score & switch to " + displayBranch(stashTargetBranch)
                            enabled: !stashBusy
                            onClicked: switchBranchKeepingOpenScore(stashTargetBranch)
                        }

                        Button {
                            visible: stashPrompt === "leave"
                            width: parent.width
                            height: 36
                            text: !stashPromptAllowSave ? "Open without saving"
                                  : (stashTargetBranch === stashFromBranch ? "Update without saving"
                                                                           : "Switch without saving")
                            enabled: !stashBusy
                            onClicked: continueBranchSwitch()
                        }

                        // RESTORE: the target branch has a stash
                        Button {
                            visible: stashPrompt === "restore"
                            width: parent.width
                            height: 38
                            text: "Restore my work"
                            onClicked: restoreStash()
                        }

                        Button {
                            visible: stashPrompt === "restore"
                            width: parent.width
                            height: 36
                            text: "Open latest version (keep my saved work)"
                            onClicked: openLatestForSwitch()
                        }

                        Button {
                            visible: stashPrompt === "restore"
                            width: parent.width
                            height: 36
                            text: "Delete saved work and open latest"
                            onClicked: discardStashAndOpenLatest()
                        }

                        Button {
                            visible: stashPrompt === "leave"
                            width: parent.width
                            height: 34
                            flat: true
                            // Flat buttons have no blue background, so use blue text (white on hover).
                            palette.buttonText: (hovered || down) ? "#ffffff" : themeSecondary
                            text: "Cancel"
                            enabled: !stashBusy
                            onClicked: cancelBranchSwitch()
                        }
                    }
                }
            }
        }
    }
}
