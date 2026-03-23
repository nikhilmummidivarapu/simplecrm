component {
    this.name              = "BoloFormsCRM_v3";
    this.sessionManagement = true;
    this.sessionTimeout    = createTimeSpan(0, 0, 30, 0);
    this.restsettings.autoregister = true;
    this.mappings["/api"]          = expandPath("./api");

    public boolean function onApplicationStart() {
        application.dsn = "simpleCRM_DSN";
        return true;
    }

    public void function onRequestStart(string targetPage) {
        cfheader(name="Cache-Control", value="no-cache, no-store, must-revalidate");
        cfheader(name="Pragma",        value="no-cache");
        cfheader(name="Expires",       value="0");

        cflog(
            file = "crmapp",
            text = "Page: #arguments.targetPage# | IP: #cgi.remote_addr# | User: #structKeyExists(session, 'username') ? session.username : 'Guest'#"
        );

        if (structKeyExists(url, "logout")) {
            structClear(session);
            sessionInvalidate();
            location("index.cfm?module=login", false);
        }

        // SKIP HEADER FOR API AND AJAX CALLS
        var skipHeader = structKeyExists(url, "ajaxLoad")                  OR
                         findNoCase("api/",          arguments.targetPage) OR
                         findNoCase("mailscheduler", arguments.targetPage);

        if (NOT skipHeader) {
            var module = structKeyExists(url, "module") ? lCase(trim(url.module)) : "dashboard";
            if (NOT listFind("login,register", module)) {
                include "includes/header.cfm";
            }
        }
    }

    public void function onRequestEnd(string targetPage) {
        // SKIP FOOTER FOR API AND AJAX CALLS
        var skipFooter = structKeyExists(url, "ajaxLoad")                  OR
                         findNoCase("api/",          arguments.targetPage) OR
                         findNoCase("mailscheduler", arguments.targetPage);

        if (NOT skipFooter) {
            var module = structKeyExists(url, "module") ? lCase(trim(url.module)) : "dashboard";
            if (NOT listFind("login,register", module)) {
                include "includes/footer.cfm";
            }
        }
    }
}
