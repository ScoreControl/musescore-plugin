import QtQuick 2.15
import QtQuick.Controls 2.15
import QtQuick.Layouts 1.15
import MuseScore 3.0

MuseScore {
    menuPath: "Plugins.GitHub"
    description: "GitHub-style version control for MuseScore"
    version: "0.1"
    pluginType: "dock"

    width: 430
    height: 650

    property string currentScreen: "login"

    // Supabase password login uses the public project URL and publishable key.
    // Never put a secret/service-role key or database URL in this plugin.
    property string supabaseUrl: "https://hlvcdocdmfpdpoigjetx.supabase.co"
    property string supabaseKey: "sb_publishable_xBs_9larGHI3HrkvuRS_Jg_25kMH8M2"

    // ------------------------------------------------------------------
    // SCORECONTROL BACKEND
    // Project operations go through the backend. Password login uses Supabase
    // Auth directly; the plugin never writes to the database.
    // ------------------------------------------------------------------
    property string apiBase: "http://localhost:3000/api"
    // The backend checks the Origin on state-changing requests.
    property string apiOrigin: "http://localhost:3000"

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

    // PROJECT MEMBERS
    property var projectMembers: []
    property bool membersLoading: false
    property bool membersBusy: false
    property string membersError: ""
    property string membersInfo: ""

    // ------------------------------------------------------------------
    // Identity and Supabase tokens are kept in memory; project requests use the API cookie.
    // ------------------------------------------------------------------
    property bool authBusy: false
    property string authError: ""
    property string authInfo: ""
    // Shown on the login button while checking the session and loading projects.
    property string authStage: ""
    property string accessToken: ""
    property string refreshToken: ""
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

    // Request to our backend. Its HttpOnly session cookie is sent with later
    // requests. callback(httpStatus, parsedJsonBody).
    function apiRequest(method, path, payload, callback) {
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
        xhr.open(method, apiBase + path)
        xhr.setRequestHeader("Content-Type", "application/json")
        xhr.setRequestHeader("X-Client", "scorecontrol-plugin/0.1.0")
        if (apiOrigin !== "")
            xhr.setRequestHeader("Origin", apiOrigin)
        xhr.send(payload ? JSON.stringify(payload) : null)
    }

    // Backend errors look like { error: { code, message, fields? } }.
    function apiErrorText(status, body) {
        if (status === 0)
            return "Could not reach the ScoreControl server. Is the backend running?"
        var e = body.error
        if (e) {
            if (e.code === "UNAUTHENTICATED" || e.code === "TOKEN_EXPIRED")
                return "Your session with the ScoreControl server ended. Log out and log in again."
            if (e.code === "INTERNAL_ERROR")
                return "The server had a problem (request " + (e.requestId || "?") + "). Try again, or check the backend terminal."
            var text = e.message || e.code
            if (e.fields)
                text += " " + JSON.stringify(e.fields)
            return text
        }
        return "Something went wrong (HTTP " + status + ")."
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
        apiRequest("POST", "/auth/login", { identifier: email, password: password },
            function(status, body) {
                backendLoggedIn = (status === 200)
                callback(backendLoggedIn,
                         backendLoggedIn ? "" : apiErrorText(status, body))
            })
    }

    // Keep password login in the same order as main: Supabase first, then the
    // ScoreControl cookie session, then the project list.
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
        if (slug !== "")
            payload.slug = slug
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

    // GET /api/projects/:id/members. The API remains authoritative for access.
    function loadProjectMembers() {
        if (currentProjectId === "" || !backendLoggedIn) {
            membersError = "Not connected to the ScoreControl server. Log out and log in again."
            return
        }
        membersLoading = true
        membersError = ""
        projectMembers = []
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
            membersError = "Only project owners and admins can add members."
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

    // The "metadata" JSON part for POST /api/projects/:id/commits (API contract, section 7).
    // The request also needs the score file itself as a multipart part named by "field".
    // TODO when the backend commit route exists: export the score to MusicXML, send it
    // with this metadata, then clear firstCommitMessage and call loadCurrentCommit().
    function buildCommitMetadata(message, parentHash, scorePath) {
        return {
            branch: currentBranch,
            parentHash: parentHash !== "" ? parentHash : null,   // null for the first commit
            message: message,
            newBranch: null,
            files: [ { field: "f0", path: scorePath, format: "MUSICXML", role: "primary" } ]
        }
    }

    // Message for the next commit: the one typed on Create Project if this
    // branch has no commits yet, otherwise whatever the user types.
    function nextCommitMessage(typed) {
        typed = (typed || "").trim()
        if (typed !== "")
            return typed
        return hasCommit ? "" : firstCommitMessage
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
        commitLoading = true
        commitError = ""
        var path = "/projects/" + currentProjectId + "/branches/"
                 + encodeURIComponent(currentBranch) + "/commits?limit=1"
        apiRequest("GET", path, null, function(status, body) {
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
        authRequest("/auth/v1/token?grant_type=password",
            { email: email, password: password }, "",
            function(status, body) {
                authBusy = false
                if (status !== 200 || !body.access_token) {
                    authError = errorText(status, body)
                    return
                }
                clearForms()
                startSession(body)
                routeAfterSignIn(email, password)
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
        if (backendLoggedIn) {
            apiRequest("POST", "/auth/logout", {}, function(status, body) {
                if (status < 200 || status >= 300)
                    authInfo = "Signed out here, but the server could not end the session: "
                               + apiErrorText(status, body)
            })
        }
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
        firstCommitMessage = ""
        currentUserId = ""
        projectMembers = []
        membersLoading = false
        membersBusy = false
        membersError = ""
        membersInfo = ""
        clearCommit()
        clearForms()
        resetCreateProjectForm()
        currentScreen = "login"
        if (token !== "")
            authRequest("/auth/v1/logout", {}, token, function(status, body) {})
    }

    Rectangle {
        anchors.fill: parent
        color: "#f6f8fa"

        // HEADER
        Rectangle {
            id: header
            width: parent.width
            height: 55
            color: "#24292f"

            Row {
                anchors.fill: parent
                anchors.leftMargin: 15
                spacing: 10

                Text {
                    anchors.verticalCenter: parent.verticalCenter
                    text: "●"
                    color: "white"
                    font.pixelSize: 18
                }

                Text {
                    anchors.verticalCenter: parent.verticalCenter
                    text: "MuseScore GitHub"
                    color: "white"
                    font.pixelSize: 15
                    font.bold: true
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
                width: parent.width - 60
                spacing: 14

                Text {
                    text: "◉"
                    font.pixelSize: 60
                    anchors.horizontalCenter: parent.horizontalCenter
                }

                Text {
                    text: "Connect Your Account"
                    font.pixelSize: 22
                    font.bold: true
                    color: "#24292f"
                    anchors.horizontalCenter: parent.horizontalCenter
                }

                Text {
                    text: "Log in to save and manage\n"
                          + "your scores with MuseScore."
                    horizontalAlignment: Text.AlignHCenter
                    color: "#57606a"
                    font.pixelSize: 13
                    width: parent.width
                }

                TextField {
                    id: loginEmailField
                    width: parent.width
                    height: 42
                    placeholderText: "Email"
                    inputMethodHints: Qt.ImhEmailCharactersOnly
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
                    color: "#cf222e"
                    font.pixelSize: 12
                    wrapMode: Text.WordWrap
                    width: parent.width
                }
                Text {
                    visible: authInfo !== ""
                    text: authInfo
                    color: "#1a7f37"
                    font.pixelSize: 12
                    wrapMode: Text.WordWrap
                    width: parent.width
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
                        color: forgotPasswordButton.hovered ? "#0550ae" : "#0969da"
                        horizontalAlignment: Text.AlignHCenter
                        verticalAlignment: Text.AlignVCenter
                    }

                    onClicked: requestPasswordReset(loginEmailField.text.trim())
                }

                Button {
                    text: authBusy ? (authStage !== "" ? authStage : "Logging in...") : "Log in"

                    width: parent.width
                    height: 45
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
                        color: createAccountButton.hovered ? "#0550ae" : "#0969da"
                        horizontalAlignment: Text.AlignHCenter
                        verticalAlignment: Text.AlignVCenter
                    }

                    onClicked: {
                        authError = ""
                        authInfo = ""
                        currentScreen = "signup"
                    }
                }

                Text {
                    text: "Why do I need to log in?"
                    color: "#0969da"
                    font.pixelSize: 12
                    anchors.horizontalCenter: parent.horizontalCenter
                }
            }

            // SIGN UP SCREEN
            Column {
                visible: currentScreen === "signup"

                anchors.centerIn: parent
                width: parent.width - 60
                spacing: 14

                Text {
                    text: "Create an Account"
                    font.pixelSize: 22
                    font.bold: true
                    color: "#24292f"
                    anchors.horizontalCenter: parent.horizontalCenter
                }

                Text {
                    text: "Sign up to start saving versions of\n"
                          + "your scores."
                    horizontalAlignment: Text.AlignHCenter
                    color: "#57606a"
                    font.pixelSize: 13
                    width: parent.width
                }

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
                    color: "#cf222e"
                    font.pixelSize: 12
                    wrapMode: Text.WordWrap
                    width: parent.width
                }

                Button {
                    text: authBusy ? (authStage !== "" ? authStage : "Creating account...") : "Create account"

                    width: parent.width
                    height: 45
                    enabled: !authBusy

                    onClicked: signUp(signupUsernameField.text.trim(),
                                      signupEmailField.text.trim(),
                                      signupPasswordField.text,
                                      signupConfirmField.text)
                }

                Button {
                    id: backToLoginButton
                    text: "‹  Back to log in"
                    flat: true
                    width: parent.width
                    enabled: !authBusy

                    contentItem: Text {
                        text: backToLoginButton.text
                        font: backToLoginButton.font
                        color: backToLoginButton.hovered ? "#0550ae" : "#0969da"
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
                        color: "#24292f"
                    }

                    Text {
                        text: projectsLoading ? "Loading..." : "↻ Refresh"
                        color: "#0969da"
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
                    color: "#57606a"
                    font.pixelSize: 12
                }

                // Error + retry
                Rectangle {
                    Layout.fillWidth: true
                    visible: projectsError !== ""
                    implicitHeight: dashboardErrorCol.implicitHeight + 24
                    color: "#ffebe9"
                    border.color: "#ff8182"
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
                            color: "#cf222e"
                            font.pixelSize: 12
                            wrapMode: Text.WordWrap
                            width: parent.width
                        }

                        Text {
                            text: "Retry"
                            color: "#0969da"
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
                    color: "#57606a"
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
                        color: projectCardArea.containsMouse ? "#f6f8fa" : "white"
                        border.color: modelData.id === currentProjectId ? "#0969da" : "#d0d7de"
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
                                    color: "#0969da"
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
                                    border.color: "#d0d7de"

                                    Text {
                                        id: roleText
                                        anchors.centerIn: parent
                                        text: String(modelData.role || "").toLowerCase()
                                        font.pixelSize: 10
                                        color: "#57606a"
                                    }
                                }
                            }

                            Text {
                                visible: !!modelData.description
                                text: modelData.description || ""
                                color: "#57606a"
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
                                color: "#57606a"
                                font.pixelSize: 11
                                elide: Text.ElideRight
                                width: parent.width
                            }

                            Text {
                                visible: projectCreatedAt(modelData) > 0
                                text: "Created " + formatDate(modelData.createdAt || modelData.created_at)
                                color: "#8c959f"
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
                        color: dashboardLogOutButton.hovered ? "#0550ae" : "#0969da"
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
                            color: createProjectBackButton.hovered ? "#0550ae" : "#0969da"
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
                        color: "#24292f"
                    }

                    Text {
                        text: userProjects.length > 0
                              ? "Start a new project for this score."
                              : "You don't have a project yet.\n"
                                + "Would you like to create one for this score?"
                        color: "#57606a"
                        font.pixelSize: 13
                    }

                    Text {
                        text: "Project name"
                        font.bold: true
                        color: "#24292f"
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
                        color: "#24292f"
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
                        color: "#24292f"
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
                        text: "Commit message"
                        font.bold: true
                        color: "#24292f"
                    }

                    TextField {
                        id: commitMessageField

                        width: parent.width
                        height: 42

                        text: "Initial commit from MuseScore"
                        placeholderText: "Commit message"
                        enabled: !projectBusy
                    }

                    Text {
                        text: "Saved for later; project creation starts with an empty main branch."
                        color: "#57606a"
                        font.pixelSize: 11
                        wrapMode: Text.WordWrap
                        width: parent.width
                    }

                    Text {
                        visible: projectError !== ""
                        text: projectError
                        color: "#cf222e"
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
                        text: "This creates the project with a main branch."
                        color: "#57606a"
                        font.pixelSize: 11
                        horizontalAlignment: Text.AlignHCenter
                        width: parent.width
                    }
                }
            }

            // HOME SCREEN
            Column {
                visible: currentScreen === "home"
                // Fetch the real commit every time Home opens.
                onVisibleChanged: if (visible) loadCurrentCommit()

                anchors.fill: parent
                anchors.margins: 20
                spacing: 12

                Text {
                    text: "‹  All projects"
                    color: allProjectsArea.containsMouse ? "#0550ae" : "#0969da"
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
                    color: "#24292f"
                }

                Text {
                    text: "⑂  " + currentBranch
                    color: "#0969da"
                    font.pixelSize: 13
                }

                Rectangle {
                    width: parent.width
                    height: commitInfo.implicitHeight + 30   // grows with long messages

                    color: "white"
                    border.color: "#d0d7de"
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
                                text: "CURRENT COMMIT"
                                font.pixelSize: 10
                                font.bold: true
                                color: "#57606a"
                                width: parent.width - refreshCommit.width
                                anchors.verticalCenter: parent.verticalCenter
                            }

                            Text {
                                id: refreshCommit
                                text: commitLoading ? "Loading..." : "↻ Refresh"
                                color: "#0969da"
                                font.pixelSize: 11
                                MouseArea {
                                    anchors.fill: parent
                                    enabled: !commitLoading
                                    onClicked: loadCurrentCommit()
                                }
                            }
                        }

                        // Error
                        Text {
                            visible: commitError !== ""
                            text: commitError
                            color: "#cf222e"
                            font.pixelSize: 12
                            wrapMode: Text.WordWrap
                            width: parent.width
                        }

                        // Empty branch (new project)
                        Text {
                            visible: commitError === "" && !hasCommit && !commitLoading
                            text: "No commits yet on " + currentBranch + ".\n"
                                  + "Commit your score to save its first version."
                            color: "#57606a"
                            font.pixelSize: 12
                            wrapMode: Text.WordWrap
                            width: parent.width
                        }

                        // Real commit
                        Text {
                            visible: hasCommit
                            text: commitShortHash
                            font.bold: true
                            font.family: "Courier"
                            color: "#24292f"
                        }

                        Text {
                            visible: hasCommit
                            text: "\"" + commitMessage + "\""
                            color: "#57606a"
                            font.pixelSize: 12
                            wrapMode: Text.WordWrap
                            width: parent.width
                        }

                        Text {
                            visible: hasCommit
                            text: commitDate + (commitAuthor !== "" ? "  ·  " + commitAuthor : "")
                            color: "#57606a"
                            font.pixelSize: 10
                        }
                    }
                }

                Rectangle {
                    width: parent.width
                    height: 45

                    color: "#dafbe1"
                    radius: 6

                    Text {
                        anchors.centerIn: parent
                        text: "✓  Your score is up to date."
                        color: "#1a7f37"
                        font.pixelSize: 12
                    }
                }

                Button {
                    text: "Create New Commit  →"

                    width: parent.width
                    height: 43

                    onClicked: {
                        // First commit: start with the message typed on Create Project.
                        newCommitMessage.text = nextCommitMessage(newCommitMessage.text)
                        currentScreen = "commit"
                    }
                }

                Button {
                    text: "Switch to Older Commit  →"

                    width: parent.width
                    height: 43

                    onClicked: {
                        currentScreen = "history"
                    }
                }

                Button {
                    text: "Switch to a Branch  →"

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
                        text: "Score Metadata"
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
                        color: logOutButton.hovered ? "#0550ae" : "#0969da"
                        horizontalAlignment: Text.AlignHCenter
                        verticalAlignment: Text.AlignVCenter
                    }

                    onClicked: logOut()
                }
            }

            // PROJECT MEMBERS SCREEN
            ColumnLayout {
                visible: currentScreen === "members"
                onVisibleChanged: if (visible) loadProjectMembers()

                anchors.fill: parent
                anchors.margins: 18
                spacing: 8

                RowLayout {
                    Layout.fillWidth: true

                    Button {
                        id: membersBackButton
                        text: "‹  Back"
                        flat: true

                        contentItem: Text {
                            text: membersBackButton.text
                            font: membersBackButton.font
                            color: membersBackButton.hovered ? "#0550ae" : "#0969da"
                            horizontalAlignment: Text.AlignHCenter
                            verticalAlignment: Text.AlignVCenter
                        }

                        onClicked: currentScreen = "home"
                    }

                    Text {
                        Layout.fillWidth: true
                        text: "Project Members"
                        font.pixelSize: 20
                        font.bold: true
                        color: "#24292f"
                    }

                    Text {
                        text: membersLoading ? "Loading..." : "↻"
                        color: "#0969da"
                        font.pixelSize: 16
                        MouseArea {
                            anchors.fill: parent
                            enabled: !membersLoading && !membersBusy
                            cursorShape: Qt.PointingHandCursor
                            onClicked: loadProjectMembers()
                        }
                    }
                }

                Text {
                    Layout.fillWidth: true
                    text: currentProjectName + "  ·  " + currentProjectRole.toLowerCase()
                    color: "#57606a"
                    font.pixelSize: 12
                    elide: Text.ElideRight
                }

                Text {
                    Layout.fillWidth: true
                    visible: membersError !== ""
                    text: membersError
                    color: "#cf222e"
                    font.pixelSize: 12
                    wrapMode: Text.WordWrap
                }

                Text {
                    Layout.fillWidth: true
                    visible: membersInfo !== ""
                    text: membersInfo
                    color: "#1a7f37"
                    font.pixelSize: 12
                    wrapMode: Text.WordWrap
                }

                ColumnLayout {
                    Layout.fillWidth: true
                    visible: canManageProjectMembers()
                    spacing: 6

                    Text {
                        text: "Add member"
                        font.bold: true
                        color: "#24292f"
                    }

                    RowLayout {
                        Layout.fillWidth: true
                        spacing: 6

                        TextField {
                            id: memberUsernameField
                            Layout.fillWidth: true
                            placeholderText: "Username"
                            enabled: !membersBusy
                            onAccepted: addProjectMember(text, addMemberRoleCombo.currentText)
                        }

                        ComboBox {
                            id: addMemberRoleCombo
                            Layout.preferredWidth: 105
                            model: currentProjectRole === "OWNER"
                                   ? ["ADMIN", "EDITOR", "VIEWER"]
                                   : ["EDITOR", "VIEWER"]
                            enabled: !membersBusy
                        }

                        Button {
                            text: membersBusy ? "..." : "Add"
                            enabled: !membersBusy
                            onClicked: addProjectMember(memberUsernameField.text,
                                                        addMemberRoleCombo.currentText)
                        }
                    }
                }

                Text {
                    Layout.fillWidth: true
                    visible: !membersLoading && membersError === "" && projectMembers.length === 0
                    text: "No members were returned for this project."
                    color: "#57606a"
                    font.pixelSize: 12
                }

                ListView {
                    id: projectMembersList
                    Layout.fillWidth: true
                    Layout.fillHeight: true
                    clip: true
                    spacing: 7
                    model: projectMembers
                    visible: projectMembers.length > 0
                    ScrollBar.vertical: ScrollBar {}

                    delegate: Rectangle {
                        width: projectMembersList.width
                        height: memberCard.implicitHeight + 20
                        color: "white"
                        border.color: "#d0d7de"
                        radius: 6

                        Column {
                            id: memberCard
                            anchors.left: parent.left
                            anchors.right: parent.right
                            anchors.top: parent.top
                            anchors.margins: 10
                            spacing: 6

                            RowLayout {
                                width: parent.width

                                Text {
                                    Layout.fillWidth: true
                                    text: projectMemberName(modelData)
                                    font.bold: true
                                    color: "#24292f"
                                    elide: Text.ElideRight
                                }

                                Text {
                                    text: projectMemberRole(modelData).toLowerCase()
                                    color: "#57606a"
                                    font.pixelSize: 11
                                }
                            }

                            RowLayout {
                                width: parent.width
                                spacing: 6

                                ComboBox {
                                    id: memberRoleCombo
                                    Layout.fillWidth: true
                                    visible: canEditProjectMember(modelData)
                                    model: currentProjectRole === "OWNER"
                                           ? ["ADMIN", "EDITOR", "VIEWER"]
                                           : ["EDITOR", "VIEWER"]
                                    currentIndex: memberRoleCombo.model.indexOf(
                                                      projectMemberRole(modelData))
                                    enabled: !membersBusy
                                }

                                Button {
                                    text: "Save role"
                                    visible: canEditProjectMember(modelData)
                                    enabled: !membersBusy
                                             && memberRoleCombo.currentText !== projectMemberRole(modelData)
                                    onClicked: updateProjectMemberRole(modelData,
                                                                       memberRoleCombo.currentText)
                                }

                                Button {
                                    text: projectMemberUserId(modelData) === currentUserId
                                          ? "Leave" : "Remove"
                                    visible: canRemoveProjectMember(modelData)
                                    enabled: !membersBusy
                                    onClicked: removeProjectMember(modelData)
                                }
                            }
                        }
                    }
                }
            }

            // COMMIT SCREEN
            Column {
                visible: currentScreen === "commit"

                anchors.fill: parent
                anchors.margins: 25
                spacing: 15

                Button {
                    id: commitBackButton
                    text: "‹  Back"
                    flat: true

                    contentItem: Text {
                        text: commitBackButton.text
                        font: commitBackButton.font
                        color: commitBackButton.hovered ? "#0550ae" : "#0969da"
                        horizontalAlignment: Text.AlignHCenter
                        verticalAlignment: Text.AlignVCenter
                    }

                    onClicked: {
                        currentScreen = "home"
                    }
                }

                Text {
                    text: "Commit Changes"
                    font.pixelSize: 22
                    font.bold: true
                }

                Text {
                    text: "Branch: main"
                    color: "#57606a"
                }

                Text {
                    text: "Commit message"
                    font.bold: true
                }

                TextArea {
                    id: newCommitMessage

                    width: parent.width
                    height: 110

                    placeholderText: "Describe your changes..."
                }

                Item {
                    width: 1
                    height: 20
                }

                Button {
                    text: "Commit"

                    width: parent.width
                    height: 45

                    onClicked: {
                        currentScreen = "home"
                    }
                }
            }

            // HISTORY SCREEN
            Column {
                visible: currentScreen === "history"

                anchors.fill: parent
                anchors.margins: 20
                spacing: 10

                Button {
                    id: historyBackButton
                    text: "‹  Back"
                    flat: true

                    contentItem: Text {
                        text: historyBackButton.text
                        font: historyBackButton.font
                        color: historyBackButton.hovered ? "#0550ae" : "#0969da"
                        horizontalAlignment: Text.AlignHCenter
                        verticalAlignment: Text.AlignVCenter
                    }

                    onClicked: {
                        currentScreen = "home"
                    }
                }

                Text {
                    text: "Select Commit"
                    font.pixelSize: 22
                    font.bold: true
                }

                Text {
                    text: "Choose a previous version of this score."
                    color: "#57606a"
                    font.pixelSize: 12
                }

                Rectangle {
                    width: parent.width
                    height: 75

                    color: "white"
                    border.color: "#0969da"
                    border.width: 2
                    radius: 6

                    Text {
                        anchors.fill: parent
                        anchors.margins: 12

                        text: "●  a1b2c3d4\n\n"
                              + "    Initial commit"
                        color: "#24292f"
                        font.pixelSize: 12
                    }
                }

                Rectangle {
                    width: parent.width
                    height: 75

                    color: "white"
                    border.color: "#d0d7de"
                    radius: 6

                    Text {
                        anchors.fill: parent
                        anchors.margins: 12

                        text: "○  9f8e7d6c\n\n"
                              + "    Added melody"
                        color: "#24292f"
                        font.pixelSize: 12
                    }
                }

                Rectangle {
                    width: parent.width
                    height: 75

                    color: "white"
                    border.color: "#d0d7de"
                    radius: 6

                    Text {
                        anchors.fill: parent
                        anchors.margins: 12

                        text: "○  3c2b1a0f\n\n"
                              + "    Fixed layout"
                        color: "#24292f"
                        font.pixelSize: 12
                    }
                }

                Item {
                    width: 1
                    height: 20
                }

                Button {
                    text: "Use This Commit"

                    width: parent.width
                    height: 45

                    onClicked: {
                        currentScreen = "home"
                    }
                }
            }

            // BRANCH SCREEN
            Column {
                visible: currentScreen === "branches"

                anchors.fill: parent
                anchors.margins: 20
                spacing: 10

                Button {
                    id: branchesBackButton
                    text: "‹  Back"
                    flat: true

                    contentItem: Text {
                        text: branchesBackButton.text
                        font: branchesBackButton.font
                        color: branchesBackButton.hovered ? "#0550ae" : "#0969da"
                        horizontalAlignment: Text.AlignHCenter
                        verticalAlignment: Text.AlignVCenter
                    }

                    onClicked: {
                        currentScreen = "home"
                    }
                }

                Text {
                    text: "Switch Branch"
                    font.pixelSize: 22
                    font.bold: true
                }

                Button {
                    text: "↻ Refresh"

                    width: parent.width
                    height: 38
                }

                Rectangle {
                    width: parent.width
                    height: 65

                    color: "white"
                    border.color: "#d0d7de"
                    radius: 6

                    Text {
                        anchors.fill: parent
                        anchors.margins: 12

                        text: "⑂  main\n\n"
                              + "    Latest: a1b2c3d4"
                        font.pixelSize: 12
                    }

                    MouseArea {
                        anchors.fill: parent

                        onClicked: {
                            currentScreen = "home"
                        }
                    }
                }

                Rectangle {
                    width: parent.width
                    height: 65

                    color: "white"
                    border.color: "#d0d7de"
                    radius: 6

                    Text {
                        anchors.fill: parent
                        anchors.margins: 12

                        text: "⑂  modified\n\n"
                              + "    Latest: 7e6d5c4b"
                        font.pixelSize: 12
                    }

                    MouseArea {
                        anchors.fill: parent

                        onClicked: {
                            currentScreen = "home"
                        }
                    }
                }

                Rectangle {
                    width: parent.width
                    height: 65

                    color: "white"
                    border.color: "#d0d7de"
                    radius: 6

                    Text {
                        anchors.fill: parent
                        anchors.margins: 12

                        text: "⑂  DONTUSETHISBRANCH\n\n"
                              + "    Latest: 9a8b7c6d"
                        font.pixelSize: 12
                    }

                    MouseArea {
                        anchors.fill: parent

                        onClicked: {
                            currentScreen = "limitedAccess"
                        }
                    }
                }
            }

            // LIMITED ACCESS
            Column {
                visible: currentScreen === "limitedAccess"

                anchors.fill: parent
                anchors.margins: 25
                spacing: 18

                Button {
                    id: limitedAccessBackButton
                    text: "‹  Back"
                    flat: true

                    contentItem: Text {
                        text: limitedAccessBackButton.text
                        font: limitedAccessBackButton.font
                        color: limitedAccessBackButton.hovered ? "#0550ae" : "#0969da"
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

                    color: "#fff8c5"
                    border.color: "#d4a72c"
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
                            text: "You don't have direct access to this branch."
                            color: "#24292f"
                            wrapMode: Text.WordWrap
                            width: parent.width
                        }

                        Text {
                            text: "This branch requires additional\n"
                                  + "historical information."
                            color: "#57606a"
                            font.pixelSize: 11
                        }
                    }
                }

                Button {
                    text: "Request Commit Hashes"

                    width: parent.width
                    height: 45

                    onClicked: {
                        currentScreen = "restrictedCommits"
                    }
                }
            }

            // RESTRICTED COMMITS
            Column {
                visible: currentScreen === "restrictedCommits"

                anchors.fill: parent
                anchors.margins: 20
                spacing: 10

                Button {
                    id: restrictedCommitsBackButton
                    text: "‹  Back"
                    flat: true

                    contentItem: Text {
                        text: restrictedCommitsBackButton.text
                        font: restrictedCommitsBackButton.font
                        color: restrictedCommitsBackButton.hovered ? "#0550ae" : "#0969da"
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
                    color: "#57606a"
                }

                Rectangle {
                    width: parent.width
                    height: 65

                    color: "white"
                    border.color: "#d0d7de"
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
                    border.color: "#d0d7de"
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
                    border.color: "#d0d7de"
                    radius: 6

                    Text {
                        anchors.centerIn: parent
                        text: "○  2d1c0b9a     Experimental"
                        font.pixelSize: 12
                    }
                }
            }

            // METADATA
            Column {
                visible: currentScreen === "metadata"

                anchors.fill: parent
                anchors.margins: 25
                spacing: 12

                Button {
                    id: metadataBackButton
                    text: "‹  Back"
                    flat: true

                    contentItem: Text {
                        text: metadataBackButton.text
                        font: metadataBackButton.font
                        color: metadataBackButton.hovered ? "#0550ae" : "#0969da"
                        horizontalAlignment: Text.AlignHCenter
                        verticalAlignment: Text.AlignVCenter
                    }

                    onClicked: {
                        currentScreen = "home"
                    }
                }

                Text {
                    text: "Score Metadata"
                    font.pixelSize: 22
                    font.bold: true
                }

                Text {
                    text: "Information stored with this score."
                    color: "#57606a"
                    font.pixelSize: 12
                }

                Rectangle {
                    width: parent.width
                    height: 55
                    color: "white"
                    border.color: "#d0d7de"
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
                    border.color: "#d0d7de"
                    radius: 5

                    Text {
                        anchors.fill: parent
                        anchors.margins: 12
                        text: "Branch        " + currentBranch
                        font.pixelSize: 12
                    }
                }

                Rectangle {
                    width: parent.width
                    height: 55
                    color: "white"
                    border.color: "#d0d7de"
                    radius: 5

                    Text {
                        anchors.fill: parent
                        anchors.margins: 12
                        text: "Commit        " + (hasCommit ? commitShortHash : "none yet")
                        font.pixelSize: 12
                    }
                }

                Rectangle {
                    width: parent.width
                    height: 55
                    color: "white"
                    border.color: "#d0d7de"
                    radius: 5

                    Text {
                        anchors.fill: parent
                        anchors.margins: 12
                        text: "Message       " + (hasCommit ? commitMessage : "-")
                        font.pixelSize: 12
                    }
                }
            }
        }
    }
}