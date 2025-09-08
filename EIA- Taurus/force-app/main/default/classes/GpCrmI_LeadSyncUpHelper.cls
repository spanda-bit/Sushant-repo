public class GpCrmI_LeadSyncUpHelper {
    public static void syncUp(List<Lead> leads){
        List<CrmIntegrationDto__c> dtos = new List<CrmIntegrationDto__c>();
        for(Lead lead: leads){
            String error = '';
            String payload = null;
            try{
                payload = generateJson(lead.id); 
                System.debug('lead json '+payload);
                // create a DTO to trigger the sync up
                CrmIntegrationDto__c dto = new CrmIntegrationDto__c(LeadId__c=lead.Id,Payload__c=payload, PayloadType__c='salesforceLeadUpdated');
                dtos.add(dto);
            }catch(Exception e){
                error = e.getMessage();
                if(error == null) error = 'unexpected error';
                System.debug('error processing lead'+error);
            }
        }   
        insert dtos;
    }
    
    private static String generateJson(Id leadId){
        
        JSONGenerator gen = JSON.createGenerator(false);
        gen.writeStartObject();
        
        try{
            appendLeadJson(leadId, gen);
        }catch(Exception e){
            System.debug('error appending contacts json');
            System.debug(e);
        }
        
        try{
            appendContactsJson(leadId, gen);
        }catch(Exception e){
            System.debug('error appending contacts json');
            System.debug(e);
        }
        
        try{
            appendQuestionsJson(leadId, gen);
        }catch(Exception e){
            System.debug('error appending contacts json');
            System.debug(e);
        }
        
        try{
            appendMeetingsJson(leadId, gen);
        }catch(Exception e){
            System.debug('error appending contacts json');
            System.debug(e);
        }
        
        try{
            appendProposalsJson(leadId, gen);
        }catch(Exception e){
            System.debug('error appending contacts json');
            System.debug(e);
        }
        
        gen.writeBooleanField('error', false);
        gen.writeFieldName('errors');
        gen.writeStartArray();
        // empty errors for compatibility
        gen.writeEndArray();
        gen.writeStringField('operation', 'UPDATE');
        gen.writeStringField('processSource', 'SALESFORCE_LEAD_UPDATED');
        
        gen.writeEndObject();
        return gen.getAsString();
        
    }
    
    private static void appendLeadJson(Id leadId, JSONGenerator gen){
        Lead lead = [SELECT Id, Name, Email, GPP_DES_ID__c, Company, FirstName, LastName, Campaign_Source__c,
                     HasOptedOutOfEmail, UTM_Campaign__c, UTM_Keyword__c, UTM_Medium__c, UTM_Source__c
                     FROM Lead WHERE Id = :leadId];
        
        gen.writeStringField('salesforceLeadId', lead.Id);
        if(lead.GPP_DES_ID__c != null) gen.writeStringField('desId', lead.GPP_DES_ID__c);
        if(lead.Name != null) gen.writeStringField('name', lead.Name);
        if(lead.Email != null) gen.writeStringField('email', lead.Email);
        if(lead.Company != null) gen.writeStringField('company', lead.Company);
        if(lead.FirstName != null) gen.writeStringField('firstName', lead.FirstName);
        if(lead.LastName != null) gen.writeStringField('lastName', lead.LastName);
        if(lead.Campaign_Source__c != null) gen.writeStringField('campaignSource', lead.Campaign_Source__c);
        if(lead.HasOptedOutOfEmail != null) gen.writeBooleanField('hasOptedOutOfEmail', lead.HasOptedOutOfEmail);
        if(lead.UTM_Campaign__c != null) gen.writeStringField('utmCampaign', lead.UTM_Campaign__c);
        if(lead.UTM_Keyword__c != null) gen.writeStringField('utmKeyword', lead.UTM_Keyword__c);
        if(lead.UTM_Medium__c != null) gen.writeStringField('utmMedium', lead.UTM_Medium__c);
        if(lead.UTM_Source__c != null) gen.writeStringField('utmSource', lead.UTM_Source__c);
    }
    private static void appendContactsJson(Id leadId, JSONGenerator gen){
        List<Contact> contacts = [SELECT Id, Outreach_Initial_Sequence_ID__c, FirstName, LastName, Email, Phone, Primary_Contact__c 
                                  FROM Contact WHERE Parent_Lead__c = :leadId AND RecordType.DeveloperName != 'Professional'];
        
        gen.writeFieldName('contacts');
        gen.writeStartArray();
        for(Contact contact: contacts){
            gen.writeStartObject();
            gen.writeStringField('id', contact.Id);
            if(contact.Outreach_Initial_Sequence_ID__c != null) gen.writeStringField('desContactId', contact.Outreach_Initial_Sequence_ID__c);
            if(contact.FirstName != null) gen.writeStringField('firstName', contact.FirstName);
            if(contact.LastName != null) gen.writeStringField('lastName', contact.LastName);
            if(contact.Email != null) gen.writeStringField('email', contact.Email);
            if(contact.Phone != null) gen.writeStringField('phone', contact.phone);
            if(contact.Primary_Contact__c != null) gen.writeStringField('primaryContact', contact.Primary_Contact__c);
            gen.writeEndObject();
        }
        gen.writeEndArray();
    }
    
    private static void appendQuestionsJson(Id leadId, JSONGenerator gen){
        List<DES_Lead_Question__c> questions = [SELECT Id, Lead_Intent_Question__c, Lead_Intent_Answer__c 
                                                FROM DES_Lead_Question__c WHERE Parent_Lead__c = :leadId];
        gen.writeFieldName('questions');
        gen.writeStartArray();
        for(DES_Lead_Question__c question: questions){
            gen.writeStartObject();
            gen.writeStringField('id', question.Id);
            if(question.Lead_Intent_Question__c != null) gen.writeStringField('question', question.Lead_Intent_Question__c);
            if(question.Lead_Intent_Answer__c != null) gen.writeStringField('answer', question.Lead_Intent_Answer__c);
            gen.writeEndObject();
        }
        gen.writeEndArray();
        
    }
    
    private static void appendMeetingsJson(Id leadId, JSONGenerator gen){
        List<DES_Meeting__c> meetings = [SELECT Id, DES_Meeting_Id__c, Status__c, Date__c, Date_Raw__c, Type__c, Contact_Info__c 
                                         FROM DES_Meeting__c WHERE Parent_Lead__c = :leadId];
        gen.writeFieldName('meetings');
        gen.writeStartArray();
        for(DES_Meeting__c meeting: meetings){
            gen.writeStartObject();
            gen.writeStringField('id', meeting.Id);
            if(meeting.DES_Meeting_Id__c != null) gen.writeStringField('desMeetingId', meeting.DES_Meeting_Id__c);
            if(meeting.Status__c != null) gen.writeStringField('satus', meeting.Status__c);
            if(meeting.Date__c != null) gen.writeDateTimeField('date', meeting.Date__c);
            if(meeting.Date_Raw__c != null) gen.writeStringField('dateRaw', meeting.Date_Raw__c);
            if(meeting.Type__c != null) gen.writeStringField('type', meeting.Type__c);
            if(meeting.Contact_Info__c != null) gen.writeStringField('contactInfo', meeting.Contact_Info__c);
            gen.writeEndObject();
        }
        gen.writeEndArray();
    }
    
    private static void appendProposalsJson(Id leadId, JSONGenerator gen){
        List<DES_Proposal__c>  proposals = [SELECT Id, DES_Proposal_Id__c, Name, Price_Value__c, CurrencyIsoCode 
                                            FROM DES_Proposal__c WHERE Lead__c = :leadId];
        gen.writeFieldName('proposal');
        gen.writeStartArray();
        for(DES_Proposal__c proposal: proposals){
            gen.writeStartObject();
            gen.writeStringField('id', proposal.Id);
            if(proposal.DES_Proposal_Id__c != null) gen.writeStringField('desProposalId', proposal.DES_Proposal_Id__c);
            if(proposal.Name != null) gen.writeStringField('name', proposal.Name);
            if(proposal.Price_Value__c != null) gen.writeNumberField('priceValue', proposal.Price_Value__c);
            if(proposal.CurrencyIsoCode != null) gen.writeStringField('priceCurrency', proposal.CurrencyIsoCode);
            
            List<DES_Proposal_Item__c> items = [SELECT Id, Name FROM DES_Proposal_Item__c WHERE DES_Proposal__c = :proposal.Id];            
            gen.writeFieldName('items');
            gen.writeStartArray();
            for(DES_Proposal_Item__c item :items){
                gen.writeStartObject();
                gen.writeStringField('id', item.Id);
                if(item.Name != null) gen.writeStringField('name', proposal.Name);
                gen.writeEndObject();
            }
            gen.writeEndArray();
            
            gen.writeEndObject();
        }
        gen.writeEndArray();
        
    }
}