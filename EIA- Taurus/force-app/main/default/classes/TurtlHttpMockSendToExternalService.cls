public class TurtlHttpMockSendToExternalService implements HttpCalloutMock {
    public HTTPResponse respond(HTTPRequest req) {
        // Create a fake response
        HttpResponse res = new HttpResponse();
        res.setHeader('Content-Type', 'application/json');
        res.setBody('{"id": "123456", "url": "http://example.com"}');
        res.setStatusCode(201);
        return res; 
    }
}