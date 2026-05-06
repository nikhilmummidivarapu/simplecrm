<cfcontent type="application/json">

<cfset method = cgi.request_method>
<cfset id     = structKeyExists(url, "id")     ? val(url.id)      : 0>
<cfset search = structKeyExists(url, "search") ? trim(url.search) : "">

<cftry>

    <!--- GET --->
    <cfif method EQ "GET">
        <cfif id GT 0>
            <!--- Get single customer by ID --->
            <cfset q = application.controller.fetchCustomers()>
            <cfquery name="q" datasource="#application.dsn#">
                SELECT * FROM customers
                WHERE id = <cfqueryparam value="#id#" cfsqltype="cf_sql_integer">
            </cfquery>
            <cfif q.recordCount>
                <cfoutput>#serializeJSON(q)#</cfoutput>
            <cfelse>
                <cfoutput>#serializeJSON({ success: false, message: "Customer not found." })#</cfoutput>
            </cfif>
        <cfelse>
            <!--- Get all customers or search --->
            <cfif len(search)>
                <cfquery name="q" datasource="#application.dsn#">
                    SELECT * FROM customers
                    WHERE name       LIKE <cfqueryparam value="%#search#%" cfsqltype="cf_sql_varchar">
                       OR email      LIKE <cfqueryparam value="%#search#%" cfsqltype="cf_sql_varchar">
                       OR department LIKE <cfqueryparam value="%#search#%" cfsqltype="cf_sql_varchar">
                    ORDER BY created_at DESC
                </cfquery>
            <cfelse>
                <cfset q = application.controller.fetchCustomers()>
            </cfif>
            <cfoutput>#serializeJSON(q)#</cfoutput>
        </cfif>
    </cfif>

    <!--- POST - Create customer --->
    <cfif method EQ "POST">
        <cfset body   = deserializeJSON(toString(getHttpRequestData().content))>
        <cfset result = application.controller.createCustomer(body)>
        <cfif len(trim(result)) LT 11>
            <cfoutput>#serializeJSON({ success: true, message: "Customer created." })#</cfoutput>
        <cfelse>
            <cfoutput>#serializeJSON({ success: false, message: "#result#" })#</cfoutput>
        </cfif>
    </cfif>

    <!--- PUT - Update customer --->
    <cfif method EQ "PUT">
        <cfset body      = deserializeJSON(toString(getHttpRequestData().content))>
        <cfset body["id"] = id>
        <cfset result    = application.controller.editCustomer(body)>
        <cfif len(trim(result)) LT 11>
            <cfoutput>#serializeJSON({ success: true, message: "Customer updated." })#</cfoutput>
        <cfelse>
            <cfoutput>#serializeJSON({ success: false, message: "#result#" })#</cfoutput>
        </cfif>
    </cfif>

    <!--- DELETE - Delete customer --->
    <cfif method EQ "DELETE">
        <cfset result = application.controller.deleteCustomer(id)>
        <cfif NOT len(trim(result))>
            <cfoutput>#serializeJSON({ success: true, message: "Customer deleted." })#</cfoutput>
        <cfelse>
            <cfoutput>#serializeJSON({ success: false, message: "#result#" })#</cfoutput>
        </cfif>
    </cfif>

    <cfcatch type="any">
        <cfoutput>#serializeJSON({ success: false, message: "Error: #cfcatch.message#" })#</cfoutput>
    </cfcatch>

</cftry>

<cfabort>