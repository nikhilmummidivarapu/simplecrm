<cfif NOT (structKeyExists(session, "loggedIn") AND session.loggedIn)>
    <cflocation url="index.cfm?module=login" addtoken="false">
</cfif>

<cfset request.pageTitle = "Dashboard | CRM">

<!--- GET DEPARTMENTS --->
<cfquery name="getNavDepts" datasource="#application.dsn#">
    SELECT name FROM departments ORDER BY name ASC
</cfquery>

<!--- DELETE --->
<cfif structKeyExists(url, "delete")>
    <cfquery name="getDelRecord" datasource="#application.dsn#">
        SELECT title FROM requests
        WHERE id         = <cfqueryparam value="#url.delete#"       cfsqltype="cf_sql_integer">
          AND created_by = <cfqueryparam value="#session.username#" cfsqltype="cf_sql_varchar">
    </cfquery>
    <cfif getDelRecord.recordCount>
        <cfquery datasource="#application.dsn#">
            DELETE FROM requests
            WHERE id         = <cfqueryparam value="#url.delete#"       cfsqltype="cf_sql_integer">
              AND created_by = <cfqueryparam value="#session.username#" cfsqltype="cf_sql_varchar">
        </cfquery>
        <cfquery datasource="#application.dsn#">
            INSERT INTO activity_log (username, action, record_id, record_title, log_time)
            VALUES (
                <cfqueryparam value="#session.username#"   cfsqltype="cf_sql_varchar">,
                <cfqueryparam value="DELETE"               cfsqltype="cf_sql_varchar">,
                <cfqueryparam value="#url.delete#"         cfsqltype="cf_sql_integer">,
                <cfqueryparam value="#getDelRecord.title#" cfsqltype="cf_sql_varchar">,
                <cfqueryparam value="#now()#"              cfsqltype="cf_sql_timestamp">
            )
        </cfquery>
    </cfif>
    <cflocation url="index.cfm?module=dashboard" addtoken="false">
</cfif>

<!--- CREATE / UPDATE --->
<cfif structKeyExists(form, "submitRequest")>
    <cfif structKeyExists(form, "requestId") AND len(trim(form.requestId))>
        <cfquery datasource="#application.dsn#">
            UPDATE requests
            SET title       = <cfqueryparam value="#form.title#"       cfsqltype="cf_sql_varchar">,
                description = <cfqueryparam value="#form.description#" cfsqltype="cf_sql_longvarchar">,
                department  = <cfqueryparam value="#form.department#"  cfsqltype="cf_sql_varchar">
            WHERE id         = <cfqueryparam value="#form.requestId#"   cfsqltype="cf_sql_integer">
              AND created_by = <cfqueryparam value="#session.username#" cfsqltype="cf_sql_varchar">
        </cfquery>
        <cfquery datasource="#application.dsn#">
            INSERT INTO activity_log (username, action, record_id, record_title, log_time)
            VALUES (
                <cfqueryparam value="#session.username#" cfsqltype="cf_sql_varchar">,
                <cfqueryparam value="UPDATE"             cfsqltype="cf_sql_varchar">,
                <cfqueryparam value="#form.requestId#"   cfsqltype="cf_sql_integer">,
                <cfqueryparam value="#form.title#"       cfsqltype="cf_sql_varchar">,
                <cfqueryparam value="#now()#"            cfsqltype="cf_sql_timestamp">
            )
        </cfquery>
    <cfelse>
        <cfquery name="qInsert" datasource="#application.dsn#" result="insertResult">
            INSERT INTO requests (title, description, department, created_by, created_at)
            VALUES (
                <cfqueryparam value="#form.title#"       cfsqltype="cf_sql_varchar">,
                <cfqueryparam value="#form.description#" cfsqltype="cf_sql_longvarchar">,
                <cfqueryparam value="#form.department#"  cfsqltype="cf_sql_varchar">,
                <cfqueryparam value="#session.username#" cfsqltype="cf_sql_varchar">,
                <cfqueryparam value="#now()#"            cfsqltype="cf_sql_timestamp">
            )
        </cfquery>
        <cfquery datasource="#application.dsn#">
            INSERT INTO activity_log (username, action, record_id, record_title, log_time)
            VALUES (
                <cfqueryparam value="#session.username#"          cfsqltype="cf_sql_varchar">,
                <cfqueryparam value="CREATE"                      cfsqltype="cf_sql_varchar">,
                <cfqueryparam value="#insertResult.generatedKey#" cfsqltype="cf_sql_integer">,
                <cfqueryparam value="#form.title#"                cfsqltype="cf_sql_varchar">,
                <cfqueryparam value="#now()#"                     cfsqltype="cf_sql_timestamp">
            )
        </cfquery>
    </cfif>
    <cflocation url="index.cfm?module=dashboard" addtoken="false">
</cfif>

<!--- EDIT PREFILL --->
<cfset editTitle = "">
<cfset editDesc  = "">
<cfset editId    = "">
<cfset editDept  = "">
<cfif structKeyExists(url, "edit")>
    <cfquery name="getEditRecord" datasource="#application.dsn#">
        SELECT * FROM requests
        WHERE id         = <cfqueryparam value="#url.edit#"         cfsqltype="cf_sql_integer">
          AND created_by = <cfqueryparam value="#session.username#" cfsqltype="cf_sql_varchar">
    </cfquery>
    <cfif getEditRecord.recordCount>
        <cfset editTitle = getEditRecord.title>
        <cfset editDesc  = getEditRecord.description>
        <cfset editId    = getEditRecord.id>
        <cfset editDept  = getEditRecord.department>
    </cfif>
</cfif>

<!--- SEARCH & FILTER --->
<cfset searchTerm = structKeyExists(url, "search")     ? trim(url.search)     : "">
<cfset filterDept = structKeyExists(url, "department") ? trim(url.department) : "">

<!--- PAGINATION --->
<cfset perPage     = 5>
<cfset currentPage = structKeyExists(url, "page") ? max(1, int(url.page)) : 1>

<cfquery name="countRecords" datasource="#application.dsn#">
    SELECT COUNT(*) AS total FROM requests
    WHERE created_by = <cfqueryparam value="#session.username#" cfsqltype="cf_sql_varchar">
    <cfif len(searchTerm)>
        AND (title       LIKE <cfqueryparam value="%#searchTerm#%" cfsqltype="cf_sql_varchar">
         OR  description LIKE <cfqueryparam value="%#searchTerm#%" cfsqltype="cf_sql_varchar">)
    </cfif>
    <cfif len(filterDept)>
        AND department = <cfqueryparam value="#filterDept#" cfsqltype="cf_sql_varchar">
    </cfif>
</cfquery>

<cfset totalRecords = countRecords.total>
<cfset totalPages   = max(1, ceiling(totalRecords / perPage))>
<cfset currentPage  = min(currentPage, totalPages)>
<cfset offset       = (currentPage - 1) * perPage>

<cfquery name="getRequests" datasource="#application.dsn#">
    SELECT * FROM requests
    WHERE created_by = <cfqueryparam value="#session.username#" cfsqltype="cf_sql_varchar">
    <cfif len(searchTerm)>
        AND (title       LIKE <cfqueryparam value="%#searchTerm#%" cfsqltype="cf_sql_varchar">
         OR  description LIKE <cfqueryparam value="%#searchTerm#%" cfsqltype="cf_sql_varchar">)
    </cfif>
    <cfif len(filterDept)>
        AND department = <cfqueryparam value="#filterDept#" cfsqltype="cf_sql_varchar">
    </cfif>
    ORDER BY created_at DESC
    LIMIT  <cfqueryparam value="#perPage#" cfsqltype="cf_sql_integer">
    OFFSET <cfqueryparam value="#offset#"  cfsqltype="cf_sql_integer">
</cfquery>

<!--- AJAX RESPONSE --->
<cfif structKeyExists(url, "ajaxLoad") AND url.ajaxLoad EQ 1>
    <cfif getRequests.recordCount EQ 0>
        <p style="color:#64748b;">No records found.</p>
    </cfif>
    <cfoutput query="getRequests">
        <div style="background:white; padding:1.5rem; border-radius:1rem;
                    margin-bottom:1rem; border-left:5px solid ##2563eb;
                    box-shadow:0 2px 4px rgba(0,0,0,0.05);">
            <div style="display:flex; justify-content:space-between; align-items:flex-start;">
                <div style="display:flex; align-items:center; gap:0.6rem; flex-wrap:wrap;">
                    <b style="font-size:1.1rem;">#encodeForHTML(title)#</b>
                    <span style="background:##eff6ff; color:##2563eb; font-size:0.72rem;
                                 font-weight:700; padding:0.2rem 0.65rem;
                                 border-radius:999px; text-transform:uppercase;">
                        #encodeForHTML(department)#
                    </span>
                </div>
                <div style="white-space:nowrap; margin-left:1rem;">
                    <a href="index.cfm?module=dashboard&edit=#id#"
                       style="color:##2563eb; font-size:0.8rem; margin-right:15px;
                              text-decoration:none; font-weight:bold;">Edit</a>
                    <a href="index.cfm?module=dashboard&delete=#id#"
                       style="color:red; font-size:0.8rem;"
                       onclick="return confirm('Delete this record?');">Delete</a>
                </div>
            </div>
            <div style="color:##64748b; margin-top:0.5rem; white-space:pre-wrap;">
                #encodeForHTML(description)#
            </div>
            <div style="font-size:0.7rem; color:##94a3b8; margin-top:10px;">
                ID: #id# | #dateTimeFormat(created_at, "mmm dd, yyyy HH:nn")#
            </div>
        </div>
    </cfoutput>
    <cfset pag_currentPage = currentPage>
    <cfset pag_totalPages  = totalPages>
    <cfinclude template="../pagination.cfm">
    <cfabort>
</cfif>

<div style="max-width:800px; margin:2rem auto; padding:0 1rem;">

    <!--- ADD / EDIT FORM --->
    <div style="background:white; padding:2rem; border-radius:1rem;
                margin-bottom:2rem; box-shadow:0 2px 4px rgba(0,0,0,0.05);">
        <h3 style="margin-top:0;">
            <cfoutput>#len(editId) ? 'Update' : 'Add New'#</cfoutput> Request
        </h3>
        <form method="post" target="_blank">
            <input type="hidden" name="requestId"
                   value="<cfoutput>#editId#</cfoutput>">

            <label>Title</label>
            <input type="text" name="title" placeholder="Request Title"
                   value="<cfoutput>#editTitle#</cfoutput>" required>

            <label>Department</label>
            <select name="department"
                    style="width:100%; padding:0.7rem 1rem;
                           border:1px solid ##e2e8f0; border-radius:0.5rem;
                           font-size:0.95rem; background:##f8fafc;
                           color:##1e293b; margin-bottom:1rem; font-family:inherit;"
                    required>
                <cfoutput>
                <option value="" disabled #NOT len(editDept) ? 'selected' : ''#>
                    -- Select Department --
                </option>
                </cfoutput>
                <cfloop query="getNavDepts">
                    <cfoutput>
                    <option value="#encodeForHTML(name)#"
                            #editDept EQ name ? 'selected' : ''#>
                        #encodeForHTML(name)#
                    </option>
                    </cfoutput>
                </cfloop>
            </select>

            <label>Description</label>
            <textarea name="description" placeholder="Description..."
                      rows="4" required><cfoutput>#editDesc#</cfoutput></textarea>

            <button type="submit" name="submitRequest" class="btn">
                <cfoutput>#len(editId) ? 'Save Changes' : 'Save Entry'#</cfoutput>
            </button>
            <cfif len(editId)>
                <a href="index.cfm?module=dashboard"
                   style="display:block; text-align:center; margin-top:10px;
                          font-size:0.8rem; color:gray;">
                   Cancel Edit
                </a>
            </cfif>
        </form>
    </div>

    <!--- SEARCH & FILTER BAR --->
    <form method="get" action="index.cfm"
          style="display:flex; gap:0.75rem; margin-bottom:1.5rem; flex-wrap:wrap;">
        <input type="hidden" name="module" value="dashboard">
        <cfoutput>
        <input type="text" name="search"
               placeholder="Search by title or description..."
               value="#encodeForHTML(searchTerm)#"
               style="flex:1; min-width:200px; margin-bottom:0;">
        </cfoutput>
        <select name="department"
                style="padding:0.7rem 1rem; border:1px solid ##e2e8f0;
                       border-radius:0.5rem; font-size:0.95rem;
                       background:##f8fafc; color:##1e293b; font-family:inherit;">
            <option value="">All Departments</option>
            <cfloop query="getNavDepts">
                <cfoutput>
                <option value="#encodeForHTML(name)#"
                        #filterDept EQ name ? 'selected' : ''#>
                    #encodeForHTML(name)#
                </option>
                </cfoutput>
            </cfloop>
        </select>
        <button type="submit" class="btn" style="width:auto; padding:0.7rem 1.5rem;">
            Search
        </button>
        <cfif len(searchTerm) OR len(filterDept)>
            <a href="index.cfm?module=dashboard"
               style="padding:0.7rem 1rem; border-radius:0.5rem;
                      border:1px solid ##e2e8f0; background:white;
                      color:##475569; text-decoration:none;
                      display:inline-flex; align-items:center; font-size:0.9rem;">
                Clear
            </a>
        </cfif>
    </form>

    <!--- RECORDS HEADING + EXPORT --->
    <div style="display:flex; justify-content:space-between;
                align-items:center; margin-bottom:1rem;">
        <h3 style="margin:0;">
            My Records
            <span style="font-size:0.8rem; font-weight:normal; color:#64748b;">
                (<cfoutput>#totalRecords#</cfoutput> total
                <cfif len(searchTerm) OR len(filterDept)>
                    &nbsp;&mdash; filtered
                </cfif>)
            </span>
        </h3>
        <form method="get" action="report.cfm" target="_blank"
              style="display:inline-flex; align-items:center; gap:0.5rem;">
            <select name="department"
                    style="padding:0.45rem 0.75rem; border:1px solid ##e2e8f0;
                           border-radius:0.5rem; font-size:0.85rem;
                           background:##f8fafc; color:##1e293b; font-family:inherit;">
                <option value="">All Departments</option>
                <cfloop query="getNavDepts">
                    <cfoutput>
                    <option value="#encodeForHTML(name)#">#encodeForHTML(name)#</option>
                    </cfoutput>
                </cfloop>
            </select>
            <button type="submit"
                    style="padding:0.45rem 1rem; background:#2563eb; color:white;
                           border:none; border-radius:0.5rem; font-size:0.85rem;
                           font-weight:600; cursor:pointer; font-family:inherit;">
                Export
            </button>
        </form>
    </div>

    <!--- RECORDS CONTAINER --->
    <div id="recordsContainer">
        <cfif getRequests.recordCount EQ 0>
            <p style="color:#64748b;">No records found.</p>
        </cfif>
        <cfoutput query="getRequests">
            <div style="background:white; padding:1.5rem; border-radius:1rem;
                        margin-bottom:1rem; border-left:5px solid ##2563eb;
                        box-shadow:0 2px 4px rgba(0,0,0,0.05);">
                <div style="display:flex; justify-content:space-between; align-items:flex-start;">
                    <div style="display:flex; align-items:center; gap:0.6rem; flex-wrap:wrap;">
                        <b style="font-size:1.1rem;">#encodeForHTML(title)#</b>
                        <span style="background:##eff6ff; color:##2563eb; font-size:0.72rem;
                                     font-weight:700; padding:0.2rem 0.65rem;
                                     border-radius:999px; text-transform:uppercase;">
                            #encodeForHTML(department)#
                        </span>
                    </div>
                    <div style="white-space:nowrap; margin-left:1rem;">
                        <a href="index.cfm?module=dashboard&edit=#id#"
                           style="color:##2563eb; font-size:0.8rem; margin-right:15px;
                                  text-decoration:none; font-weight:bold;">Edit</a>
                        <a href="index.cfm?module=dashboard&delete=#id#"
                           style="color:red; font-size:0.8rem;"
                           onclick="return confirm('Delete this record?');">Delete</a>
                    </div>
                </div>
                <div style="color:##64748b; margin-top:0.5rem; white-space:pre-wrap;">
                    #encodeForHTML(description)#
                </div>
                <div style="font-size:0.7rem; color:##94a3b8; margin-top:10px;">
                    ID: #id# | #dateTimeFormat(created_at, "mmm dd, yyyy HH:nn")#
                </div>
            </div>
        </cfoutput>
        <cfset pag_currentPage = currentPage>
        <cfset pag_totalPages  = totalPages>
        <cfinclude template="../pagination.cfm">
    </div>

</div>

<script>
    var searchTerm = "<cfoutput>#encodeForURL(searchTerm)#</cfoutput>";
    var filterDept = "<cfoutput>#encodeForURL(filterDept)#</cfoutput>";

    function loadPage(page) {
        $.ajax({
            url    : "index.cfm",
            method : "GET",
            data   : {
                module     : "dashboard",
                page       : page,
                search     : decodeURIComponent(searchTerm),
                department : decodeURIComponent(filterDept),
                ajaxLoad   : 1
            },
            success: function(response) {
                $("#recordsContainer").html(response);
                $("html, body").animate({
                    scrollTop: $("#recordsContainer").offset().top - 20
                }, 300);
            },
            error: function() {
                alert("Failed to load page.");
            }
        });
    }
</script>