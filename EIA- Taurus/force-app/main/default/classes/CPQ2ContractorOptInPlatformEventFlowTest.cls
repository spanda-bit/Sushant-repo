/*
* Jira Ticket: https://globalization-partners.atlassian.net/browse/EIA-4525
* Author: Harpreet Singh
*/
@isTest(IsParallel=false)
public with sharing class CPQ2ContractorOptInPlatformEventFlowTest {
    @testSetup
    public static void setupMethod(){
        User integrationUser = TestDataFactory.createRandomUser(true);
        //INSERT Country
        Country__c testCountry = TestDataFactory.createCountry(true);
        //INSERT Account
        Account acc = TestDataFactory.createAccount('Test Account', 'USD', 'Meridian Core', true);
        acc.GP_Legal_Entity__c = testCountry.GP_Legal_Entity__c;
        UPDATE acc;
        //INSERT Contact
        Contact con = TestDataFactory.createContact(acc.Id, true);
        acc.Primary_Contact__c = con.Id;
        
        Product2 testGPContractorProduct = TestDataFactory.createProduct('USD', true);
        Pricebook2 testPricebook = TestDataFactory.createPriceBook('Universal Price Book',true);
        //INSERT Opportunity
        RecordType mainRecordType = [SELECT Id from RecordType where DeveloperName = 'Main_Record_Type'];
        Opportunity oppCreated = TestDataFactory.createOpportunity('Test Opportunity', mainRecordType.Id, acc.Id, testPricebook.Id, con, true);
        //INSERT Quote
        SBQQ__Quote__c quote = TestDataFactory.createRandomQuote(oppCreated.Id, 'USD', 'Wire', 'Meridian Core', true);        
        
        //INSERT Quote Lines
        PricebookEntry pricebookEntryStandard = TestDataFactory.createPricebookEntryStandard(testGPContractorProduct.Id,true);
        PricebookEntry recruitingEntry = TestDataFactory.createPricebookEntry(oppCreated.Pricebook2Id,testGPContractorProduct.Id,true);
        SBQQ__QuoteLine__c eorQL = TestDataFactory.createRandomQuoteLine(oppCreated.Id, recruitingEntry.Id, true, true);
        
        //System.RunAs(integrationUser){
        quote.Is_GP_Contractor_Customer__c = true;
        quote.SBQQ__Primary__c = true;
        quote.Approval_Status__c = 'Approved';
        UPDATE quote;
        Test.startTest();
        oppCreated.StageName = 'Closed Won';
        oppCreated.SBQQ__PrimaryQuote__c = quote.Id;
        oppCreated.Allow_Update_Increment__c = 2;
        UPDATE oppCreated;
        Test.stopTest();
        List<Opportunity> CPQ2ContractorOptInOppList = [Select Id,Name,StageName,AccountId,is_Contractor_OptIn__c from Opportunity where AccountId = : acc.Id];
        system.debug(CPQ2ContractorOptInOppList);
        acc.Current_Opportunity_Name__c = oppCreated.Id;
        acc.Payment_Method__c = quote.Payment_Method__c;
        acc.Refundable_deposit_in_months__c = quote.Refundable_deposit_in_months__c;
        acc.MA_Payment_Terms__c = quote.Payment_Terms__c;
        acc.Transfer_Minimum_Terms__c = quote.Transfer_Minimum_Terms__c;
        UPDATE acc;
       // }
    }
    @isTest
    public static void CPQ2ContractorOptInPlatformEventFlowTest() {
        //get account to create optin opportunity and quote
        Account acc = [SELECT Id,Payment_Method__c,Refundable_deposit_in_months__c,MA_Payment_Terms__c,Current_Opportunity_Name__c,Transfer_Minimum_Terms__c,Primary_Contact__c FROM Account WHERE Name = 'Test Account' limit 1];
        //prepare platform event record, setup parameter values
        CPQ2_Contractor_OptIn__e cpqe = new CPQ2_Contractor_OptIn__e(
            Account_Id__c = acc.Id
        );
        system.debug(cpqe);
        
        Test.startTest();        
        // Publish the Platform Event
        Database.SaveResult result = EventBus.publish(cpqe);
        Test.stopTest();
        
        System.debug('Event published Successfully: '+result.isSuccess());
        
        //get opportunity created by the CPQ2_Contractor_OptIn_Platform_Event_Flow flow
        List<Opportunity> CPQ2ContractorOptInOppList = [Select Id,Name,StageName,AccountId,is_Contractor_OptIn__c from Opportunity where AccountId = : acc.Id and is_Contractor_OptIn__c = true];
        System.assertEquals(acc.Id,CPQ2ContractorOptInOppList[0].AccountId);
        System.assertEquals('Proposal',CPQ2ContractorOptInOppList[0].StageName);
        System.assertEquals(true,CPQ2ContractorOptInOppList[0].is_Contractor_OptIn__c);
        //check exception Logs for record creation
        List<Platform_Event_Exception_Log__c> exceptionLogs = [SELECT Id,Process_Name__c,Exception__c,Event_Parameters__c FROM Platform_Event_Exception_Log__c];
        //system.debug('CPQ2ContractorOptIn exceptionLogs '+exceptionLogs);
        System.assertEquals(0,exceptionLogs.size());
        CPQ2ContractorOptInOppList[0].Post_Sale_Survey_Response_Received__c = true;
        UPDATE CPQ2ContractorOptInOppList;
        //close the opportunity
        //get CPQ Quote created by the CPQ2_Contractor_OptIn_Platform_Event_Flow flow
        SBQQ__Quote__c testQuote = [Select Id,SBQQ__LastCalculatedOn__c,DE_Flag__c,SBQQ__Opportunity2__c from SBQQ__Quote__c where SBQQ__Opportunity2__c = :CPQ2ContractorOptInOppList[0].Id limit 1];
        testQuote.SBQQ__LastCalculatedOn__c = Date.Today();
        testQuote.DE_Flag__c = 'CPQ 2 Contractor Opt In';
        Update testQuote;
        //get update opportunity by the flow Contractor_OptIn_Opportunity_Update
        Opportunity opp = [Select Id,StageName from Opportunity where Id = :testQuote.SBQQ__Opportunity2__c];

        //check exception Logs for Opportunity Stage update
        List<Platform_Event_Exception_Log__c> exceptionLogs1 = [SELECT Id,Process_Name__c,Exception__c,Event_Parameters__c FROM Platform_Event_Exception_Log__c];
        //system.debug('exceptionLogs1 '+exceptionLogs1);
        System.assertEquals(0,exceptionLogs1.size());
        System.assertEquals('Closed Won',opp.StageName);
        
    }
}