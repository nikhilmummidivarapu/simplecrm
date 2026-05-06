<cfcontent type="application/json">

<cfset method = cgi.request_method>
<cfset id     = structKeyExists(url, "id") ? val(url.id) : 0>

<cftry>

    <!--- GET --->
    <cfif method EQ "GET">
        <cfif id GT 0>
            <!--- Get single request by ID --->
            <cfquery name="q" datasource="#application.dsn#">
                SELECT * FROM requests
                WHERE id = <cfqueryparam value="#id#" cfsqltype="cf_sql_integer">
            </cfquery>
            <cfif q.recordCount>
                <cfoutput>#serializeJSON(q)#</cfoutput>
            <cfelse>
                <cfoutput>#serializeJSON({ success: false, message: "Request not found." })#</cfoutput>
            </cfif>
        <cfelse>
            <!--- Get all requests via controller --->
            <cfset q = application.controller.fetchRequests()>
            <cfoutput>#serializeJSON(q)#</cfoutput>
        </cfif>
    </cfif>

    <!--- POST - Create request via controller --->
    <cfif method EQ "POST">
        <cfset body = deserializeJSON(toString(getHttpRequestData().content))>
        <cfset info = {
            title       : structKeyExists(body, "title")       ? trim(body.title)       : "",
            description : structKeyExists(body, "description") ? trim(body.description) : "",
            department  : structKeyExists(body, "department")  ? trim(body.department)  : ""
        }>
        <cfset result = application.controller.createRequest(info)>
        <cfif len(trim(result)) LT 11>
            <cfoutput>#serializeJSON({ success: true,  message: "Request created." })#</cfoutput>
        <cfelse>
            <cfoutput>#serializeJSON({ success: false, message: "#result#" })#</cfoutput>
        </cfif>
    </cfif>

    <!--- PUT - Update request via direct query (controller has no editRequest) --->
    <cfif method EQ "PUT">
        <cfset body = deserializeJSON(toString(getHttpRequestData().content))>
        <cfif id GT 0>
            <cfquery datasource="#application.dsn#">
                UPDATE requests
                SET title       = <cfqueryparam value="#structKeyExists(body, 'title')       ? trim(body.title)       : ''#" cfsqltype="cf_sql_varchar">,
                    description = <cfqueryparam value="#structKeyExists(body, 'description') ? trim(body.description) : ''#" cfsqltype="cf_sql_longvarchar">,
                    department  = <cfqueryparam value="#structKeyExists(body, 'department')  ? trim(body.department)  : ''#" cfsqltype="cf_sql_varchar">
                WHERE id = <cfqueryparam value="#id#" cfsqltype="cf_sql_integer">
            </cfquery>
            <cfoutput>#serializeJSON({ success: true, message: "Request updated." })#</cfoutput>
        <cfelse>
            <cfoutput>#serializeJSON({ success: false, message: "Invalid request ID." })#</cfoutput>
        </cfif>
    </cfif>

    <!--- DELETE - Delete request via direct query (controller has no deleteRequest) --->
    <cfif method EQ "DELETE">
        <cfif id GT 0>
            <cfquery datasource="#application.dsn#">
                DELETE FROM requests
                WHERE id = <cfqueryparam value="#id#" cfsqltype="cf_sql_integer">
            </cfquery>
            <cfoutput>#serializeJSON({ success: true, message: "Request deleted." })#</cfoutput>
        <cfelse>
            <cfoutput>#serializeJSON({ success: false, message: "Invalid request ID." })#</cfoutput>
        </cfif>
    </cfif>

    <cfcatch type="any">
        <cfoutput>#serializeJSON({ success: false, message: "Error: #cfcatch.message#" })#</cfoutput>
    </cfcatch>

</cftry>

<cfabort>