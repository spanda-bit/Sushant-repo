/* 
test this endpoint using workbench: https://workbench.developerforce.com/restExplorer.php
PUT: /services/apexrest/selfserve
body: 
{
"autoUpdate" : true,
"companyName" : "Test Self ServeAPI",
"phoneNumber" : "707-555-1234",
"email" : "lytejbhghdu@ltyrmvdsxdsk.com",
"firstName" : "a1",
"lastName" : "l1",
"billingCountry" : "United States",
"billingCity": "New York",
"billingStreet": "broadway120",
"billingState": "New York",
"billingPostalCode": "10271",
"currencyIsoCode" : "USD",
"partnerName": "iris"
}
*/
@RestResource(urlMapping='/selfserve')
global with sharing class GpCrmI_SelfServeApi {
    
    @HttpPut
    global static void doPut(){
        RestRequest req = RestContext.request;
        RestResponse res = Restcontext.response;
        String payloadRaw = req.requestBody != null ? req.requestBody.toString() : '';
        try{            
            GpCrmI_Logger.info('processing Self Serve api event: '+req.requestBody.toString(), 'GpCrmI_SelfServeApi', 'SelfServe');
            GpCrmI_SelfServePayload payload = (GpCrmI_SelfServePayload) System.JSON.deserialize(payloadRaw, GpCrmI_SelfServePayload.class);            
            GpCrmI_SelfServeResult result = GpCrmI_SelfServeHelper.processPayload(payload);
            String resultJson = JSON.serialize(result); 
            res.responseBody = Blob.valueOf(resultJson);
            res.statusCode = 200;
        }catch(Exception e){
            res.statusCode = 400;
            GpCrmI_SelfServeResult result = new GpCrmI_SelfServeResult();
            result.message = e.getMessage();
            String resultJson = JSON.serialize(result); 
            res.responseBody = Blob.valueOf(resultJson);
            GpCrmI_Logger.error('error processing Self Serve api event: '+e.getMessage()+' '+payloadRaw, 'GpCrmI_SelfServeApi', 'SelfServe');
        }
        
    }
    
}