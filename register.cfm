<cfif structKeyExists(form, "registerBtn")>
    <cfset passwordRegex = "^(?=.*[A-Za-z])(?=.*\d)(?=.*[@##!$%^&*])[A-Za-z\d@##!$%^&*]{8,}$">
    <cfif NOT isValid("regex", form.reg_pass, passwordRegex)>
        <cfset errorMsg = "Password must be 8+ chars with letters, numbers, and symbols (@##!$).">
    <cfelse>
        <!--- CHECK USERNAME --->
        <cfquery name="checkUser" datasource="#application.dsn#">
            SELECT id FROM users
            WHERE username = <cfqueryparam value="#form.reg_user#" cfsqltype="cf_sql_varchar">
        </cfquery>
        <cfif checkUser.recordCount GT 0>
            <cfset errorMsg = "Username already taken. Please choose another.">
        <cfelse>
            <!--- CHECK EMAIL --->
            <cfquery name="checkEmail" datasource="#application.dsn#">
                SELECT id FROM users
                WHERE email = <cfqueryparam value="#form.reg_email#" cfsqltype="cf_sql_varchar">
            </cfquery>
            <cfif checkEmail.recordCount GT 0>
                <cfset errorMsg = "Email already registered. Please use a different email.">
            <cfelse>
                <!--- REGISTER USER --->
                <cfset generatedOTP = randRange(100000, 999999)>
                <cfquery datasource="#application.dsn#">
                    INSERT INTO users (username, password, email, otp_code, is_active, is_admin)
                    VALUES (
                        <cfqueryparam value="#form.reg_user#"  cfsqltype="cf_sql_varchar">,
                        <cfqueryparam value="#form.reg_pass#"  cfsqltype="cf_sql_varchar">,
                        <cfqueryparam value="#form.reg_email#" cfsqltype="cf_sql_varchar">,
                        <cfqueryparam value="#generatedOTP#"   cfsqltype="cf_sql_varchar">,
                        0,
                        0
                    )
                </cfquery>

                <cfmail
                    to="#form.reg_email#"
                    from="admin@boloforms.com"
                    subject="Your BoloForms CRM Verification Code"
                    type="html">
                    <h2>Welcome to BoloForms CRM!</h2>
                    <p>Your verification code is:</p>
                    <h1 style="color:##2563eb; letter-spacing:5px;">#generatedOTP#</h1>
                    <p>Enter this code on the verification page to activate your account.</p>
                    <p style="color:gray; font-size:0.8rem;">
                        If you did not register, please ignore this email.
                    </p>
                </cfmail>

                <cfset session.tempUser = form.reg_user>
                <cfset url.action = "verify">
            </cfif>
        </cfif>
    </cfif>
</cfif>

<cfif structKeyExists(form, "verifyBtn")>
    <cfquery name="checkOTP" datasource="#application.dsn#">
        SELECT id FROM users
        WHERE username = <cfqueryparam value="#session.tempUser#" cfsqltype="cf_sql_varchar">
          AND otp_code = <cfqueryparam value="#form.otp_input#"  cfsqltype="cf_sql_varchar">
    </cfquery>
    <cfif checkOTP.recordCount>
        <cfquery datasource="#application.dsn#">
            UPDATE users
            SET is_active = 1, otp_code = NULL
            WHERE id = <cfqueryparam value="#checkOTP.id#" cfsqltype="cf_sql_integer">
        </cfquery>
        <cflocation url="index.cfm?module=login&msg=verified" addtoken="false">
    <cfelse>
        <cfset errorMsg = "Invalid OTP. Please try again.">
    </cfif>
</cfif>

<!DOCTYPE html>
<html lang="en">
<head>
    <title>Register | CRM</title>
    <link rel="stylesheet" href="styles/style.css">
</head>
<body style="background-color:#f1f5f9;">
    <nav class="navbar">
        <a href="index.cfm?module=login" class="nav-brand">CRM</a>
    </nav>

    <div class="auth-card">
        <cfif structKeyExists(variables, "errorMsg")>
            <p class="error-msg"><cfoutput>#errorMsg#</cfoutput></p>
        </cfif>

        <cfif structKeyExists(url, "action") AND url.action EQ "verify">
            <h2>Verify Account</h2>
            <p style="color:#64748b; font-size:0.9rem;">
                We sent a 6 digit OTP code to your email.
                Check your inbox and enter it below.
            </p>
            <form method="post">
                <label>OTP Code</label>
                <input type="text" name="otp_input" placeholder="Enter 6 digit OTP"
                       maxlength="6" required>
                <button type="submit" name="verifyBtn" class="btn">Verify Account</button>
            </form>
            <p style="text-align:center; margin-top:1rem; font-size:0.85rem;">
                <a href="index.cfm?module=register">Go back and register again</a>
            </p>

        <cfelse>
            <h2>Create Account</h2>
            <form method="post">
                <label>Username</label>
                <input type="text" name="reg_user" placeholder="Username" required>

                <label>Email</label>
                <input type="email" name="reg_email" placeholder="Email" required>

                <label>Password</label>
                <input type="password" name="reg_pass" placeholder="Password" required>

                <p style="font-size:0.75rem; color:gray; margin-top:0;">
                    Min 8 chars — must include letters, numbers and a symbol (@!$%^&*)
                </p>

                <button type="submit" name="registerBtn" class="btn">
                    Register &amp; Send OTP
                </button>
            </form>
            <p style="text-align:center; margin-top:1rem;">
                <a href="index.cfm?module=login">Already have an account? Login</a>
            </p>
        </cfif>
    </div>
</body>
</html>