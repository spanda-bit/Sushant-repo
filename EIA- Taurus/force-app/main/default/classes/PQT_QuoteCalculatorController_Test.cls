@isTest
private class PQT_QuoteCalculatorController_Test {

    @testSetup
    static void makeData(){
        Account partnerAccount = TestDataFactory.createAccount('Test Reseller Account','USD','Meridian Prime', true);

        Contact partnerContact = new Contact(
            LastName = 'PortalContact',
            AccountId = partnerAccount.Id
        );
        insert partnerContact;


        
        Product2 eorProduct = new Product2(Name = 'EOR Services', ProductCode = 'EOR_SERVICES', IsActive = true);
        Product2 profProduct = new Product2(Name = 'Professional', ProductCode = 'PROFESSIONAL', IsActive = true, SBQQ__ConfigurationType__c = 'Allowed');
        insert new List<Product2>{eorProduct, profProduct};

        SBQQ__ProductOption__c profOption = new SBQQ__ProductOption__c(
            SBQQ__ConfiguredSKU__c = eorProduct.Id,
            SBQQ__OptionalSKU__c = profProduct.Id,
            SBQQ__Number__c = 100
        );
        insert profOption;

        Id standardPricebookId = Test.getStandardPricebookId();
        PricebookEntry pbeEOR = new PricebookEntry(
            Pricebook2Id = standardPricebookId,
            Product2Id = eorProduct.Id,
            UnitPrice = 1000,
            IsActive = true
        );
        PricebookEntry pbeProf = new PricebookEntry(
            Pricebook2Id = standardPricebookId,
            Product2Id = profProduct.Id,
            UnitPrice = 100,
            IsActive = true
        );
        insert new List<PricebookEntry>{pbeEOR, pbeProf};
            
        UserRole testRole = [SELECT Id FROM UserRole LIMIT 1];
        
        User portalUser = TestDataFactory.createUserByProfile('PQT Reseller Partner User', false);
        portalUser.UserName = 'portaluser@portalG-p.com';
        portalUser.ContactId = partnerContact.Id;
        portalUser.UserRoleId = testRole.Id;
        insert portalUser;
    }

    @isTest
    static void testProcessQuoteRequest_Success_AsPortalUser() {
        User portalUser = [SELECT Id FROM User WHERE LastName = 'PortalUser' LIMIT 1];
        Account testAccount = [SELECT Id FROM Account WHERE Name = 'Test Reseller Account' LIMIT 1];
        
        String testJson = '{"state":"Before Calculation","quoteNickname":"Portal Test Nickname","customerName":"New Prospect Ltd.","vforceId":"VF-456","depositInMonths":3,"billingCurrency":"USD","customerCountry":"Canada","managementFee":1100,"oneTimeSetupFee":550,"transitionFee":250,"quoterows":[{"countryCode":"CA","quantity":2,"annualBaseSalary":80000,"annualVariableSalary":15000,"residencyStatus":"Resident"}]}';

        Test.startTest();
        System.runAs(portalUser) {
            PQT_QuoteCalculatorController.ProcessResponse response = PQT_QuoteCalculatorController.processQuoteRequest(null, testJson);
            
            System.assertNotEquals(null, response);
            System.assertNotEquals(null, response.summaryId);
            System.assertNotEquals(null, response.jobId);
        }
        Test.stopTest();

        Quote_Summary__c summary = [SELECT Id, Name, CPQ_Quote__c, Opportunity__c FROM Quote_Summary__c WHERE Name = 'Portal Test Nickname' LIMIT 1];
        System.assertNotEquals(null, summary);

        Opportunity opp = [SELECT Id, AccountId, Name FROM Opportunity WHERE Id = :summary.Opportunity__c];
        System.assertEquals(testAccount.Id, opp.AccountId);
        
        List<SBQQ__QuoteLine__c> lines = [SELECT Id FROM SBQQ__QuoteLine__c WHERE SBQQ__Quote__c = :summary.CPQ_Quote__c];
        System.assert(lines.size() > 0);
    }
}