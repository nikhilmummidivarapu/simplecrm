<cfif NOT (structKeyExists(session, "loggedIn") AND session.loggedIn)>
    <cflocation url="index.cfm?module=login" addtoken="false">
</cfif>
<cfif NOT (structKeyExists(session, "isAdmin") AND session.isAdmin)>
    <cflocation url="index.cfm?module=dashboard" addtoken="false">
</cfif>

<cfset request.pageTitle = "Departments | CRM">

<!--- ADD --->
<cfif structKeyExists(form, "addBtn")>
    <cfquery name="checkDept" datasource="#application.dsn#">
        SELECT id FROM departments
        WHERE name = <cfqueryparam value="#trim(form.name)#" cfsqltype="cf_sql_varchar">
    </cfquery>
    <cfif checkDept.recordCount GT 0>
        <cfset errorMsg = "Department already exists.">
    <cfelse>
        <cfquery datasource="#application.dsn#">
            INSERT INTO departments (name, description, created_at)
            VALUES (
                <cfqueryparam value="#trim(form.name)#"        cfsqltype="cf_sql_varchar">,
                <cfqueryparam value="#trim(form.description)#" cfsqltype="cf_sql_varchar">,
                <cfqueryparam value="#now()#"                  cfsqltype="cf_sql_timestamp">
            )
        </cfquery>
        <cfset successMsg = "Department added!">
    </cfif>
</cfif>

<!--- UPDATE --->
<cfif structKeyExists(form, "updateBtn")>
    <cfquery datasource="#application.dsn#">
        UPDATE departments
        SET name        = <cfqueryparam value="#trim(form.name)#"        cfsqltype="cf_sql_varchar">,
            description = <cfqueryparam value="#trim(form.description)#" cfsqltype="cf_sql_varchar">
        WHERE id = <cfqueryparam value="#form.id#" cfsqltype="cf_sql_integer">
    </cfquery>
    <cfset successMsg = "Department updated!">
</cfif>

<!--- DELETE --->
<cfif structKeyExists(url, "delete")>
    <cfquery datasource="#application.dsn#">
        DELETE FROM departments
        WHERE id = <cfqueryparam value="#url.delete#" cfsqltype="cf_sql_integer">
    </cfquery>
    <cflocation url="index.cfm?module=department" addtoken="false">
</cfif>

<!--- EDIT PREFILL --->
<cfset editId   = "">
<cfset editName = "">
<cfset editDesc = "">
<cfif structKeyExists(url, "edit")>
    <cfquery name="getEdit" datasource="#application.dsn#">
        SELECT * FROM departments
        WHERE id = <cfqueryparam value="#url.edit#" cfsqltype="cf_sql_integer">
    </cfquery>
    <cfif getEdit.recordCount>
        <cfset editId   = getEdit.id>
        <cfset editName = getEdit.name>
        <cfset editDesc = getEdit.description>
    </cfif>
</cfif>

<!--- GET ALL --->
<cfquery name="getDepts" datasource="#application.dsn#">
    SELECT * FROM departments ORDER BY name ASC
</cfquery>

<div style="max-width:900px; margin:2rem auto; padding:0 1rem;">

    <h2 style="margin-bottom:1.5rem;">Departments</h2>

    <cfif structKeyExists(variables, "successMsg")>
        <p class="success-msg"><cfoutput>#successMsg#</cfoutput></p>
    </cfif>
    <cfif structKeyExists(variables, "errorMsg")>
        <p class="error-msg"><cfoutput>#errorMsg#</cfoutput></p>
    </cfif>

    <!--- FORM --->
    <div style="background:white; padding:2rem; border-radius:1rem;
                margin-bottom:2rem; box-shadow:0 2px 4px rgba(0,0,0,0.05);">
        <h3 style="margin-top:0;">
            <cfoutput>#len(editId) ? 'Edit' : 'Add'#</cfoutput> Department
        </h3>
        <form method="post">
            <input type="hidden" name="id" value="<cfoutput>#editId#</cfoutput>">

            <label>Department Name</label>
            <input type="text" name="name"
                   value="<cfoutput>#editName#</cfoutput>"
                   placeholder="e.g. HR, Finance, IT" required>

            <label>Description</label>
            <input type="text" name="description"
                   value="<cfoutput>#editDesc#</cfoutput>"
                   placeholder="Short description (optional)">

            <cfif len(editId)>
                <button type="submit" name="updateBtn" class="btn">
                    Update Department
                </button>
                <a href="index.cfm?module=department"
                   style="display:block; text-align:center; margin-top:10px;
                          font-size:0.8rem; color:gray;">
                    Cancel
                </a>
            <cfelse>
                <button type="submit" name="addBtn" class="btn">
                    Add Department
                </button>
            </cfif>
        </form>
    </div>

    <!--- TABLE --->
    <table>
        <thead>
            <tr>
                <th>No</th>
                <th>Name</th>
                <th>Description</th>
                <th>Created At</th>
                <th>Actions</th>
            </tr>
        </thead>
        <tbody>
            <cfoutput query="getDepts">
            <tr>
                <td style="color:##94a3b8;">#currentRow#</td>
                <td><b>#encodeForHTML(name)#</b></td>
                <td style="color:##64748b;">#encodeForHTML(description)#</td>
                <td style="color:##64748b; font-size:0.8rem;">
                    #dateTimeFormat(created_at, "mmm dd, yyyy")#
                </td>
                <td>
                    <a href="index.cfm?module=department&edit=#id#"
                       style="color:##2563eb; font-weight:bold;
                              text-decoration:none; margin-right:10px;">Edit</a>
                    <a href="index.cfm?module=department&delete=#id#"
                       style="color:red; font-weight:bold; text-decoration:none;"
                       onclick="return confirm('Delete this department?');">Delete</a>
                </td>
            </tr>
            </cfoutput>
            <cfif getDepts.recordCount EQ 0>
                <tr>
                    <td colspan="5" style="text-align:center;
                                           color:##94a3b8; padding:2rem;">
                        No departments found.
                    </td>
                </tr>
            </cfif>
        </tbody>
    </table>

</div>
