public class GpCrmI_DESLeadHelper {
    
    public static void processDESPlatformEvent(List<GpCrmI_DES__e> events){
        for(GpCrmI_DES__e event : events){        
            // even though is not a good practice to run DMLs in for loops, it is more chalenging to deal with many dependencies
            // there will be only one event at a time and hopefully there won't be so many
            // if this becomes an issue, this is the first thing to tackle
            processDESPayload(event);
        }
    }
    
    private static Boolean isTest(DES_Lead__c desLead){
        String email = desLead.Email__c;
        return email != null && 
            (email.endsWith('@g-p.com') || email.endsWith('@test.com')
             || email.startsWith('test@'));
    }
    
    public static void processDESPayload(GpCrmI_DES__e event){
        try {
            System.debug('Processing DES Lead');
            GpCrmI_DESPayload payload = (GpCrmI_DESPayload) System.JSON.deserialize(event.payload__c, GpCrmI_DESPayload.class);            
            DES_Lead__c desLead = transformDESLead(payload, event.Payload__c);
            desLead.Is_Test__c = isTest(desLead);
            
            Schema.sObjectField desIdField = DES_Lead__c.DES_Id__c.getDescribe().getSObjectField();
            
            // the payload will be always full and not partial so if a meeting is updated, the payload will contain all the fields
            // that's why it's possible to call the upsert
            // if the email exists but the desId is new, that's considered a new DES Lead
            Database.UpsertResult ur =  Database.upsert(desLead, desIdField, false);
            
            if (!ur.isSuccess()) {
                throw new GpCrmI_Exception('error upserting the DES lead '+desLead.DES_Id__c);       
            }
            System.debug('DES Lead processed');
            
        }catch (Exception e){
            System.debug('error processing the DES lead');
            System.debug(e);
            processError(e, event.payload__c);
        } 
    }
    
    public static DES_Lead__c transformDESLead(GpCrmI_DESPayload payload, String rawPayload){
        DES_Lead__c desLead = new DES_Lead__c();
        desLead.DES_Id__c = payload.desId;
        desLead.Email__c =  payload.email;
        desLead.Payload__c = rawPayload;
        return desLead;
    }
    
    public static void processError(Exception e, String payloadRaw){
        JSONGenerator gen = JSON.createGenerator(false);
        gen.writeStartObject();
        gen.writeBooleanField('error', true);
        gen.writeBooleanField('desProcessError', true);
        gen.writeFieldName('errors');
        gen.writeStartArray();
        gen.writeStartObject();
        
        if(e.getMessage() != null) gen.writeStringField('error', e.getMessage());
        else gen.writeStringField('error', 'unexpected error');
        
        if(e.getStackTraceString() != null) gen.writeStringField('stackTrace', e.getStackTraceString());
        
        gen.writeEndObject();        
        gen.writeEndArray();
        gen.writeEndObject();
        CrmIntegrationDto__c dto = new CrmIntegrationDto__c(Payload__c = gen.getAsString(), PayloadType__c='salesforceLeadUpdated');
        insert dto;
    }
    
     // it relates DES Lead and Lead objects for better reporting.
    public static void relateWithLead(String desId, Id leadId){
        List<DES_Lead__c> desLeads = [SELECT Id, Lead__c FROM DES_Lead__c WHERE DES_Id__c = :desId LIMIT 1];
        if(desLeads.size() > 0){
            DES_Lead__c desLead = desLeads.get(0);
            desLead.Lead__c = leadId;
            update desLead;
        }
        // if not found just ignore it
    }
    
}