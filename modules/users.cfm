<cfif NOT (structKeyExists(session, "loggedIn") AND session.loggedIn)>
    <cflocation url="index.cfm?module=login" addtoken="false">
</cfif>
<cfif NOT (structKeyExists(session, "isAdmin") AND session.isAdmin)>
    <cflocation url="index.cfm?module=dashboard" addtoken="false">
</cfif>

<cfset request.pageTitle = "Registered Users | CRM">

<cfquery name="getAllUsers" datasource="#application.dsn#">
    SELECT username, email, is_active, created_at
    FROM   users
    ORDER  BY username ASC
</cfquery>

<div style="max-width:900px; margin:2rem auto; padding:0 1rem;">

    <h2 style="margin-bottom:1.5rem;">
        Registered Users
        <span style="font-size:0.8rem; font-weight:normal; color:#64748b;">
            (<cfoutput>#getAllUsers.recordCount#</cfoutput> total)
        </span>
    </h2>

    <table>
        <thead>
            <tr>
                <th>No</th>
                <th>Username</th>
                <th>Email</th>
                <th>Status</th>
                <th>Joined</th>
            </tr>
        </thead>
        <tbody>
            <cfoutput query="getAllUsers">
            <tr>
                <td style="color:##94a3b8;">#currentRow#</td>
                <td><b>#encodeForHTML(username)#</b></td>
                <td style="color:##64748b;">#encodeForHTML(email)#</td>
                <td>
                    <cfif is_active>
                        <span class="badge badge-active">Active</span>
                    <cfelse>
                        <span class="badge badge-inactive">Inactive</span>
                    </cfif>
                </td>
                <td style="color:##64748b; font-size:0.8rem;">
                    #dateTimeFormat(created_at, "mmm dd, yyyy")#
                </td>
            </tr>
            </cfoutput>
            <cfif getAllUsers.recordCount EQ 0>
                <tr>
                    <td colspan="5" style="text-align:center;
                                           color:##94a3b8; padding:2rem;">
                        No users found.
                    </td>
                </tr>
            </cfif>
        </tbody>
    </table>

</div>