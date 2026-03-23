<!--- LOGIN --->
<cfif structKeyExists(form, "loginBtn")>
    <cfquery name="qLogin" datasource="#application.dsn#">
        SELECT id, username, is_admin
        FROM users
        WHERE username  = <cfqueryparam value="#form.username#" cfsqltype="cf_sql_varchar">
          AND password  = <cfqueryparam value="#form.password#" cfsqltype="cf_sql_varchar">
          AND is_active = 1
    </cfquery>

    <cfif qLogin.recordCount>
        <cfset session.loggedIn  = true>
        <cfset session.userID    = qLogin.id>
        <cfset session.username  = qLogin.username>
        <cfset session.isAdmin   = (qLogin.is_admin EQ 1)>

        <cfquery datasource="#application.dsn#">
            INSERT INTO login_log (username, ip_address, login_time)
            VALUES (
                <cfqueryparam value="#qLogin.username#" cfsqltype="cf_sql_varchar">,
                <cfqueryparam value="#cgi.remote_addr#" cfsqltype="cf_sql_varchar">,
                <cfqueryparam value="#now()#"           cfsqltype="cf_sql_timestamp">
            )
        </cfquery>

        <cflocation url="index.cfm?module=dashboard" addtoken="false">
    <cfelse>
        <cfset errorMsg = "Login failed. Check password or verify account.">
    </cfif>
</cfif>

<!--- FORGOT PASSWORD — SEND OTP --->
<cfif structKeyExists(form, "forgotBtn")>
    <cfquery name="checkForgotEmail" datasource="#application.dsn#">
        SELECT id, username FROM users
        WHERE email    = <cfqueryparam value="#form.forgot_email#" cfsqltype="cf_sql_varchar">
          AND is_active = 1
    </cfquery>
    <cfif checkForgotEmail.recordCount>
        <cfset resetOTP = randRange(100000, 999999)>
        <cfquery datasource="#application.dsn#">
            UPDATE users SET otp_code = <cfqueryparam value="#resetOTP#" cfsqltype="cf_sql_varchar">
            WHERE id = <cfqueryparam value="#checkForgotEmail.id#" cfsqltype="cf_sql_integer">
        </cfquery>
        <cfmail
            to="#form.forgot_email#"
            from="admin@boloforms.com"
            subject="CRM Password Reset Code"
            type="html">
            <h2>Password Reset Request</h2>
            <p>Your password reset code is:</p>
            <h1 style="color:##2563eb; letter-spacing:5px;">#resetOTP#</h1>
            <p>Enter this code to reset your password.</p>
            <p style="color:gray; font-size:0.8rem;">
                If you did not request this, please ignore this email.
            </p>
        </cfmail>
        <cfset session.resetUser = checkForgotEmail.username>
        <cfset forgotMsg = "OTP sent to your email!">
        <cfset showOTPForm = true>
    <cfelse>
        <cfset forgotError = "No active account found with that email.">
        <cfset showForgotForm = true>
    </cfif>
</cfif>

<!--- VERIFY RESET OTP --->
<cfif structKeyExists(form, "resetOTPBtn")>
    <cfquery name="checkResetOTP" datasource="#application.dsn#">
        SELECT id FROM users
        WHERE username = <cfqueryparam value="#session.resetUser#" cfsqltype="cf_sql_varchar">
          AND otp_code = <cfqueryparam value="#form.reset_otp#"    cfsqltype="cf_sql_varchar">
    </cfquery>
    <cfif checkResetOTP.recordCount>
        <cfset showNewPassForm = true>
    <cfelse>
        <cfset forgotError = "Invalid OTP. Please try again.">
        <cfset showOTPForm = true>
    </cfif>
</cfif>

<!--- SET NEW PASSWORD --->
<cfif structKeyExists(form, "newPassBtn")>
    <cfset passwordRegex = "^(?=.*[A-Za-z])(?=.*\d)(?=.*[@##!$%^&*])[A-Za-z\d@##!$%^&*]{8,}$">
    <cfif NOT isValid("regex", form.new_pass, passwordRegex)>
        <cfset forgotError = "Password must be 8+ chars with letters, numbers, and symbols.">
        <cfset showNewPassForm = true>
    <cfelseif form.new_pass NEQ form.confirm_pass>
        <cfset forgotError = "Passwords do not match.">
        <cfset showNewPassForm = true>
    <cfelse>
        <cfquery datasource="#application.dsn#">
            UPDATE users
            SET password = <cfqueryparam value="#form.new_pass#" cfsqltype="cf_sql_varchar">,
                otp_code = NULL
            WHERE username = <cfqueryparam value="#session.resetUser#" cfsqltype="cf_sql_varchar">
        </cfquery>
        <cflocation url="index.cfm?module=login&msg=passwordreset" addtoken="false">
    </cfif>
</cfif>

<!DOCTYPE html>
<html lang="en">
<head>
    <title>Login | CRM</title>
    <link rel="stylesheet" href="styles/style.css">
</head>
<body class="login">
    <nav class="navbar">
        <a href="index.cfm?module=login" class="nav-brand">CRM</a>
    </nav>

    <div class="auth-card">

        <cfif structKeyExists(url, "msg") AND url.msg EQ "verified">
            <p class="success-msg">Account verified! You can now log in.</p>
        </cfif>
        <cfif structKeyExists(url, "msg") AND url.msg EQ "passwordreset">
            <p class="success-msg">Password reset successfully! Please log in.</p>
        </cfif>

        <cfif structKeyExists(variables, "forgotError")>
            <p class="error-msg"><cfoutput>#forgotError#</cfoutput></p>
        </cfif>
        <cfif structKeyExists(variables, "errorMsg")>
            <p class="error-msg"><cfoutput>#errorMsg#</cfoutput></p>
        </cfif>

        <!--- STEP 3 — NEW PASSWORD FORM --->
        <cfif structKeyExists(variables, "showNewPassForm")>
            <h2>Set New Password</h2>
            <form method="post">
                <label>New Password</label>
                <input type="password" name="new_pass" placeholder="New password" required>
                <label>Confirm Password</label>
                <input type="password" name="confirm_pass" placeholder="Confirm password" required>
                <p style="font-size:0.75rem; color:gray; margin-top:0;">
                    Min 8 chars — must include letters, numbers and a symbol (@!$%^&*)
                </p>
                <button type="submit" name="newPassBtn" class="btn">Reset Password</button>
            </form>

        <!--- STEP 2 — OTP FORM --->
        <cfelseif structKeyExists(variables, "showOTPForm")>
            <h2>Enter Reset Code</h2>
            <cfif structKeyExists(variables, "forgotMsg")>
                <p class="success-msg"><cfoutput>#forgotMsg#</cfoutput></p>
            </cfif>
            <p style="color:#64748b; font-size:0.9rem; margin-bottom:1rem;">
                Enter the 6 digit code sent to your email.
            </p>
            <form method="post">
                <label>OTP Code</label>
                <input type="text" name="reset_otp" placeholder="Enter 6 digit OTP"
                       maxlength="6" required>
                <button type="submit" name="resetOTPBtn" class="btn">Verify Code</button>
            </form>
            <p style="text-align:center; margin-top:1rem; font-size:0.85rem;">
                <a href="index.cfm?module=login">Back to Login</a>
            </p>

        <!--- STEP 1 — FORGOT PASSWORD FORM --->
        <cfelseif structKeyExists(variables, "showForgotForm") OR
                  (structKeyExists(url, "action") AND url.action EQ "forgot")>
            <h2>Forgot Password</h2>
            <p style="color:#64748b; font-size:0.9rem; margin-bottom:1rem;">
                Enter your registered email to receive a reset code.
            </p>
            <form method="post">
                <label>Email Address</label>
                <input type="email" name="forgot_email" placeholder="Your email" required>
                <button type="submit" name="forgotBtn" class="btn">Send Reset Code</button>
            </form>
            <p style="text-align:center; margin-top:1rem; font-size:0.85rem;">
                <a href="index.cfm?module=login">Back to Login</a>
            </p>

        <!--- DEFAULT — LOGIN FORM --->
        <cfelse>
            <h2>Sign In</h2>
            <form method="post">
                <label>Username</label>
                <input type="text"     name="username" placeholder="Username" required>
                <label>Password</label>
                <input type="password" name="password" placeholder="Password" required>
                <button type="submit" name="loginBtn" class="btn">Login</button>
            </form>
            <p style="text-align:center; margin-top:1rem; font-size:0.875rem;">
                <a href="index.cfm?module=login&action=forgot" style="color:#2563eb;">
                    Forgot Password?
                </a>
            </p>
            <p style="text-align:center; margin-top:0.5rem;">
                <a href="index.cfm?module=register">Create Account</a>
            </p>
        </cfif>

    </div>
</body>
</html>