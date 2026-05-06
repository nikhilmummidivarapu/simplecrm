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
        <cfinclude template="views/login.cfm">
    </cfcase>
    <cfcase value="register">
        <cfinclude template="views/register.cfm">
    </cfcase>
    <cfcase value="admin">
        <cfinclude template="views/admin.cfm">
    </cfcase>
    <cfcase value="profile">
        <cfinclude template="views/profile.cfm">
    </cfcase>
    <cfcase value="users">
        <cfinclude template="views/users.cfm">
    </cfcase>
    <cfcase value="department">
        <cfinclude template="views/department.cfm">
    </cfcase>
    <cfcase value="customerrequests">
        <cfinclude template="views/customerrequests.cfm">
    </cfcase>
    <cfdefaultcase>
        <cfinclude template="views/dashboard.cfm">
    </cfdefaultcase>
</cfswitch>