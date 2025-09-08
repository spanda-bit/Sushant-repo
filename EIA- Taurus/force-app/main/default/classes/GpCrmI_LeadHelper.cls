public class GpCrmI_LeadHelper {

    final static String DES_QUEUE_API_NAME = 'DES_Queue';
    final static set<String> LEAD_STATUS_FOR_REASSIGNMENT = new Set<String>{
            'Nurture', 'Disqualified'
    };
    final Static string OPP_UPDATE_EMAIL_TEMPLATE_API_NAME = 'Email_Template_Opportunity_Update';
    final Static string LEAD_UPDATE_EMAIL_TEMPLATE_API_NAME = 'Email_Template_Lead_Update';

    public static void processDESPlatformEvent(List<GpCrmI_DES__e> events) {
        for (GpCrmI_DES__e event : events) {
            GpCrmI_DESPayload payload = (GpCrmI_DESPayload) System.JSON.deserialize(event.payload__c, GpCrmI_DESPayload.class);
            // even though is not a good practice to run DMLs in for loops, it is more chalenging to deal with many dependencies
            // there will be only one event at a time and hopefully there won't be so many
            // if this becomes an issue, this is the first thing to tackle
            processDESPayload(payload, event.payload__c);
        }
    }

    public static void processDESPayload(GpCrmI_DESPayload payload, String payloadRaw) {
        system.debug(System.JSON.serializePretty(payload));
        boolean useExternalIdForUpsert = false;
        Lead leadd = transform_lead(payload);

        // AND GPP_DES_ID__c != :payload.desId 
        List<Lead> leadStored = [
                SELECT Id, GPP_DES_ID__c, Sync_with_OR__c, LeadSource, Status, isconverted, ConvertedOpportunityId, convertedAccountId, convertedContactId
                FROM Lead
                WHERE Email = :payload.email
                LIMIT 1
        ];


        if (leadStored.size() > 0 && leadStored[0].isconverted) {

            Opportunity oppStored = [SELECT Id, GPP_DES_ID__c FROM Opportunity WHERE Id = :leadStored.get(0).ConvertedOpportunityId];

            //below mapped the necessary value from payload to opportunity. 
            //if the stored converted lead is DES then use the GPP_DES_ID__c otherwise update opp record with paylaoad DES value.  
            oppStored.GPP_DES_ID__c = leadStored.get(0).LeadSource == 'DES' ? leadStored.get(0).GPP_DES_ID__c : payload.desId;
            oppStored.DES_Version_Number__c = payload.version;
            oppStored.Company_Size_Contact__c = payload.size;

            Database.Saveresult sr = Database.update(oppStored, false);
            if (!sr.isSuccess()) {
                // for those Leads with errors, create a sync up DTO to send back to GPP
                try {
                    CrmIntegrationDto__c errorDto = processError(sr, oppStored.GPP_DES_ID__c, payloadRaw);
                    insert errorDto;
                } catch (Exception e) {
                    System.debug('error creating CRM DTO error');
                    System.debug(e);
                }

            } else {
                //update the converted lead as well for reporting purposes
                leadd.Id = leadStored[0].id;
                leadd.Status = leadStored[0].Status;
                sr = Database.update(leadd, false);

                if (!sr.isSuccess()) {
                    try {
                        CrmIntegrationDto__c errorDto = processError(sr, leadd.GPP_DES_ID__c, payloadRaw);
                        insert errorDto;
                    } catch (Exception e) {
                        System.debug('error creating CRM DTO error');
                        System.debug(e);
                    }
                }

                List<DES_Lead_Question__c> leadQuestionsList = transform_DESLeadQuestions(leadStored[0].Id, oppStored.Id, payload);
                List<DES_Meeting__c> desMeetingsList = transform_DESMeetings(leadStored[0].Id, oppStored.Id, payload);
                List<DES_Proposal__c> desProposalsList = transform_DESProposal(leadStored[0].Id, oppStored.Id, payload);

                sendEmailNotification(leadStored.get(0).ConvertedOpportunityId, leadStored.get(0).convertedContactId, null, OPP_UPDATE_EMAIL_TEMPLATE_API_NAME);
            }

        } else {
            // use the existing
            System.debug('A lead exists but is not converted yet. That means we are dealing with potential duplicates here');
            if (leadStored.size() > 0) {
                if (leadStored[0].LeadSource == 'DES') {
                    leadd.GPP_DES_ID__c = leadStored.get(0).GPP_DES_ID__c;
                    useExternalIdForUpsert = true;
                }
                if (LEAD_STATUS_FOR_REASSIGNMENT.contains(leadStored.get(0).Status)) {
                    leadd.OwnerId = [SELECT Id, Name, DeveloperName, Email, OwnerId FROM Group where DeveloperName = :DES_QUEUE_API_NAME LIMIT 1].Id ;
                }
            } else {
                //we set the leadsource only when new lead get inserted.
                // for some reason the stored Lead has not this value after initial saving (lean data integration... possible suspect)
                if (payload.leadSource != null) leadd.LeadSource = payload.leadSource; // do not allow cleaning up of this field
                leadd.Status = 'Open';
                useExternalIdForUpsert = true;
                
                
                List<Lead> existingLead = [
                SELECT Id, GPP_DES_ID__c, Sync_with_OR__c,Email, LeadSource, Status, isconverted, ConvertedOpportunityId, convertedAccountId, convertedContactId
                FROM Lead
                WHERE GPP_DES_ID__c = :payload.desId
                LIMIT 1
        		];
                if(existingLead.size() > 0 && existingLead[0].Email != payload.email ){
                    CrmIntegrationDto__c erroDTO = new CrmIntegrationDto__c(Payload__c = 'ERROR : Another DES Lead with same DES ID Found in the database '+existingLead[0].id+' \n'+payloadRaw, PayloadType__c = 'salesforceLeadUpdated');
                    insert erroDTO;
                    system.assert(false);
                }
            }

            leadd.Sync_with_OR__c = 'No'; // The default is Yes(Hubspot do some daily email on the ones that have 'Yes' values but we don't want that in our case.) 

            Database.DMLOptions dml = new Database.DMLOptions();
            dml.DuplicateRuleHeader.AllowSave = true;
            dml.optAllOrNone = false;

            Schema.sObjectField desIdField = Lead.GPP_DES_ID__c.getDescribe().getSObjectField();

            // TODO we should start a transaction to avoid storing partial records, it should be behave as
            // all or none for all the records 
            Database.UpsertResult ur ;
            Database.SaveResult sr;

            if (leadStored.size() > 0 && LEAD_STATUS_FOR_REASSIGNMENT.contains(leadStored.get(0).Status)) {
                leadd.Status = 'Open';
            }

            if (useExternalIdForUpsert) {
                ur = Database.upsert(leadd, desIdField, false);
            } else {
                leadd.Id = leadStored[0].id;
                sr = Database.update(leadd, false);
                //send customized notification to the entire des group only when there is owner change 
                if (leadStored.size() > 0 && LEAD_STATUS_FOR_REASSIGNMENT.contains(leadStored.get(0).Status)) {
                    sendEmailNotification(null, null, leadd.Id, LEAD_UPDATE_EMAIL_TEMPLATE_API_NAME);
                }
            }

            if (useExternalIdForUpsert && ur.isSuccess() || !useExternalIdForUpsert && sr.isSuccess()) {
                GpCrmI_DESLeadHelper.relateWithLead(leadd.GPP_DES_ID__c, leadd.Id);
                List<DES_Lead_Question__c> leadQuestionsList = transform_DESLeadQuestions(leadd.Id, null, payload);
                List<DES_Meeting__c> desMeetingsList = transform_DESMeetings(leadd.Id, null, payload);
                List<DES_Proposal__c> desProposalsList = transform_DESProposal(leadd.Id, null, payload);
            } else {
                try {
                    CrmIntegrationDto__c errorDto = ur != null && !ur.isSuccess() ? processError(ur, leadd.GPP_DES_ID__c, payloadRaw) : processError(sr, leadd.GPP_DES_ID__c, payloadRaw);
                    insert errorDto;
                } catch (Exception e) {
                    System.debug('error creating CRM DTO error');
                    System.debug(e);
                }
            }
        }
    }

    // this method is to avoid changing existing pick list values, it could break other integrations
    // companySize example: "2501-5000" and we need to transform to "2,501-5,000"
    public static String mapCompanySize(String companySize) {
        if (companySize == null) return null;
        switch on companySize {
            when '1001-2500' {
                return '1,001-2,500';
            }
            when '2501-5000' {
                return '2,501-5,000';
            }
            when '5001-10000' {
                return '5,001-10,000';
            }
            when '10000+' {
                return '10,000+';
            }
            when '10001+' {
                return '10,001+';
            }
            when else {
                return companySize;
            }
        }
    }
    public static Lead transform_Lead(GpCrmI_DESPayload payload) {
        Lead lead = new Lead();
        lead.GPP_DES_ID__c = payload.desId;
        lead.Salutation = payload.salutation;
        lead.FirstName = payload.firstName;
        lead.LastName = payload.lastName;
        lead.Email = payload.email;
        lead.Phone = payload.phone;
        lead.Company = payload.company;
        lead.Company_Size__c = mapCompanySize(payload.size);
        lead.Industry = payload.industry;
        lead.Country = payload.country;
        lead.State = payload.Address.state;
        lead.DES_Version_Number__c = payload.version;


        //lead.Status = 'Open';
        //add Marketing Preference values on lead
        if (payload.marketingPreferences != null && payload.marketingPreferences.size() > 0) {
            lead.Campaign_Source__c = payload.marketingPreferences[0].campaignSource ;
            lead.HasOptedOutOfEmail = (payload.marketingPreferences[0].optin == 'True') ? True : False ;

            lead.UTM_Campaign__c = payload.marketingPreferences[0].campaign;
            lead.UTM_Keyword__c = payload.marketingPreferences[0].keyword;
            lead.UTM_Medium__c = payload.marketingPreferences[0].medium ;
            lead.UTM_Source__c = payload.marketingPreferences[0].source ;
        }

        return lead;
    }

    /*public static List<Contact> transform_Contact(Id leadId, GpCrmI_DESPayload payload){
List<Contact> payloadContacts = new list<Contact>();
if (payload.contacts != null && payload.contacts.size() > 0) {
for (GpCrmI_DESPayload.Contact payloadContact : payload.contacts) {
Contact newContact = new Contact();
// TODO add newContact.DES_Id__c = payload.desId
newContact.Outreach_Initial_Sequence_ID__c = payloadContact.id;
newContact.FirstName = payloadContact.firstName;
newContact.LastName = payloadContact.lastName;
newContact.Email = payloadContact.email;
newContact.Phone = payloadContact.phone;
newContact.Primary_Contact__c = (payloadContact.contactType == 'Main') ? 'Yes' : 'No';
newContact.Parent_Lead__c = leadId;

payloadContacts.add(newContact);
}
Schema.sObjectField contactSequenceId = Contact.Outreach_Initial_Sequence_ID__c.getDescribe().getSObjectField();
List<Database.UpsertResult> upsertResultList = Database.upsert(payloadContacts,contactSequenceId,false);
For(Database.UpsertResult upsertResult: upsertResultList){
if(!upsertResult.isSuccess()){
throw new GpCrmI_Exception('error saving the Contact'+upsertResult.getErrors());
}
}

}
return payloadContacts; 
}*/

    public static List<DES_Lead_Question__c> transform_DESLeadQuestions(Id leadId, Id OpportunityId, GpCrmI_DESPayload payload) {
        List<DES_Lead_Question__c> payloadLeadQuestions = new list<DES_Lead_Question__c>();
        if (payload.leadQuestions != null && payload.leadQuestions.size() > 0) {
            for (GpCrmI_DESPayload.LeadQuestion payloadLeadQuestion : payload.leadQuestions) {
                DES_Lead_Question__c newLeadQuestion = new DES_Lead_Question__c();
                newLeadQuestion.DES_Id__c = payload.desId;
                newLeadQuestion.Lead_Intent_Question__c = payloadLeadQuestion.question;
                newLeadQuestion.Lead_Intent_Answer__c = payloadLeadQuestion.answer;
                if (leadId != null) {
                    newLeadQuestion.Parent_Lead__c = leadId;
                }
                if (OpportunityId != null) {
                    newLeadQuestion.Opportunity__c = OpportunityId;
                }
                payloadLeadQuestions.add(newLeadQuestion);
            }
            Database.insert(payloadLeadQuestions, false);
        }
        return payloadLeadQuestions;
    }

    public static List<DES_Meeting__c> transform_DESMeetings(Id leadId, Id OpportunityId, GpCrmI_DESPayload payload) {
        List<DES_Meeting__c> meetings = new list<DES_Meeting__c>();
        if (payload.meetings != null && payload.meetings.size() > 0) {
            for (GpCrmI_DESPayload.Meeting payloadDESMeeting : payload.meetings) {
                DES_Meeting__c newDESMeeting = new DES_Meeting__c();

                newDESMeeting.DES_Meeting_Id__c = payloadDESMeeting.id;
                newDESMeeting.DES_Id__c = payload.desId;
                newDESMeeting.Status__c = payloadDESMeeting.status;
                newDESMeeting.Date__c = parseDateTime(payloadDESMeeting.meetingDate);
                newDESMeeting.Date_Raw__c = payloadDESMeeting.meetingDate;
                newDESMeeting.Meeting_Link__c = payloadDESMeeting.meetingLink;
                newDESMeeting.Type__c = payloadDESMeeting.meetingType;
                newDESMeeting.Contact_Info__c = payloadDESMeeting.contactInfo;
                if (leadId != null) {
                    newDESMeeting.Parent_Lead__c = leadId;
                }
                if (OpportunityId != null) {
                    newDESMeeting.Opportunity__c = OpportunityId;
                }
                newDESMeeting.Start_Time__c = payloadDESMeeting.startTime;
                newDESMeeting.End_Time__c = payloadDESMeeting.endTime;
                newDESMeeting.Formatted_Date__c = payloadDESMeeting.FormattedDate;
                newDESMeeting.Formatted_Time__c = payloadDESMeeting.formattedTime;
                newDESMeeting.Time_Zone__c = payloadDESMeeting.timeZone;
                newDESMeeting.Google_Calendar_Link__c = payloadDESMeeting.googleCalendarLink;
                newDESMeeting.ICal_Calendar_Link__c = payloadDESMeeting.iCalCalendarLink;
                newDESMeeting.Office_365_Calendar_Link__c = payloadDESMeeting.office365CalendarLink;
                newDESMeeting.Outlook_Calendar_Link__c = payloadDESMeeting.outlookCalendarLink;
                newDESMeeting.Yahoo_Calendar_Link__c = payloadDESMeeting.yahooCalendarLink;
                if (payloadDESMeeting.dialNumbers != null && payloadDESMeeting.dialNumbers.size() > 0) {
                    newDESMeeting.Dial_Numbers__c = String.join(payloadDESMeeting.dialNumbers, ',');
                }


                meetings.add(newDESMeeting);
            }

            Schema.sObjectField externalIdField = DES_Meeting__c.DES_Meeting_Id__c.getDescribe().getSObjectField();
            List<Database.UpsertResult> urList = Database.upsert(meetings, externalIdField, false);
            For (Database.UpsertResult urResult : urList) {
                // Only to collect and insert the proposal Items when the proposals get created. 
                if (!urResult.isSuccess()) {
                    throw new GpCrmI_Exception('error saving the Meetings' + urResult.getErrors());
                }
            }
        }
        return meetings;
    }

    // dateTime example: 2023-12-08T18:26:49.107Z
    public static DateTime parseDateTime(String fullDateTime) {
        try {
            // This format is not supported, we have to find a way to support it 'yyyy-MM-ddTHH:mm:ss.000Z'
            // we use a try-catch block because we don't want to stop the flow. As a fallback we have the field Date_Raw__c
            // This format is not supported, we have to find a way to support it 'yyyy-MM-ddTHH:mm:ss.000Z'
            // we use a try-catch block because we don't want to stop the flow. As a fallback we have the field Date_Raw__c
            datetime dt = (datetime) json.deserialize('\"' + fullDateTime + '\"', datetime.class);
            system.debug(dt);
            return dt;
        } catch (Exception e) {
            System.debug('error parsing the meeting date ' + fullDateTime);
            System.debug(e);
            return null;
        }
    }

    public static List<DES_Proposal__c> transform_DESProposal(Id leadId, Id OpportunityId, GpCrmI_DESPayload payload) {
        List<DES_Proposal__c> proposals = new list<DES_Proposal__c>();
        List<DES_Proposal_Item__c> proposalItems = new List<DES_Proposal_Item__c>();
        Map<String, GpCrmI_DESPayload.Service> mapIdToService = new Map<String, GpCrmI_DESPayload.Service>();
        if (payload.quoteinfo != null && payload.quoteinfo.services != null && payload.quoteinfo.services.size() > 0) {
            for (GpCrmI_DESPayload.Service service : payload.quoteinfo.services) {
                DES_Proposal__c proposal = new DES_Proposal__c();
                //Just for testing during the integration call
                proposal.DES_Proposal_Id__c = service.id;
                proposal.DES_Id__c = payload.desId;
                proposal.Description__c = service.description;
                proposal.Name = service.name;
                proposal.Subtitle__c = service.subtitle;
                proposal.Order__c = service.order;
                proposal.Price_Value__c = service.price.value;
                proposal.CurrencyIsoCode = service.price.currencyValue != null ? service.price.currencyValue : 'USD';
                if (leadId != null) {
                    proposal.Lead__c = leadId;
                }
                if (OpportunityId != null) {
                    proposal.Opportunity__c = OpportunityId;
                }

                proposals.add(proposal);
                //mapIdToService.put(service.id,service);
                mapIdToService.put(proposal.DES_Proposal_Id__c, service);

            }

            Schema.sObjectField externalField = DES_Proposal__c.DES_Proposal_Id__c.getDescribe().getSObjectField();
            List<Database.UpsertResult> urList = Database.upsert(proposals, externalField, false);
            Map<Id, DES_Proposal__c> desProposalMap = new Map<Id, DES_Proposal__c>([SELECT Id, Name, DES_Proposal_Id__c FROM DES_Proposal__c WHERE Lead__c = :leadId]);
            List<DES_Proposal_Item__c> proposalItemsToInsert = new List<DES_Proposal_Item__c>();
            For (Database.UpsertResult urResult : urList) {
                // Only to collect and insert the proposal Items when the proposals get created. 
                if (urResult.isSuccess() && urResult.isCreated()) {
                    proposalItemsToInsert.addAll(transform_DESProposalItems(urResult.getId(), mapIdToService.get(desProposalMap.get(urResult.getId()).DES_Proposal_Id__c)));
                } else if (!urResult.isSuccess()) {
                    system.debug(payload);
                    throw new GpCrmI_Exception('error saving the DES proposal' + urResult.getErrors());
                }
            }
            if (proposalItemsToInsert.size() > 0) {
                insert proposalItemsToInsert;
            }
        }
        return proposals;
    }

    public static List<DES_Proposal_Item__c> transform_DESProposalItems(Id proposalId, GpCrmI_DESPayload.Service service) {
        List<DES_Proposal_Item__c> items = new list<DES_Proposal_Item__c>();
        if (service.items != null && service.items.size() > 0) {
            for (GpCrmI_DESPayload.ServiceItem item : service.items) {
                DES_Proposal_Item__c desItem = new DES_Proposal_Item__c();
                desItem.Name = item.name;
                desItem.DES_Proposal__c = proposalId;
                items.add(desItem);
            }
        }
        return items;
    }

    public static CrmIntegrationDto__c processError(Database.SaveResult sr, String desId, String payloadRaw) {
        JSONGenerator gen = JSON.createGenerator(false);
        gen.writeStartObject();
        gen.writeBooleanField('error', true);
        gen.writeStringField('desId', desId);
        if (payloadRaw != null) gen.writeStringField('payloadRaw', payloadRaw);
        gen.writeFieldName('errors');
        gen.writeStartArray();
        for (Database.Error err : sr.getErrors()) {
            gen.writeStartObject();
            if (err.getStatusCode() != null) gen.writeStringField('statusCode', err.getStatusCode() + '');
            if (err.getMessage() != null) gen.writeStringField('error', err.getMessage());
            if (err instanceof Database.DuplicateError) {
                Database.DuplicateError dupErr = (Database.DuplicateError) err;
                Datacloud.DuplicateResult duplicateResult = dupErr.getDuplicateResult();
                gen.writeStringField('duplicateRule', duplicateResult.getDuplicateRule());
                gen.writeStringField('duplicateError', duplicateResult.getErrorMessage());
                Datacloud.MatchResult[] matchResults = duplicateResult.getMatchResults();
                Datacloud.MatchResult matchResult = matchResults[0];
                Datacloud.MatchRecord[] matchRecords = matchResult.getMatchRecords();
                if (matchRecords[0].getRecord() instanceof Opportunity) {
                    Opportunity oppMatch = (Opportunity) matchRecords[0].getRecord();
                    if (oppMatch != null) {
                        gen.writeFieldName('matchRecord');
                        gen.writeStartObject();
                        if (oppMatch.Id != null)gen.writeStringField('id', oppMatch.Id);
                        if (oppMatch.Name != null)gen.writeStringField('name', oppMatch.Name);
                    }

                    gen.writeEndObject();
                }
            }
            gen.writeEndObject();
        }
        gen.writeEndArray();
        gen.writeEndObject();
        CrmIntegrationDto__c dto = new CrmIntegrationDto__c(Payload__c = gen.getAsString(), PayloadType__c = 'salesforceLeadUpdated');
        return dto;
    }
    public static CrmIntegrationDto__c processError(Database.UpsertResult sr, String desId, String payloadRaw) {
        JSONGenerator gen = JSON.createGenerator(false);
        gen.writeStartObject();
        gen.writeBooleanField('error', true);
        gen.writeStringField('desId', desId);
        if (payloadRaw != null) gen.writeStringField('payloadRaw', payloadRaw);
        gen.writeFieldName('errors');
        gen.writeStartArray();
        for (Database.Error err : sr.getErrors()) {
            gen.writeStartObject();
            if (err.getStatusCode() != null) gen.writeStringField('statusCode', err.getStatusCode() + '');
            if (err.getMessage() != null) gen.writeStringField('error', err.getMessage());
            if (err instanceof Database.DuplicateError) {
                Database.DuplicateError dupErr = (Database.DuplicateError) err;
                Datacloud.DuplicateResult duplicateResult = dupErr.getDuplicateResult();
                gen.writeStringField('duplicateRule', duplicateResult.getDuplicateRule());
                gen.writeStringField('duplicateError', duplicateResult.getErrorMessage());
                Datacloud.MatchResult[] matchResults = duplicateResult.getMatchResults();
                Datacloud.MatchResult matchResult = matchResults[0];
                Datacloud.MatchRecord[] matchRecords = matchResult.getMatchRecords();
                if (matchRecords[0].getRecord() instanceof Lead) {
                    Lead leadMatch = (Lead) matchRecords[0].getRecord();
                    if (leadMatch != null) {
                        gen.writeFieldName('matchRecord');
                        gen.writeStartObject();
                        if (leadMatch.Id != null)gen.writeStringField('id', leadMatch.Id);
                        if (leadMatch.Name != null)gen.writeStringField('name', leadMatch.Name);
                        if (leadMatch.Email != null)gen.writeStringField('email', leadMatch.Email);
                    }

                    gen.writeEndObject();
                }
            }
            gen.writeEndObject();
        }
        gen.writeEndArray();
        gen.writeEndObject();
        CrmIntegrationDto__c dto = new CrmIntegrationDto__c(Payload__c = gen.getAsString(), PayloadType__c = 'salesforceLeadUpdated');
        return dto;
    }

    public static void sendEmailNotification(Id opportunityId, Id contactId, Id leadId, String emailTemplateName) {
        GpCrmI_DESEmailInvocable desNotifications = new GpCrmI_DESEmailInvocable();
        GpCrmI_DESEmailInvocable.DataWrapper dataWrapper = new GpCrmI_DESEmailInvocable.DataWrapper();
        dataWrapper.opportunityId = opportunityId;
        dataWrapper.emailTemplateID = [SELECT Name, Id, DeveloperName, IsActive, Body, HtmlValue FROM EmailTemplate where DeveloperName = :emailTemplateName].Id;
        dataWrapper.contactID = contactId;
        dataWrapper.leadId = leadId;
        desNotifications.sendNotificationToDESTeam(dataWrapper);
    }

}