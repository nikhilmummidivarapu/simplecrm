<cfset module = structKeyExists(url, "module") ? lCase(trim(url.module)) : "dashboard">
<cfset action = structKeyExists(url, "action") ? lCase(trim(url.action)) : "index">
<cfset id     = structKeyExists(url, "id")     ? url.id                  : 0>

<cfset request.module = module>
<cfset request.action = action>
<cfset request.id     = id>

<cfswitch expression="#module#">
    <cfcase value="customers">
        <cfinclude template="routes/customers.cfm">
    </cfcase>
    <cfcase value="dashboard">
        <cfinclude template="routes/dashboard.cfm">
    </cfcase>
    <cfcase value="login">
        <cfinclude template="login.cfm">
    </cfcase>
    <cfcase value="register">
        <cfinclude template="register.cfm">
    </cfcase>
    <cfcase value="admin">
        <cfinclude template="modules/admin.cfm">
    </cfcase>
    <cfcase value="profile">
        <cfinclude template="modules/profile.cfm">
    </cfcase>
    <cfcase value="users">
        <cfinclude template="modules/users.cfm">
    </cfcase>
    <cfcase value="department">
        <cfinclude template="modules/department.cfm">
    </cfcase>
    <cfcase value="customerrequests">
        <cfinclude template="modules/customerrequests.cfm">
    </cfcase>
    <cfdefaultcase>
        <cfinclude template="modules/dashboard.cfm">
    </cfdefaultcase>
</cfswitch>