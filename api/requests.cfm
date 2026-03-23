<cfcontent type="application/json">
<cfset method = cgi.request_method>
<cfset id     = structKeyExists(url, "id") ? url.id : 0>

<!--- GET --->
<cfif method EQ "GET">
    <cfif id GT 0>
        <cfquery name="q" datasource="simpleCRM_DSN">
            SELECT * FROM requests
            WHERE id = <cfqueryparam value="#id#" cfsqltype="cf_sql_integer">
        </cfquery>
        <cfif q.recordCount>
            <cfoutput>#serializeJSON(q)#</cfoutput>
        <cfelse>
            <cfoutput>#serializeJSON({ success: false, message: "Request not found." })#</cfoutput>
        </cfif>
    <cfelse>
        <cfquery name="q" datasource="simpleCRM_DSN">
            SELECT * FROM requests ORDER BY created_at DESC
        </cfquery>
        <cfoutput>#serializeJSON(q)#</cfoutput>
    </cfif>
</cfif>

<!--- POST --->
<cfif method EQ "POST">
    <cfset body = deserializeJSON(toString(getHttpRequestData().content))>
    <cfquery datasource="simpleCRM_DSN">
        INSERT INTO requests (title, description, department, created_at)
        VALUES (
            <cfqueryparam value="#body.title#"             cfsqltype="cf_sql_varchar">,
            <cfqueryparam value="#body.description ?: ''#" cfsqltype="cf_sql_longvarchar">,
            <cfqueryparam value="#body.department  ?: ''#" cfsqltype="cf_sql_varchar">,
            <cfqueryparam value="#now()#"                  cfsqltype="cf_sql_timestamp">
        )
    </cfquery>
    <cfoutput>#serializeJSON({ success: true, message: "Request created." })#</cfoutput>
</cfif>

<!--- PUT --->
<cfif method EQ "PUT">
    <cfset body = deserializeJSON(toString(getHttpRequestData().content))>
    <cfquery datasource="simpleCRM_DSN">
        UPDATE requests
        SET title       = <cfqueryparam value="#body.title#"             cfsqltype="cf_sql_varchar">,
            description = <cfqueryparam value="#body.description ?: ''#" cfsqltype="cf_sql_longvarchar">,
            department  = <cfqueryparam value="#body.department  ?: ''#" cfsqltype="cf_sql_varchar">
        WHERE id = <cfqueryparam value="#id#" cfsqltype="cf_sql_integer">
    </cfquery>
    <cfoutput>#serializeJSON({ success: true, message: "Request updated." })#</cfoutput>
</cfif>

<!--- DELETE --->
<cfif method EQ "DELETE">
    <cfquery datasource="simpleCRM_DSN">
        DELETE FROM requests
        WHERE id = <cfqueryparam value="#id#" cfsqltype="cf_sql_integer">
    </cfquery>
    <cfoutput>#serializeJSON({ success: true, message: "Request deleted." })#</cfoutput>
</cfif>
