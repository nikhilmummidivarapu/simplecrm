<cfset action = request.action>
<cfset id     = request.id>

<cfif structKeyExists(url, "export") AND url.export EQ "pdf">
    <cfinclude template="../views/customerspage.cfm">
    <cfabort>
</cfif>

<cfswitch expression="#action#">
    <cfcase value="index,list">
        <cfinclude template="../views/customerspage.cfm">
    </cfcase>
    <cfcase value="edit">
        <cfset url.edit = id>
        <cfinclude template="../views/customerspage.cfm">
    </cfcase>
    <cfcase value="delete">
        <cfset url.delete = id>
        <cfinclude template="../views/customerspage.cfm">
    </cfcase>
    <cfdefaultcase>
        <cfinclude template="../views/customerspage.cfm">
    </cfdefaultcase>
</cfswitch>