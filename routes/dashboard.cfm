<cfset action = request.action>
<cfset id     = request.id>

<cfswitch expression="#action#">
    <cfcase value="index,list">
        <cfinclude template="../views/dashboard.cfm">
    </cfcase>
    <cfcase value="edit">
        <cfset url.edit = id>
        <cfinclude template="../views/dashboard.cfm">
    </cfcase>
    <cfcase value="delete">
        <cfset url.delete = id>
        <cfinclude template="../views/dashboard.cfm">
    </cfcase>
    <cfdefaultcase>
        <cfinclude template="../views/dashboard.cfm">
    </cfdefaultcase>
</cfswitch>