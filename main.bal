import ballerina/email;
import ballerina/http;
import ballerina/io;

configurable string host = ?;
configurable int port = ?;

service / on new http:Listener(9090) {
    isolated resource function get health() returns json {
        return "service is up and running";
    }

    isolated resource function post send(string to) returns json {
        error? emailSendFuncResult = emailSendFunc(to);
        if emailSendFuncResult is error {
            return "error sending email" + emailSendFuncResult.message();
        }
        return "email sent successfully";
    }
}

isolated function emailSendFunc(string to) returns error? {
    io:println("Init ...");
    email:SmtpConfiguration smtpConfig = {
        port,
        security: email:START_TLS_AUTO
    };

    email:SmtpClient|email:Error smtpClient = new (host, clientConfig = smtpConfig);
    if smtpClient is error {
        io:println("smtp client creation failed:" + smtpClient.message());
        return error("smtp client creation failed" + smtpClient.message());
    }
    io:println("Client creation successful ...");

    email:Message message = {"to": to, "subject": "Test Subject New", "body": "Sample body", "from": "noreply@magnacare.com"};
    email:Error? sendMessage = smtpClient->sendMessage(message);
    if sendMessage is email:Error {
        io:println("email send failed:" + sendMessage.message());
        return error("email send failed" + sendMessage.message());
    }
    io:println("email send successful");
}
