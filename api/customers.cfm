<cfcontent type="application/json">
<cfset service = createObject("component", "coldfusfiles.simplecrm.CustomerService")>
<cfset method  = cgi.request_method>
<cfset id      = structKeyExists(url, "id")     ? url.id          : 0>
<cfset search  = structKeyExists(url, "search") ? trim(url.search) : "">

<!--- GET --->
<cfif method EQ "GET">
    <cfif id GT 0>
        <cfquery name="q" datasource="simpleCRM_DSN">
            SELECT * FROM customers
            WHERE id = <cfqueryparam value="#id#" cfsqltype="cf_sql_integer">
        </cfquery>
        <cfif q.recordCount>
            <cfoutput>#serializeJSON(q)#</cfoutput>
        <cfelse>
            <cfoutput>#serializeJSON({ success: false, message: "Not found." })#</cfoutput>
        </cfif>
    <cfelse>
        <cfif len(search)>
            <cfquery name="q" datasource="simpleCRM_DSN">
                SELECT * FROM customers
                WHERE name       LIKE <cfqueryparam value="%#search#%" cfsqltype="cf_sql_varchar">
                   OR email      LIKE <cfqueryparam value="%#search#%" cfsqltype="cf_sql_varchar">
                   OR department LIKE <cfqueryparam value="%#search#%" cfsqltype="cf_sql_varchar">
                ORDER BY created_at DESC
            </cfquery>
        <cfelse>
            <cfquery name="q" datasource="simpleCRM_DSN">
                SELECT * FROM customers
                ORDER BY created_at DESC
            </cfquery>
        </cfif>
        <cfoutput>#serializeJSON(q)#</cfoutput>
    </cfif>
</cfif>

<!--- POST --->
<cfif method EQ "POST">
    <cfset body = deserializeJSON(toString(getHttpRequestData().content))>
    <cfset service.addCustomer(body)>
    <cfoutput>#serializeJSON({ success: true, message: "Customer created." })#</cfoutput>
</cfif>

<!--- PUT --->
<cfif method EQ "PUT">
    <cfset body = deserializeJSON(toString(getHttpRequestData().content))>
    <cfset service.updateCustomer(id, body)>
    <cfoutput>#serializeJSON({ success: true, message: "Customer updated." })#</cfoutput>
</cfif>

<!--- DELETE --->
<cfif method EQ "DELETE">
    <cfset service.deleteCustomer(id)>
    <cfoutput>#serializeJSON({ success: true, message: "Customer deleted." })#</cfoutput>
</cfif>

<cfabort>