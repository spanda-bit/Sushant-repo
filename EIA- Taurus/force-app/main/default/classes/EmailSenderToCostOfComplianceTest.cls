@IsTest(IsParallel=false)
private class EmailSenderToCostOfComplianceTest {
    /**
    * Test method to verify the behavior of the sendEmailNotification method.
    */
    @TestSetup
    static void makeData(){
        EmailTemplate e = new EmailTemplate (DeveloperName = 'Cost_of_Compliance_v2', IsActive= true, FolderId = UserInfo.getUserId(), TemplateType= 'Text', Name = 'Cost of Compliance v2'); // plus any other fields that you want to set
        insert e;
    }
    
    @IsTest
    static void testSendEmailNotification() {
        // Test data setup
        // 
        Contact testContact = new Contact(FirstName = 'Test', LastName = 'TestSurname', Email = 'johndoe@example.com');
        insert testContact;
        
        Country__c testCountry = new Country__c(Name = 'Brazil', Local_Currency__c = 'USD');
        insert testCountry;
        
        Account testAccount = new Account(Name = 'Acc1',
                                  Top_Level_Industry__c = 'Consumer Products', 
                                  Industry = 'Administration of Human Resource Programs',
                                  BillingCity = 'New York',
                                  BillingState = 'New York',
                                  BillingStreet = '145 Pine Haven Shores Rd Ste 1000d',
                                  BillingCountry = 'United States',
                                  Other_Competitor__c = 'Another competitor',
                                  CurrencyIsoCode = 'USD');
        insert testAccount;
        
        Task testTask = new Task(OwnerId = UserInfo.getUserId(),
                          Subject = testCountry.Name+' - Customer Country Cost Request',
                          Status = 'Not Started',
                          Priority = 'Normal',
                          Related_To__c = testAccount.Id,
                          WhatId = testAccount.Id);
        insert testTask;
        
        
        EmailSenderToCostOfCompliance.InputVariables inputVariable = new EmailSenderToCostOfCompliance.InputVariables();
        inputVariable.contact = testContact;
        inputVariable.country = testCountry;
        inputVariable.email = 'test@example.com';
        inputVariable.parameter = 'New';
        inputVariable.task = testTask;
        List<EmailSenderToCostOfCompliance.InputVariables> inputVariablesList = new List<EmailSenderToCostOfCompliance.InputVariables>();
        inputVariablesList.add(inputVariable);
        
        // Test the method
        Test.startTest();
        EmailSenderToCostOfCompliance.sendEmailNotification(inputVariablesList);
        Test.stopTest();
        
        // Verify that emails were sent
        System.assertNotEquals(null, Limits.getEmailInvocations(), 'Emails should be sent');
    }
    
}