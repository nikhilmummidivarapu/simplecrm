component {

    public struct function dashboard() {
        var data = {};
        data.message = "Welcome to CRM";
        return data;
    }

    public query function fetchCustomers() {
        return queryExecute(
            "SELECT * FROM customers ORDER BY created_at DESC",
            {},
            { datasource: "simpleCRM_DSN" }
        );
    }

    public string function createCustomer(required struct info) {
        var errMsg = "Errors: \n";

        if (NOT len(trim(arguments.info.name))) {
            errMsg &= "Please enter Customer Name \n";
        }
        if (NOT len(trim(arguments.info.email))) {
            errMsg &= "Please enter Contact Email \n";
        }
        
        // Email Duplicate Check
        if (len(trim(arguments.info.email)) GT 0) {
            var emailCheck = queryExecute(
                "SELECT email FROM customers WHERE email = :email",
                { email: { value: arguments.info.email, cfsqltype: "cf_sql_varchar" } },
                { datasource: "simpleCRM_DSN" }
            );
            if (emailCheck.recordCount GT 0) {
                errMsg &= "Email already exists. Please use another \n";
            }
        }
        
        // Phone Validation (Length AND Numeric check)
        if (len(trim(arguments.info.phone)) GT 0) {
            if (len(trim(arguments.info.phone)) NEQ 10 OR NOT isNumeric(trim(arguments.info.phone))) {
                errMsg &= "Phone number must be exactly 10 digits \n";
            }
        }

        // If length is < 11, it means no errors were added to "Errors: \n"
        if (len(errMsg) LT 11) {
            queryExecute(
                "INSERT INTO customers (name, email, phone, department, created_at)
                 VALUES (:name, :email, :phone, :department, NOW())",
                {
                    name       : { value: arguments.info.name,             cfsqltype: "cf_sql_varchar" },
                    email      : { value: arguments.info.email,            cfsqltype: "cf_sql_varchar" },
                    phone      : { value: arguments.info.phone      ?: "", cfsqltype: "cf_sql_varchar" },
                    department : { value: arguments.info.department ?: "", cfsqltype: "cf_sql_varchar" }
                },
                { datasource: "simpleCRM_DSN" }
            );
        }
        return errMsg;
    }

    public string function editCustomer(required struct info) {
        var errMsg = "Errors: \n";

        if (NOT len(trim(arguments.info.name))) {
            errMsg &= "Please enter Customer Name \n";
        }
        if (NOT len(trim(arguments.info.email))) {
            errMsg &= "Please enter Contact Email \n";
        }
        if (len(trim(arguments.info.phone)) GT 0) {
            if (len(trim(arguments.info.phone)) NEQ 10 OR NOT isNumeric(trim(arguments.info.phone))) {
                errMsg &= "Phone number must be exactly 10 digits \n";
            }
        }

        if (len(errMsg) LT 11) {
            queryExecute(
                "UPDATE customers
                 SET name       = :name,
                     email      = :email,
                     phone      = :phone,
                     department = :department
                 WHERE id = :id",
                {
                    name       : { value: arguments.info.name,             cfsqltype: "cf_sql_varchar" },
                    email      : { value: arguments.info.email,            cfsqltype: "cf_sql_varchar" },
                    phone      : { value: arguments.info.phone      ?: "", cfsqltype: "cf_sql_varchar" },
                    department : { value: arguments.info.department ?: "", cfsqltype: "cf_sql_varchar" },
                    id         : { value: arguments.info.id,               cfsqltype: "cf_sql_integer" }
                },
                { datasource: "simpleCRM_DSN" }
            );
        }
        return errMsg;
    }

    public string function deleteCustomer(required numeric id) {
        var errMsg = "";
        if (arguments.id LTE 0) {
            errMsg = "Invalid customer ID";
        } else {
            queryExecute(
                "DELETE FROM customers WHERE id = :id",
                { id: { value: arguments.id, cfsqltype: "cf_sql_integer" } },
                { datasource: "simpleCRM_DSN" }
            );
        }
        return errMsg;
    }

    public query function fetchLogs() {
        return queryExecute(
            "SELECT * FROM activity_log ORDER BY log_time DESC",
            {},
            { datasource: "simpleCRM_DSN" }
        );
    }

    public query function fetchUsers() {
        return queryExecute(
            "SELECT * FROM users ORDER BY id DESC",
            {},
            { datasource: "simpleCRM_DSN" }
        );
    }

    public query function fetchRequests(string search="", string department="") {
        var sql = "SELECT * FROM requests WHERE 1=1";
        var params = {};

        if (len(trim(arguments.department))) {
            sql &= " AND department = :department";
            params.department = { value: arguments.department, cfsqltype: "cf_sql_varchar" };
        }
        if (len(trim(arguments.search))) {
            sql &= " AND (title LIKE :search OR description LIKE :search)";
            params.search = { value: "%#arguments.search#%", cfsqltype: "cf_sql_varchar" };
        }
        sql &= " ORDER BY created_at DESC";

        return queryExecute(sql, params, { datasource: "simpleCRM_DSN" });
    }

    public string function createRequest(required struct info) {
        var errMsg = "Errors: \n";
        var safeUsername = structKeyExists(session, "username") ? session.username : "System";

        if (NOT len(trim(arguments.info.title))) {
            errMsg &= "Please enter Title \n";
        }
        if (NOT len(trim(arguments.info.description))) {
            errMsg &= "Please enter Description \n";
        }
        if (NOT len(trim(arguments.info.department))) {
            errMsg &= "Please select Department \n";
        }

        if (len(errMsg) LT 11) {
            queryExecute(
                "INSERT INTO requests (title, description, department, created_by, created_at)
                 VALUES (:title, :description, :department, :created_by, NOW())",
                {
                    title       : { value: arguments.info.title,       cfsqltype: "cf_sql_varchar" },
                    description : { value: arguments.info.description, cfsqltype: "cf_sql_longvarchar" },
                    department  : { value: arguments.info.department,  cfsqltype: "cf_sql_varchar" },
                    created_by  : { value: safeUsername,               cfsqltype: "cf_sql_varchar" }
                },
                { datasource: "simpleCRM_DSN" }
            );
        }
        return errMsg;
    }

    public query function fetchDepartments() {
        return queryExecute(
            "SELECT * FROM departments ORDER BY name ASC",
            {},
            { datasource: "simpleCRM_DSN" }
        );
    }

    public query function fetchPdfLogs() {
        return queryExecute(
            "SELECT * FROM pdf_download_log ORDER BY download_time DESC",
            {},
            { datasource: "simpleCRM_DSN" }
        );
    }

}