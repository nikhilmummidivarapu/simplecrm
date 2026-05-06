component {
    this.name              = "BoloFormsCRM_v3";
    this.sessionManagement = true;
    this.sessionTimeout    = createTimeSpan(0, 0, 30, 0);
    this.restsettings.autoregister = true;
    this.mappings["/api"]  = expandPath("./api");

    // ===============================
    // APPLICATION START
    // ===============================
    public boolean function onApplicationStart() {
        application.dsn        = "simpleCRM_DSN";
        application.controller = createObject("component", "controller");
        return true;
    }

    // ===============================
    // REQUEST START
    // ===============================
    public void function onRequestStart(string targetPage) {

        // PREVENT CACHING
        cfheader(name="Cache-Control", value="no-cache, no-store, must-revalidate");
        cfheader(name="Pragma",        value="no-cache");
        cfheader(name="Expires",       value="0");

        // CORS FOR REACT
        cfheader(name="Access-Control-Allow-Origin",  value="http://localhost:3000");
        cfheader(name="Access-Control-Allow-Methods", value="GET,POST,PUT,DELETE,OPTIONS");
        cfheader(name="Access-Control-Allow-Headers", value="Content-Type");

        // DEFINE SHARED VARIABLES
        request.module   = structKeyExists(url, "module") ? lCase(trim(url.module)) : "dashboard";
        request.action   = structKeyExists(url, "action") ? lCase(trim(url.action)) : "index";
        request.username = structKeyExists(session, "username") ? session.username : "Guest";

        // LOG EVERY PAGE VISIT
        cflog(
            file = "crmapp",
            text = "Page: #arguments.targetPage# | Module: #request.module# | IP: #cgi.remote_addr# | User: #request.username#"
        );

        // LOGOUT
        if (structKeyExists(url, "logout")) {
            structClear(session);
            sessionInvalidate();
            location("index.cfm?module=login", false);
            return;
        }

        // DEFINE SKIP FLAGS
        var isAPI    = findNoCase("api/",          arguments.targetPage);
        var isAjax   = structKeyExists(url,        "ajaxLoad");
        var isMail   = findNoCase("mailscheduler", arguments.targetPage);
        var isPublic = listFind("login,register",  request.module);

        // ===================================================
        // SESSION CHECK — RUNS ON ALL PROTECTED PAGES
        // ===================================================
        if (NOT isAPI AND NOT isAjax AND NOT isMail AND NOT isPublic) {
            if (NOT structKeyExists(session, "loggedIn") OR NOT session.loggedIn) {
                location("index.cfm?module=login", false);
                return;
            }
        }

        // ===================================================
        // ADMIN CHECK — RUNS ON ADMIN ONLY PAGES
        // ===================================================
        var adminPages = "admin,customers,users,department,customerrequests";
        if (NOT isAPI AND NOT isAjax AND NOT isMail AND NOT isPublic) {
            if (listFind(adminPages, request.module)) {
                if (NOT structKeyExists(session, "isAdmin") OR NOT session.isAdmin) {
                    location("index.cfm?module=dashboard", false);
                    return;
                }
            }
        }

        // ===================================================
        // INCLUDE HEADER
        // ===================================================
        var skipHeader = isAjax OR isAPI OR isMail;
        if (NOT skipHeader) {
            if (NOT listFind("login,register", request.module)) {
                include "includes/header.cfm";
            }
        }
    }

    // ===============================
    // REQUEST END
    // ===============================
    public void function onRequestEnd(string targetPage) {

        var isAPI  = findNoCase("api/",          arguments.targetPage);
        var isAjax = structKeyExists(url,        "ajaxLoad");
        var isMail = findNoCase("mailscheduler", arguments.targetPage);

        var skipFooter = isAjax OR isAPI OR isMail;
        if (NOT skipFooter) {
            if (NOT listFind("login,register", request.module)) {
                include "includes/footer.cfm";
            }
        }
    }
}