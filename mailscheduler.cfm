<!--- GET YESTERDAY'S PDF DOWNLOADS --->
<cfquery name="getPdfLogs" datasource="simpleCRM_DSN">
    SELECT username, ip_address, download_time
    FROM   pdf_download_log
    WHERE  DATE(download_time) = DATE(NOW() - INTERVAL 1 DAY)
    ORDER  BY download_time DESC
</cfquery>

<!--- BUILD EMAIL BODY --->
<cfsavecontent variable="emailBody">
<html>
<body>

    <h2>Daily PDF Download Report</h2>
    <p>
        Report Date: <cfoutput>#dateTimeFormat(now(), "mmm dd, yyyy")#</cfoutput><br>
        Total Downloads Yesterday: <cfoutput>#getPdfLogs.recordCount#</cfoutput>
    </p>

    <cfif getPdfLogs.recordCount GT 0>
        <table border="1" cellpadding="5" cellspacing="0" width="100%">
            <thead>
                <tr>
                    <th>No</th>
                    <th>Username</th>
                    <th>IP Address</th>
                    <th>Download Time</th>
                </tr>
            </thead>
            <tbody>
                <cfoutput query="getPdfLogs">
                <tr>
                    <td>#currentRow#</td>
                    <td>#encodeForHTML(username)#</td>
                    <td>#encodeForHTML(ip_address)#</td>
                    <td>#dateTimeFormat(download_time, "mmm dd, yyyy HH:nn:ss")#</td>
                </tr>
                </cfoutput>
            </tbody>
        </table>
    <cfelse>
        <p>No PDF downloads recorded yesterday.</p>
    </cfif>

    <p>This is an automated report from CRM System.</p>

</body>
</html>
</cfsavecontent>

<!--- SEND EMAIL --->
<cfmail
    to="nikkinikhil716@gmail.com"
    from="rockstar9010001@gmail.com"
    subject="Daily PDF Download Report — #dateFormat(now(), 'mmm dd, yyyy')#"
    type="html"
    server="smtp.gmail.com"
    port="587"
    username="rockstar9010001@gmail.com"
    password="nikhil@12345">
    #emailBody#
</cfmail>

<cflog
    file="crmapp"
    text="Daily PDF report sent. Total: #getPdfLogs.recordCount# downloads.">

<cfoutput>
    Email sent at #dateTimeFormat(now(), "mmm dd, yyyy HH:nn:ss")# —
    Total downloads: #getPdfLogs.recordCount#
</cfoutput>
