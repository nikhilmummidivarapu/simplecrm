component restpath="test" rest=true {

    remote void function hello()
        httpmethod="GET" restpath="/" produces="application/json"
    {
        writeOutput('{"success":true,"message":"API is working!"}');
    }

}
