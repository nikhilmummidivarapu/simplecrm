<cfif NOT (structKeyExists(session, "loggedIn") AND session.loggedIn)>
    <cflocation url="index.cfm?module=login" addtoken="false">
</cfif>

<cfset request.pageTitle = "Customer Update Requests | CRM">

<!--- SUBMIT REQUEST --->
<cfif structKeyExists(form, "submitBtn")>
    <cfquery name="getOldValue" datasource="#application.dsn#">
        SELECT #form.field_name# FROM customers
        WHERE id = <cfqueryparam value="#form.customer_id#" cfsqltype="cf_sql_integer">
    </cfquery>
    <cfset oldValue = getOldValue[form.field_name][1]>

    <cfquery datasource="#application.dsn#">
        INSERT INTO customer_requests
            (customer_id, requested_by, field_name, old_value, new_value, status, requested_at)
        VALUES (
            <cfqueryparam value="#form.customer_id#" cfsqltype="cf_sql_integer">,
            <cfqueryparam value="#session.username#" cfsqltype="cf_sql_varchar">,
            <cfqueryparam value="#form.field_name#"  cfsqltype="cf_sql_varchar">,
            <cfqueryparam value="#oldValue#"         cfsqltype="cf_sql_varchar">,
            <cfqueryparam value="#form.new_value#"   cfsqltype="cf_sql_varchar">,
            <cfqueryparam value="Pending"            cfsqltype="cf_sql_varchar">,
            <cfqueryparam value="#now()#"            cfsqltype="cf_sql_timestamp">
        )
    </cfquery>
    <cfset successMsg = "Request submitted successfully!">
</cfif>

<!--- APPROVE REQUEST --->
<cfif structKeyExists(url, "approve") AND session.isAdmin>
    <cfquery name="getReq" datasource="#application.dsn#">
        SELECT * FROM customer_requests
        WHERE id = <cfqueryparam value="#url.approve#" cfsqltype="cf_sql_integer">
    </cfquery>
    <cfquery datasource="#application.dsn#">
        UPDATE customers
        SET #getReq.field_name# = <cfqueryparam value="#getReq.new_value#" cfsqltype="cf_sql_varchar">
        WHERE id = <cfqueryparam value="#getReq.customer_id#" cfsqltype="cf_sql_integer">
    </cfquery>
    <cfquery datasource="#application.dsn#">
        UPDATE customer_requests
        SET status      = 'Approved',
            reviewed_at = <cfqueryparam value="#now()#"            cfsqltype="cf_sql_timestamp">,
            reviewed_by = <cfqueryparam value="#session.username#" cfsqltype="cf_sql_varchar">
        WHERE id = <cfqueryparam value="#url.approve#" cfsqltype="cf_sql_integer">
    </cfquery>
    <cflocation url="index.cfm?module=customerrequests" addtoken="false">
</cfif>

<!--- REJECT REQUEST --->
<cfif structKeyExists(url, "reject") AND session.isAdmin>
    <cfquery datasource="#application.dsn#">
        UPDATE customer_requests
        SET status      = 'Rejected',
            reviewed_at = <cfqueryparam value="#now()#"            cfsqltype="cf_sql_timestamp">,
            reviewed_by = <cfqueryparam value="#session.username#" cfsqltype="cf_sql_varchar">
        WHERE id = <cfqueryparam value="#url.reject#" cfsqltype="cf_sql_integer">
    </cfquery>
    <cflocation url="index.cfm?module=customerrequests" addtoken="false">
</cfif>

<!--- GET ALL CUSTOMERS --->
<cfquery name="getCustomers" datasource="#application.dsn#">
    SELECT id, name FROM customers ORDER BY name ASC
</cfquery>

<!--- GET ALL DEPARTMENTS --->
<cfquery name="getDepts" datasource="#application.dsn#">
    SELECT name FROM departments ORDER BY name ASC
</cfquery>

<!--- GET ALL REQUESTS --->
<cfquery name="getRequests" datasource="#application.dsn#">
    SELECT
        cr.id,
        cr.customer_id,
        c.name        AS customer_name,
        cr.requested_by,
        cr.field_name,
        cr.old_value,
        cr.new_value,
        cr.status,
        cr.requested_at,
        cr.reviewed_at,
        cr.reviewed_by
    FROM       customer_requests cr
    JOIN       customers         c ON c.id = cr.customer_id
    ORDER BY   cr.requested_at DESC
</cfquery>

<div style="max-width:1000px; margin:2rem auto; padding:0 1rem;">

    <h2 style="margin-bottom:1.5rem;">Customer Update Requests</h2>

    <cfif structKeyExists(variables, "successMsg")>
        <p class="success-msg"><cfoutput>#successMsg#</cfoutput></p>
    </cfif>

    <!--- SUBMIT REQUEST FORM --->
    <div style="background:white; padding:2rem; border-radius:1rem;
                margin-bottom:2rem; box-shadow:0 2px 4px rgba(0,0,0,0.05);">
        <h3 style="margin-top:0;">Submit Update Request</h3>
        <form method="post">

            <label>Customer</label>
            <select name="customer_id"
                    style="width:100%; padding:0.7rem 1rem;
                           border:1px solid ##e2e8f0; border-radius:0.5rem;
                           font-size:0.95rem; background:##f8fafc;
                           color:##1e293b; margin-bottom:1rem;" required>
                <option value="">-- Select Customer --</option>
                <cfoutput query="getCustomers">
                    <option value="#id#">#encodeForHTML(name)#</option>
                </cfoutput>
            </select>

            <label>Field to Update</label>
            <select name="field_name" id="fieldSelect"
                    onchange="updateValueField()"
                    style="width:100%; padding:0.7rem 1rem;
                           border:1px solid ##e2e8f0; border-radius:0.5rem;
                           font-size:0.95rem; background:##f8fafc;
                           color:##1e293b; margin-bottom:1rem;" required>
                <option value="">-- Select Field --</option>
                <option value="name">Name</option>
                <option value="email">Email</option>
                <option value="phone">Phone</option>
                <option value="department">Department</option>
            </select>

            <label>New Value</label>

            <!--- TEXT INPUT --->
            <input type="text" id="newValueText"
                   placeholder="Enter new name"
                   style="display:block;">

            <!--- EMAIL INPUT --->
            <input type="email" id="newValueEmail"
                   placeholder="Enter new email"
                   style="display:none;">

            <!--- PHONE INPUT --->
            <input type="text" id="newValuePhone"
                   placeholder="Enter 10 digit phone number"
                   maxlength="10"
                   oninput="this.value = this.value.replace(/[^0-9]/g, '').slice(0,10)"
                   style="display:none;">

            <!--- DEPARTMENT DROPDOWN --->
            <select id="newValueDept"
                    style="width:100%; padding:0.7rem 1rem;
                           border:1px solid ##e2e8f0; border-radius:0.5rem;
                           font-size:0.95rem; background:##f8fafc;
                           color:##1e293b; margin-bottom:1rem; display:none;">
                <option value="">-- Select Department --</option>
                <cfoutput query="getDepts">
                    <option value="#encodeForHTML(name)#">#encodeForHTML(name)#</option>
                </cfoutput>
            </select>

            <!--- HIDDEN FIELD TO SUBMIT VALUE --->
            <input type="hidden" name="new_value" id="newValueHidden">

            <button type="submit" name="submitBtn" class="btn"
                    style="margin-top:0.5rem;">
                Submit Request
            </button>
        </form>
    </div>

    <!--- REQUESTS TABLE --->
    <table>
        <thead>
            <tr>
                <th>No</th>
                <th>Customer</th>
                <th>Requested By</th>
                <th>Field</th>
                <th>Old Value</th>
                <th>New Value</th>
                <th>Status</th>
                <th>Requested At</th>
                <cfif session.isAdmin>
                    <th>Actions</th>
                </cfif>
            </tr>
        </thead>
        <tbody>
            <cfoutput query="getRequests">
            <tr>
                <td style="color:##94a3b8;">#currentRow#</td>
                <td><b>#encodeForHTML(customer_name)#</b></td>
                <td style="color:##64748b;">#encodeForHTML(requested_by)#</td>
                <td style="text-transform:capitalize;">#encodeForHTML(field_name)#</td>
                <td style="color:##ef4444;">#encodeForHTML(old_value)#</td>
                <td style="color:##22c55e;"><b>#encodeForHTML(new_value)#</b></td>
                <td>
                    <cfif status EQ "Pending">
                        <span class="badge badge-update">Pending</span>
                    <cfelseif status EQ "Approved">
                        <span class="badge badge-active">Approved</span>
                    <cfelse>
                        <span class="badge badge-inactive">Rejected</span>
                    </cfif>
                </td>
                <td style="color:##64748b; font-size:0.8rem;">
                    #dateTimeFormat(requested_at, "mmm dd, yyyy HH:nn")#
                </td>
                <cfif session.isAdmin>
                    <td>
                        <cfif status EQ "Pending">
                            <a href="index.cfm?module=customerrequests&approve=#id#"
                               style="color:##22c55e; font-weight:bold;
                                      text-decoration:none; margin-right:10px;"
                               onclick="return confirm('Approve this request?');">
                                Approve
                            </a>
                            <a href="index.cfm?module=customerrequests&reject=#id#"
                               style="color:red; font-weight:bold; text-decoration:none;"
                               onclick="return confirm('Reject this request?');">
                                Reject
                            </a>
                        <cfelse>
                            <span style="color:##94a3b8; font-size:0.8rem;">
                                #encodeForHTML(status)# by #encodeForHTML(reviewed_by)#
                            </span>
                        </cfif>
                    </td>
                </cfif>
            </tr>
            </cfoutput>
            <cfif getRequests.recordCount EQ 0>
                <tr>
                    <td colspan="<cfif session.isAdmin>9<cfelse>8</cfif>"
                        style="text-align:center; color:##94a3b8; padding:2rem;">
                        No requests found.
                    </td>
                </tr>
            </cfif>
        </tbody>
    </table>

</div>

<script>
function updateValueField() {
    var field = document.getElementById("fieldSelect").value;

    document.getElementById("newValueText").style.display  = "none";
    document.getElementById("newValueEmail").style.display = "none";
    document.getElementById("newValuePhone").style.display = "none";
    document.getElementById("newValueDept").style.display  = "none";

    if (field === "name")       document.getElementById("newValueText").style.display  = "block";
    if (field === "email")      document.getElementById("newValueEmail").style.display = "block";
    if (field === "phone")      document.getElementById("newValuePhone").style.display = "block";
    if (field === "department") document.getElementById("newValueDept").style.display  = "block";
}

document.querySelector("form").addEventListener("submit", function() {
    var field = document.getElementById("fieldSelect").value;
    var value = "";

    if (field === "name")       value = document.getElementById("newValueText").value;
    if (field === "email")      value = document.getElementById("newValueEmail").value;
    if (field === "phone")      value = document.getElementById("newValuePhone").value;
    if (field === "department") value = document.getElementById("newValueDept").value;

    document.getElementById("newValueHidden").value = value;
});
</script>
