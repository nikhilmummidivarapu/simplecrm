<!DOCTYPE html>
<html lang="en">
<head>
    <title><cfif structKeyExists(request, "pageTitle")><cfoutput>#request.pageTitle#</cfoutput><cfelse>CRM</cfif></title>
    <link rel="stylesheet" href="styles/style.css">
    <meta http-equiv="Cache-Control" content="no-cache, no-store, must-revalidate">
    <meta http-equiv="Pragma" content="no-cache">
    <meta http-equiv="Expires" content="0">
</head>
<body>

<cfif structKeyExists(session, "loggedIn") AND session.loggedIn>

    <!--- GET DEPARTMENTS FOR DROPDOWNS --->
    <cfquery name="getNavDepts" datasource="#application.dsn#">
        SELECT name FROM departments ORDER BY name ASC
    </cfquery>

    <!--- GET PROFILE PIC --->
    <cfquery name="getNavPic" datasource="#application.dsn#">
        SELECT profile_pic FROM users
        WHERE id = <cfqueryparam value="#session.userID#" cfsqltype="cf_sql_integer">
    </cfquery>

    <!--- SET PROFILE PIC PATH --->
    <cfset navPicPath = "">
    <cfif getNavPic.recordCount AND len(trim(getNavPic.profile_pic))>
        <cfset navPicPath = trim(getNavPic.profile_pic)>
    </cfif>

    <nav class="navbar">
        <a href="index.cfm?module=dashboard" class="nav-brand">CRM</a>
        <div style="display:flex; align-items:center; gap:0.75rem;">
            <a href="index.cfm?module=profile" style="text-decoration:none;">
                <cfif len(navPicPath)>
                    <cfoutput>
                    <img src="#encodeForHTML(navPicPath)#"
                         class="nav-avatar"
                         onerror="this.outerHTML='<div class=\'nav-avatar-placeholder\'>#uCase(left(session.username, 1))#</div>'">
                    </cfoutput>
                <cfelse>
                    <div class="nav-avatar-placeholder">
                        <cfoutput>#uCase(left(session.username, 1))#</cfoutput>
                    </div>
                </cfif>
            </a>
            <span>Hi, <b><cfoutput>#encodeForHTML(session.username)#</cfoutput></b></span>
            <button id="menuBtn" onclick="toggleMenu()"
                    style="background:none; border:none; padding:0.35rem 0.85rem;
                           cursor:pointer; font-size:0.9rem; color:#475569;
                           font-family:inherit;">
                Menu
            </button>
        </div>
    </nav>

    <!--- DROPDOWN MENU --->
    <div id="navMenu"
         style="display:none; position:fixed; top:62px; right:1rem;
                background:white; border:1px solid ##e2e8f0; border-radius:0.75rem;
                box-shadow:0 4px 12px rgba(0,0,0,0.1); padding:0.5rem;
                z-index:999; min-width:180px; flex-direction:column; gap:0.25rem;">

        <a href="index.cfm?module=profile"
           style="display:block; padding:0.6rem 0.9rem; border-radius:0.5rem;
                  text-decoration:none; color:#334155; font-size:0.9rem;">
            My Profile
        </a>

        <cfif structKeyExists(session, "isAdmin") AND session.isAdmin>
            <hr style="border:none; border-top:1px solid ##f1f5f9; margin:0.25rem 0;">
            <a href="index.cfm?module=customers"
               style="display:block; padding:0.6rem 0.9rem; border-radius:0.5rem;
                      text-decoration:none; color:#2563eb; font-size:0.9rem; font-weight:600;">
                Customers
            </a>
            <a href="index.cfm?module=customerrequests"
               style="display:block; padding:0.6rem 0.9rem; border-radius:0.5rem;
                      text-decoration:none; color:#2563eb; font-size:0.9rem; font-weight:600;">
                Customer Requests
            </a>
            <a href="index.cfm?module=department"
               style="display:block; padding:0.6rem 0.9rem; border-radius:0.5rem;
                      text-decoration:none; color:#2563eb; font-size:0.9rem; font-weight:600;">
                Departments
            </a>
            <a href="index.cfm?module=users"
               style="display:block; padding:0.6rem 0.9rem; border-radius:0.5rem;
                      text-decoration:none; color:#2563eb; font-size:0.9rem; font-weight:600;">
                Registered Users
            </a>
            <a href="index.cfm?module=admin"
               style="display:block; padding:0.6rem 0.9rem; border-radius:0.5rem;
                      text-decoration:none; color:#2563eb; font-size:0.9rem; font-weight:600;">
                Admin Panel
            </a>
        </cfif>

        <hr style="border:none; border-top:1px solid ##f1f5f9; margin:0.25rem 0;">
        <a href="index.cfm?logout=true"
           style="display:block; padding:0.6rem 0.9rem; border-radius:0.5rem;
                  text-decoration:none; color:#991b1b; font-size:0.9rem; font-weight:600;">
            Logout
        </a>
    </div>

</cfif>