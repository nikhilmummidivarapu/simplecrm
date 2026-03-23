component {

    function getCustomers() {
        return queryExecute(
            "SELECT * FROM customers ORDER BY created_at DESC",
            {},
            { datasource: "simpleCRM_DSN" }
        );
    }

    function addCustomer(struct data) {
        queryExecute(
            "INSERT INTO customers (name, email, phone, department, created_at)
             VALUES (:name, :email, :phone, :department, NOW())",
            {
                name       : { value: arguments.data.name,             cfsqltype: "cf_sql_varchar" },
                email      : { value: arguments.data.email,            cfsqltype: "cf_sql_varchar" },
                phone      : { value: arguments.data.phone      ?: "", cfsqltype: "cf_sql_varchar" },
                department : { value: arguments.data.department ?: "", cfsqltype: "cf_sql_varchar" }
            },
            { datasource: "simpleCRM_DSN" }
        );
    }

    function updateCustomer(numeric id, struct data) {
        queryExecute(
            "UPDATE customers
             SET name       = :name,
                 email      = :email,
                 phone      = :phone,
                 department = :department
             WHERE id = :id",
            {
                name       : { value: arguments.data.name,             cfsqltype: "cf_sql_varchar" },
                email      : { value: arguments.data.email,            cfsqltype: "cf_sql_varchar" },
                phone      : { value: arguments.data.phone      ?: "", cfsqltype: "cf_sql_varchar" },
                department : { value: arguments.data.department ?: "", cfsqltype: "cf_sql_varchar" },
                id         : { value: arguments.id,                    cfsqltype: "cf_sql_integer" }
            },
            { datasource: "simpleCRM_DSN" }
        );
    }

    function deleteCustomer(numeric id) {
        queryExecute(
            "DELETE FROM customers WHERE id = :id",
            { id: { value: arguments.id, cfsqltype: "cf_sql_integer" } },
            { datasource: "simpleCRM_DSN" }
        );
    }

}