public with sharing virtual class IntercomAPI {
    static final String BASE_URL = 'callout:Intercom_API';
    
    @testVisible 
    protected String accessToken;
    
    @testVisible
    protected CustomMetadataDAO customMetadataDAO = new CustomMetadataDAO();
    
    @testVisible
    protected LogHelper logHelperInstance = new LogHelper();
    
    public IntercomAPI() {
    }
    
    public IntercomAPI(String accessToken) {
        this.accessToken = accessToken;
    }
    
    public void setAccessToken() {
        this.accessToken = customMetadataDAO.getIntercomAccessToken();
    }
    
    protected void logApiResponse(
        HttpResponse response,
        String className,
        String methodName
    ) {
        logHelperInstance.addLog(
            className,
            methodName,
            'STATUS CODE: ' +
            response.getStatusCode() +
            '. RESPONSE: ' +
            response.getBody()
        );
    }
    
    public HttpResponse httpGet(String url) {
        Http http = new Http();
        HttpRequest request = new HttpRequest();
        request.setMethod('GET');
        request.setHeader('Authorization', 'Bearer ' + this.accessToken);
        request.setHeader('Content-Type', 'application/json');
        request.setHeader('intercom-version',  System.Label.IntercomAPIVersion);
        request.setHeader('Accept', '*/*');
        request.setEndpoint(BASE_URL + url);
        return http.send(request);
    }
    
    public HttpResponse httpPut(String url, String requestBody) {
        Http http = new Http();
        HttpRequest request = new HttpRequest();
        request.setMethod('PUT');
        request.setHeader('Authorization', 'Bearer ' + this.accessToken);
        request.setHeader('Content-Type', 'application/json');
        request.setHeader('Accept', '*/*');        
        request.setHeader('intercom-version', System.Label.IntercomAPIVersion);
        request.setEndpoint(BASE_URL + url);
        request.setBody(requestBody);
        request.setTimeout(Integer.valueof(System.Label.SetTimeOut));
        return http.send(request);
    }
    
    public HttpResponse httpPost(String url, String requestBody) {
        Http http = new Http();
        HttpRequest request = new HttpRequest();
        request.setMethod('POST');
        request.setHeader('Authorization', 'Bearer ' + this.accessToken);
        request.setHeader('Content-Type', 'application/json');
        request.setHeader('Accept', '*/*');
        request.setHeader('intercom-version',System.Label.IntercomAPIVersion);
        request.setEndpoint(BASE_URL + url);
        request.setBody(requestBody);
        request.setTimeout(Integer.valueof(System.Label.SetTimeOut));
        return http.send(request);
    }
    
    public HttpResponse httpDelete(String url) {
        Http http = new Http();
        HttpRequest request = new HttpRequest();
        request.setMethod('DELETE');
        request.setHeader('Authorization', 'Bearer ' + this.accessToken);
        request.setHeader('Content-Type', 'application/json');
        request.setHeader('Accept', '*/*');
        request.setHeader('intercom-version', System.Label.IntercomAPIVersion);
        request.setEndpoint(BASE_URL + url);
        return http.send(request);
    }
}