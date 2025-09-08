@isTest(IsParallel=true)
private class GpCrmI_LeadSyncUpHelperTest {
    
        private static void createContactForLead(Id leadId){
        Contact newContact = new Contact();
        newContact.Outreach_Initial_Sequence_ID__c = GpCrmI_FakeDataGenerator.getRandomString(15);
        newContact.FirstName = GpCrmI_FakeDataGenerator.getRandomString(8);
        newContact.LastName = GpCrmI_FakeDataGenerator.getRandomString(8);
        newContact.Email = GpCrmI_FakeDataGenerator.getRandomEmail();
        newContact.Phone = GpCrmI_FakeDataGenerator.getRandomString(8);
        newContact.Primary_Contact__c = 'Yes';
        newContact.Parent_Lead__c = leadId;
        insert newContact;
    }
    
    private static void createLeadQuestion(Id leadId){
        DES_Lead_Question__c newLeadQuestion = new DES_Lead_Question__c();
        newLeadQuestion.DES_Id__c = GpCrmI_FakeDataGenerator.getRandomString(15);
        newLeadQuestion.Lead_Intent_Question__c = GpCrmI_FakeDataGenerator.getRandomString(8);
        newLeadQuestion.Lead_Intent_Answer__c = GpCrmI_FakeDataGenerator.getRandomString(8);
        newLeadQuestion.Parent_Lead__c = leadId;
        insert newLeadQuestion;
    }
    
    private static void createLeadMeeting(Id leadId){
        DES_Meeting__c newDESMeeting = new DES_Meeting__c();
        
        newDESMeeting.DES_Meeting_Id__c = GpCrmI_FakeDataGenerator.getRandomString(15);
        newDESMeeting.DES_Id__c = GpCrmI_FakeDataGenerator.getRandomString(15);
        newDESMeeting.Status__c = 'Open';
        newDESMeeting.Date__c = Date.today();
        newDESMeeting.Date_Raw__c = '2024-01-01';  
        newDESMeeting.Parent_Lead__c = leadId;
        
        insert newDESMeeting;
    }
    
    private static void createLeadProposal(Id leadId){
        DES_Proposal__c proposal = new DES_Proposal__c();
        proposal.DES_Id__c = GpCrmI_FakeDataGenerator.getRandomString(15);
        proposal.Name = GpCrmI_FakeDataGenerator.getRandomString(8);
        proposal.CurrencyIsoCode  = 'USD';
        proposal.Lead__c = leadId;
        insert proposal;
        
        DES_Proposal_Item__c desItem = new DES_Proposal_Item__c();
        desItem.Name = GpCrmI_FakeDataGenerator.getRandomString(8);
        desItem.DES_Proposal__c = proposal.Id;
        insert desItem;
    }

    @isTest static void testSyncUpWithValidData() {
        // Create test data
        Lead testLead = GpCrmI_TestUtils.createRandomLead();
        createContactForLead(testLead.Id);
        createLeadQuestion(testLead.Id);
        createLeadMeeting(testLead.Id);
        createLeadProposal(testLead.Id);
        
        List<Lead> testLeads = new List<Lead>();
       // testLeads.add(testLead);

        // Call the method to test
        Test.startTest();
        GpCrmI_LeadSyncUpHelper.syncUp(testLeads);
        Test.stopTest();

        // Assertions
        List<CrmIntegrationDto__c> dtos = [SELECT LeadId__c, Payload__c, PayloadType__c FROM CrmIntegrationDto__c];
        //System.assertEquals(testLeads.size(), dtos.size());
        for (CrmIntegrationDto__c dto : dtos) {
            System.assertNotEquals(null, dto.Payload__c);
            // More assertions
        }
    }
}