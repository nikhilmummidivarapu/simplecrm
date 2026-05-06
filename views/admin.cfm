
<cfset request.pageTitle = "Admin Panel | CRM">
<cfset currentView = structKeyExists(url, "view") ? url.view : "activity">
<cfset perPage     = 15>

<!--- ============================================================ --->
<!--- ACTIVITY LOG - PAGINATION                                     --->
<!--- ============================================================ --->
<cfset actPage = structKeyExists(url, "page") ? max(1, int(url.page)) : 1>

<cfquery name="countActivity" datasource="#application.dsn#">
    SELECT COUNT(*) AS total FROM activity_log
</cfquery>
<cfset totalActivity = countActivity.total>
<cfset totalActPages = max(1, ceiling(totalActivity / perPage))>
<cfset actPage       = min(actPage, totalActPages)>
<cfset actOffset     = (actPage - 1) * perPage>

<!--- GET ACTIVITY LOGS VIA CONTROLLER (paginated) --->
<cfquery name="getLogs" datasource="#application.dsn#">
    SELECT id, username, action, record_id, record_title, log_time
    FROM   activity_log
    ORDER  BY log_time DESC
    LIMIT  <cfqueryparam value="#perPage#"   cfsqltype="cf_sql_integer">
    OFFSET <cfqueryparam value="#actOffset#" cfsqltype="cf_sql_integer">
</cfquery>

<!--- ============================================================ --->
<!--- LOGIN LOG - PAGINATION                                        --->
<!--- ============================================================ --->
<cfset loginPage = structKeyExists(url, "page") ? max(1, int(url.page)) : 1>

<cfquery name="countLogins" datasource="#application.dsn#">
    SELECT COUNT(*) AS total FROM login_log
</cfquery>
<cfset totalLogins     = countLogins.total>
<cfset totalLoginPages = max(1, ceiling(totalLogins / perPage))>
<cfset loginPage       = min(loginPage, totalLoginPages)>
<cfset loginOffset     = (loginPage - 1) * perPage>

<cfquery name="getLoginLogs" datasource="#application.dsn#">
    SELECT id, username, ip_address, login_time
    FROM   login_log
    ORDER  BY login_time DESC
    LIMIT  <cfqueryparam value="#perPage#"     cfsqltype="cf_sql_integer">
    OFFSET <cfqueryparam value="#loginOffset#" cfsqltype="cf_sql_integer">
</cfquery>

<!--- ============================================================ --->
<!--- PDF LOG - PAGINATION                                          --->
<!--- ============================================================ --->
<cfset pdfPage = structKeyExists(url, "page") ? max(1, int(url.page)) : 1>

<cfquery name="countPdfLogs" datasource="#application.dsn#">
    SELECT COUNT(*) AS total FROM pdf_download_log
</cfquery>
<cfset totalPdfLogs  = countPdfLogs.total>
<cfset totalPdfPages = max(1, ceiling(totalPdfLogs / perPage))>
<cfset pdfPage       = min(pdfPage, totalPdfPages)>
<cfset pdfOffset     = (pdfPage - 1) * perPage>

<!--- GET PDF LOGS VIA CONTROLLER (paginated) --->
<cfquery name="getPdfLogs" datasource="#application.dsn#">
    SELECT id, username, ip_address, download_time
    FROM   pdf_download_log
    ORDER  BY download_time DESC
    LIMIT  <cfqueryparam value="#perPage#"   cfsqltype="cf_sql_integer">
    OFFSET <cfqueryparam value="#pdfOffset#" cfsqltype="cf_sql_integer">
</cfquery>

<!--- ============================================================ --->
<!--- USER SUMMARY - DIRECT QUERY (complex join not in controller)  --->
<!--- ============================================================ --->
<cfquery name="getUserSummary" datasource="#application.dsn#">
    SELECT
        u.username,
        u.email,
        u.is_active,
        u.profile_pic,
        COUNT(DISTINCT ll.id) AS login_count,
        MAX(ll.login_time)    AS last_login,
        COALESCE(SUM(CASE WHEN al.action = 'CREATE' THEN 1 ELSE 0 END), 0) AS creates,
        COALESCE(SUM(CASE WHEN al.action = 'UPDATE' THEN 1 ELSE 0 END), 0) AS updates,
        COALESCE(SUM(CASE WHEN al.action = 'DELETE' THEN 1 ELSE 0 END), 0) AS deletes
    FROM       users        u
    LEFT JOIN  login_log    ll ON ll.username = u.username
    LEFT JOIN  activity_log al ON al.username = u.username
    GROUP BY   u.username, u.email, u.is_active, u.profile_pic
    ORDER BY   login_count DESC
</cfquery>

<!--- ============================================================ --->
<!--- STAT COUNTS VIA CONTROLLER                                    --->
<!--- ============================================================ --->
<cfset allLogs = application.controller.fetchLogs()>

<cfset totalCreates = 0>
<cfset totalUpdates = 0>
<cfset totalDeletes = 0>
<cfloop query="allLogs">
    <cfif action EQ "CREATE"><cfset totalCreates++></cfif>
    <cfif action EQ "UPDATE"><cfset totalUpdates++></cfif>
    <cfif action EQ "DELETE"><cfset totalDeletes++></cfif>
</cfloop>

<!--- ============================================================ --->
<!--- HTML OUTPUT                                                   --->
<!--- ============================================================ --->
<div style="max-width:1100px; margin:2rem auto; padding:0 1rem;">

    <h2 style="margin-bottom:0.25rem;">Admin Panel</h2>
    <p style="color:#64748b; margin-top:0; margin-bottom:1.5rem;">
        System activity, login history &amp; user stats
    </p>

    <div class="stats-grid">
        <div class="stat-card">
            <div class="stat-number"><cfoutput>#totalActivity#</cfoutput></div>
            <div class="stat-label">Total Actions Logged</div>
        </div>
        <div class="stat-card">
            <div class="stat-number"><cfoutput>#totalLogins#</cfoutput></div>
            <div class="stat-label">Total Logins</div>
        </div>
        <div class="stat-card">
            <div class="stat-number"><cfoutput>#getUserSummary.recordCount#</cfoutput></div>
            <div class="stat-label">Registered Users</div>
        </div>
        <div class="stat-card">
            <div class="stat-number" style="color:#22c55e;">
                <cfoutput>#totalCreates#</cfoutput>
            </div>
            <div class="stat-label">Records Created</div>
        </div>
        <div class="stat-card">
            <div class="stat-number" style="color:#f59e0b;">
                <cfoutput>#totalUpdates#</cfoutput>
            </div>
            <div class="stat-label">Records Updated</div>
        </div>
        <div class="stat-card">
            <div class="stat-number" style="color:#ef4444;">
                <cfoutput>#totalDeletes#</cfoutput>
            </div>
            <div class="stat-label">Records Deleted</div>
        </div>
        <div class="stat-card">
            <div class="stat-number" style="color:#7c3aed;">
                <cfoutput>#totalPdfLogs#</cfoutput>
            </div>
            <div class="stat-label">PDF Downloads</div>
        </div>
    </div>

    <div class="admin-tabs">
        <a href="index.cfm?module=admin&view=activity"
           class="tab-btn <cfif currentView EQ 'activity'>active</cfif>">
            Activity Log
        </a>
        <a href="index.cfm?module=admin&view=logins"
           class="tab-btn <cfif currentView EQ 'logins'>active</cfif>">
            Login History
        </a>
        <a href="index.cfm?module=admin&view=users"
           class="tab-btn <cfif currentView EQ 'users'>active</cfif>">
            User Summary
        </a>
        <a href="index.cfm?module=admin&view=pdflog"
           class="tab-btn <cfif currentView EQ 'pdflog'>active</cfif>">
            PDF Downloads
        </a>
    </div>

    <!--- ACTIVITY LOG TAB --->
    <cfif currentView EQ "activity">
        <h3 style="margin-bottom:1rem;">
            Activity Log
            <span style="font-size:0.8rem; font-weight:normal; color:#64748b;">
                (<cfoutput>#totalActivity#</cfoutput> entries)
            </span>
        </h3>
        <table>
            <thead>
                <tr>
                    <th>No</th>
                    <th>User</th>
                    <th>Action</th>
                    <th>Record ID</th>
                    <th>Record Title</th>
                    <th>Date &amp; Time</th>
                </tr>
            </thead>
            <tbody>
                <cfoutput query="getLogs">
                <tr>
                    <td style="color:##94a3b8;">#actOffset + currentRow#</td>
                    <td><b>#encodeForHTML(username)#</b></td>
                    <td><span class="badge badge-#lCase(action)#">#action#</span></td>
                    <td style="color:##94a3b8;">#record_id#</td>
                    <td>#encodeForHTML(record_title)#</td>
                    <td style="color:##64748b; font-size:0.8rem;">
                        #dateTimeFormat(log_time, "mmm dd, yyyy HH:nn:ss")#
                    </td>
                </tr>
                </cfoutput>
                <cfif getLogs.recordCount EQ 0>
                    <tr>
                        <td colspan="6" style="text-align:center; color:##94a3b8; padding:2rem;">
                            No activity yet.
                        </td>
                    </tr>
                </cfif>
            </tbody>
        </table>
        <cfset pag_currentPage = actPage>
        <cfset pag_totalPages  = totalActPages>
        <cfset pag_baseURL     = "index.cfm?module=admin&view=activity">
        <cfinclude template="./pagination.cfm">
    </cfif>

    <!--- LOGIN HISTORY TAB --->
    <cfif currentView EQ "logins">
        <h3 style="margin-bottom:1rem;">
            Login History
            <span style="font-size:0.8rem; font-weight:normal; color:#64748b;">
                (<cfoutput>#totalLogins#</cfoutput> entries)
            </span>
        </h3>
        <table>
            <thead>
                <tr>
                    <th>No</th>
                    <th>User</th>
                    <th>IP Address</th>
                    <th>Login Date &amp; Time</th>
                </tr>
            </thead>
            <tbody>
                <cfoutput query="getLoginLogs">
                <tr>
                    <td style="color:##94a3b8;">#loginOffset + currentRow#</td>
                    <td><b>#encodeForHTML(username)#</b></td>
                    <td style="font-family:monospace; font-size:0.85rem;">
                        #encodeForHTML(ip_address)#
                    </td>
                    <td style="color:##64748b; font-size:0.8rem;">
                        #dateTimeFormat(login_time, "mmm dd, yyyy HH:nn:ss")#
                    </td>
                </tr>
                </cfoutput>
                <cfif getLoginLogs.recordCount EQ 0>
                    <tr>
                        <td colspan="4" style="text-align:center; color:##94a3b8; padding:2rem;">
                            No logins recorded yet.
                        </td>
                    </tr>
                </cfif>
            </tbody>
        </table>
        <cfset pag_currentPage = loginPage>
        <cfset pag_totalPages  = totalLoginPages>
        <cfset pag_baseURL     = "index.cfm?module=admin&view=logins">
        <cfinclude template="./pagination.cfm">
    </cfif>

    <!--- USER SUMMARY TAB --->
    <cfif currentView EQ "users">
        <h3 style="margin-bottom:1rem;">User Activity Summary</h3>
        <table>
            <thead>
                <tr>
                    <th>User</th>
                    <th>Email</th>
                    <th>Status</th>
                    <th>Total Logins</th>
                    <th>Last Login</th>
                    <th>Creates</th>
                    <th>Edits</th>
                    <th>Deletes</th>
                </tr>
            </thead>
            <tbody>
                <cfoutput query="getUserSummary">
                <tr>
                    <td>
                        <div style="display:flex; align-items:center; gap:10px;">
                            <cfif len(trim(profile_pic))>
                                <img src="#encodeForHTML(profile_pic)#"
                                     style="width:36px; height:36px; border-radius:50%;
                                            object-fit:cover; border:2px solid ##e2e8f0;"
                                     onerror="this.outerHTML='<div style=\'width:36px;height:36px;border-radius:50%;background:##2563eb;color:white;display:flex;align-items:center;justify-content:center;font-weight:800;font-size:0.9rem;\'>#uCase(left(username,1))#</div>'">
                            <cfelse>
                                <div style="width:36px; height:36px; border-radius:50%;
                                            background:##2563eb; color:white; display:flex;
                                            align-items:center; justify-content:center;
                                            font-weight:800; font-size:0.9rem; flex-shrink:0;">
                                    #uCase(left(username, 1))#
                                </div>
                            </cfif>
                            <b>#encodeForHTML(username)#</b>
                        </div>
                    </td>
                    <td style="color:##64748b;">#encodeForHTML(email)#</td>
                    <td>
                        <cfif is_active>
                            <span class="badge badge-active">Active</span>
                        <cfelse>
                            <span class="badge badge-inactive">Inactive</span>
                        </cfif>
                    </td>
                    <td style="text-align:center;">
                        <b style="font-size:1.1rem; color:##2563eb;">#login_count#</b>
                    </td>
                    <td style="color:##64748b; font-size:0.8rem;">
                        <cfif len(last_login)>
                            #dateTimeFormat(last_login, "mmm dd, yyyy HH:nn")#
                        <cfelse>
                            <span style="color:##94a3b8;">Never</span>
                        </cfif>
                    </td>
                    <td style="text-align:center; color:##166534;"><b>#creates#</b></td>
                    <td style="text-align:center; color:##1e40af;"><b>#updates#</b></td>
                    <td style="text-align:center; color:##991b1b;"><b>#deletes#</b></td>
                </tr>
                </cfoutput>
                <cfif getUserSummary.recordCount EQ 0>
                    <tr>
                        <td colspan="8" style="text-align:center; color:##94a3b8; padding:2rem;">
                            No users found.
                        </td>
                    </tr>
                </cfif>
            </tbody>
        </table>
    </cfif>

    <!--- PDF DOWNLOAD LOG TAB --->
    <cfif currentView EQ "pdflog">
        <h3 style="margin-bottom:1rem;">
            PDF Download Log
            <span style="font-size:0.8rem; font-weight:normal; color:#64748b;">
                (<cfoutput>#totalPdfLogs#</cfoutput> entries)
            </span>
        </h3>
        <table>
            <thead>
                <tr>
                    <th>No</th>
                    <th>Username</th>
                    <th>IP Address</th>
                    <th>Download Date &amp; Time</th>
                </tr>
            </thead>
            <tbody>
                <cfoutput query="getPdfLogs">
                <tr>
                    <td style="color:##94a3b8;">#pdfOffset + currentRow#</td>
                    <td><b>#encodeForHTML(username)#</b></td>
                    <td style="font-family:monospace; font-size:0.85rem;">
                        #encodeForHTML(ip_address)#
                    </td>
                    <td style="color:##64748b; font-size:0.8rem;">
                        #dateTimeFormat(download_time, "mmm dd, yyyy HH:nn:ss")#
                    </td>
                </tr>
                </cfoutput>
                <cfif getPdfLogs.recordCount EQ 0>
                    <tr>
                        <td colspan="4" style="text-align:center; color:##94a3b8; padding:2rem;">
                            No PDF downloads yet.
                        </td>
                    </tr>
                </cfif>
            </tbody>
        </table>
        <cfset pag_currentPage = pdfPage>
        <cfset pag_totalPages  = totalPdfPages>
        <cfset pag_baseURL     = "index.cfm?module=admin&view=pdflog">
        <cfinclude template="./pagination.cfm">
    </cfif>

    <cfset request.breadcrumb = "Admin Panel">

</div>