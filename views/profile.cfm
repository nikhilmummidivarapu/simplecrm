
<cfset request.pageTitle = "My Profile | CRM">

<!--- PATHS --->
<cfset uploadDir   = "C:\ColdFusion2025\cfusion\wwwroot\coldfusfiles\simplecrm\uploads\">
<cfset webBasePath = "/coldfusfiles/simplecrm/uploads/">

<!--- CREATE FOLDER IF NOT EXISTS --->
<cfif NOT directoryExists(uploadDir)>
    <cfdirectory action="create" directory="#uploadDir#">
</cfif>

<!--- HANDLE UPLOAD --->
<cfif structKeyExists(form, "uploadBtn")>
    <cfset allowedTypes = "jpg,jpeg,png,gif,webp">
    <cftry>
        <cffile
            action="upload"
            filefield="profilePic"
            destination="#uploadDir#"
            nameconflict="makeunique"
            accept="image/jpeg,image/png,image/gif,image/webp">

        <cfset fileExt = lCase(listLast(cffile.serverFile, "."))>

        <cfif NOT listFind(allowedTypes, fileExt)>
            <cffile action="delete" file="#uploadDir##cffile.serverFile#">
            <cfset errorMsg = "Only JPG, PNG, GIF or WEBP files allowed.">
        <cfelse>
            <cfset newFileName = "user_#session.userID#.#fileExt#">
            <cfset newFilePath = uploadDir & newFileName>

            <!--- Delete old file if exists --->
            <cfif fileExists(newFilePath)>
                <cffile action="delete" file="#newFilePath#">
            </cfif>

            <!--- Rename to final filename --->
            <cffile action="rename"
                    source="#uploadDir##cffile.serverFile#"
                    destination="#newFilePath#">

            <!--- Resize to 200x200 --->
            <cfimage
                action="resize"
                source="#newFilePath#"
                destination="#newFilePath#"
                width="200"
                height="200"
                overwrite="true">

            <!--- Save full web path to DB --->
            <cfquery datasource="#application.dsn#">
                UPDATE users
                SET profile_pic = <cfqueryparam value="#webBasePath##newFileName#" cfsqltype="cf_sql_varchar">
                WHERE id = <cfqueryparam value="#session.userID#" cfsqltype="cf_sql_integer">
            </cfquery>

            <!--- Log activity --->
            <cfquery datasource="#application.dsn#">
                INSERT INTO activity_log (username, action, record_id, record_title, log_time)
                VALUES (
                    <cfqueryparam value="#session.username#"      cfsqltype="cf_sql_varchar">,
                    <cfqueryparam value="UPDATE"                  cfsqltype="cf_sql_varchar">,
                    <cfqueryparam value="#session.userID#"        cfsqltype="cf_sql_integer">,
                    <cfqueryparam value="Profile Picture Updated" cfsqltype="cf_sql_varchar">,
                    <cfqueryparam value="#now()#"                 cfsqltype="cf_sql_timestamp">
                )
            </cfquery>

            <cfset successMsg = "Profile picture updated successfully!">
        </cfif>

        <cfcatch type="any">
            <cfset errorMsg = "Upload failed: #cfcatch.message# | #cfcatch.detail#">
        </cfcatch>
    </cftry>
</cfif>

<!--- HANDLE REMOVE --->
<cfif structKeyExists(url, "removePic")>
    <cfquery name="getPic" datasource="#application.dsn#">
        SELECT profile_pic FROM users
        WHERE id = <cfqueryparam value="#session.userID#" cfsqltype="cf_sql_integer">
    </cfquery>

    <cfif getPic.recordCount AND len(trim(getPic.profile_pic))>
        <cfset diskFileName = listLast(getPic.profile_pic, "/")>
        <cfset fullDiskPath = uploadDir & diskFileName>
        <cfif fileExists(fullDiskPath)>
            <cffile action="delete" file="#fullDiskPath#">
        </cfif>
    </cfif>

    <cfquery datasource="#application.dsn#">
        UPDATE users SET profile_pic = NULL
        WHERE id = <cfqueryparam value="#session.userID#" cfsqltype="cf_sql_integer">
    </cfquery>

    <cflocation url="index.cfm?module=profile" addtoken="false">
</cfif>

<!--- GET CURRENT USER DATA --->
<cfquery name="getUser" datasource="#application.dsn#">
    SELECT username, email, profile_pic, created_at, is_admin
    FROM users
    WHERE id = <cfqueryparam value="#session.userID#" cfsqltype="cf_sql_integer">
</cfquery>

<div style="max-width:600px; margin:2rem auto; padding:0 1rem;">

    <h2 style="margin-bottom:0.25rem;">My Profile</h2>
    <p style="color:#64748b; margin-top:0; margin-bottom:1.5rem;">
        Manage your profile picture and account info
    </p>

    <cfif structKeyExists(variables, "successMsg")>
        <p class="success-msg"><cfoutput>#successMsg#</cfoutput></p>
    </cfif>
    <cfif structKeyExists(variables, "errorMsg")>
        <p class="error-msg"><cfoutput>#errorMsg#</cfoutput></p>
    </cfif>

    <!--- PROFILE PICTURE CARD --->
    <div class="profile-card">
        <h3 style="margin-top:0; margin-bottom:1.5rem;">Profile Picture</h3>

        <div class="profile-pic-wrapper">
            <cfif len(trim(getUser.profile_pic))>
                <cfoutput>
                <img src="#encodeForHTML(getUser.profile_pic)#"
                     class="profile-pic-large"
                     id="previewImg"
                     onerror="this.outerHTML='<div class=\'profile-pic-placeholder\' id=\'previewImg\'>#uCase(left(session.username,1))#</div>'">
                </cfoutput>
            <cfelse>
                <div class="profile-pic-placeholder" id="previewImg">
                    <cfoutput>#uCase(left(session.username, 1))#</cfoutput>
                </div>
            </cfif>
        </div>

        <form method="post" enctype="multipart/form-data">
            <div class="upload-area"
                 onclick="document.getElementById('profilePic').click()">
                <div style="font-size:2.5rem; margin-bottom:0.5rem;">&#128247;</div>
                <p style="margin:0; font-weight:600; color:#2563eb; font-size:0.95rem;">
                    Click to choose an image
                </p>
                <p style="margin:0.35rem 0 0 0; font-size:0.8rem; color:#94a3b8;">
                    JPG, PNG, GIF or WEBP &mdash; automatically resized to 200x200
                </p>
            </div>

            <input type="file" name="profilePic" id="profilePic"
                   accept="image/*" style="display:none;"
                   onchange="previewImage(this)">

            <div id="fileNameDisplay"
                 style="text-align:center; font-size:0.85rem; color:#64748b;
                        margin-top:0.5rem; display:none;">
            </div>

            <button type="submit" name="uploadBtn" class="btn" style="margin-top:1rem;">
                Upload &amp; Save Profile Picture
            </button>
        </form>

        <cfif len(trim(getUser.profile_pic))>
            <a href="index.cfm?module=profile&removePic=1"
               onclick="return confirm('Remove your profile picture?');"
               style="display:block; text-align:center; margin-top:0.75rem;
                      font-size:0.85rem; color:#ef4444; text-decoration:none;">
               Remove Current Picture
            </a>
        </cfif>
    </div>

    <!--- ACCOUNT INFO CARD --->
    <div class="profile-card">
        <h3 style="margin-top:0; margin-bottom:1rem;">Account Information</h3>
        <cfoutput>
        <div class="info-row">
            <span class="info-label">Username</span>
            <span class="info-value"><b>#encodeForHTML(getUser.username)#</b></span>
        </div>
        <div class="info-row">
            <span class="info-label">Email</span>
            <span class="info-value">#encodeForHTML(getUser.email)#</span>
        </div>
        <div class="info-row">
            <span class="info-label">Member Since</span>
            <span class="info-value">#dateTimeFormat(getUser.created_at, "mmm dd, yyyy")#</span>
        </div>
        <div class="info-row">
            <span class="info-label">Role</span>
            <span class="info-value">
                <cfif session.isAdmin>
                    <span class="badge badge-create">Admin</span>
                <cfelse>
                    <span class="badge badge-inactive">User</span>
                </cfif>
            </span>
        </div>
        </cfoutput>
    </div>

</div>

<script>
function previewImage(input) {
    if (input.files && input.files[0]) {
        var reader = new FileReader();
        reader.onload = function(e) {
            var preview = document.getElementById('previewImg');
            if (preview.tagName === 'IMG') {
                preview.src = e.target.result;
            } else {
                var img = document.createElement('img');
                img.src = e.target.result;
                img.className = 'profile-pic-large';
                img.id = 'previewImg';
                preview.parentNode.replaceChild(img, preview);
            }
        };
        reader.readAsDataURL(input.files[0]);
        var display = document.getElementById('fileNameDisplay');
        display.style.display = 'block';
        display.textContent = 'Selected: ' + input.files[0].name;
    }
}
</script>